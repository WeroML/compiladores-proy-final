#!/usr/bin/env python3
# Analizador semántico — Fase 3 del compilador
#
# Flujo:
#   código fuente → lexer.analizar → sintactico.Parser → AST
#   AST → copia profunda → recorrido semántico (reglas + atributos)
#       → AST anotado + tabla de símbolos + errores semánticos
#       → evaluación del árbol anotado (valores de variables y expresiones)
#
# Atributos utilizados:
#   dtype  (heredado)    tipo de la declaración propagado a cada identificador declarado.
#   tipo   (sintetizado) tipo de literales, identificadores y expresiones; sube de hijos a padres.
#   val    (sintetizado) valor de literales y expresiones. En la primera pasada sólo se
#                        conoce el de las expresiones constantes; la segunda pasada
#                        (evaluación) ejecuta el árbol anotado y obtiene el valor de
#                        variables, asignaciones, ++/-- y condiciones.
#
# Salida (stdout): JSON con ast, annotatedAst, symbolTable, trace, errors, reports.
# Uso por línea de comandos:
#   python3 semantico.py archivo.txt [--reportes DIRECTORIO]

import copy
import json
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPT_DIR))

import lexer as lexer_module
import sintactico as sintactico_module

# ════════════════════════════════════════════
# TIPOS
# ════════════════════════════════════════════

INT = "int"
FLOAT = "float"
BOOL = "bool"
CADENA = "cadena"        # sólo para el texto de cout
ERROR = "error"          # tipo interno para evitar errores en cascada

NUMERICOS = {INT, FLOAT}

# Tamaño en bytes de cada tipo, usado para el desplazamiento de memoria
TAMANIOS = {INT: 4, FLOAT: 4, BOOL: 1}

OPS_ARITMETICOS = {"+", "-", "*", "/", "^"}
OPS_RELACIONALES = {"<", "<=", ">", ">="}
OPS_IGUALDAD = {"==", "!="}
OPS_LOGICOS = {"&&", "||"}

# Categorías de errores semánticos (sección 8 del documento de la fase)
E_NO_DECLARADO = ("E1", "Identificador no declarado")
E_DUPLICADO = ("E2", "Declaración duplicada")
E_INCOMPATIBLE = ("E3", "Incompatibilidad de tipos")
E_CONVERSION = ("E4", "Conversión de tipos no válida")
E_OPERADOR = ("E5", "Uso indebido de operador")
E_ASIGNACION = ("E6", "Inconsistencia de tipos en asignación")
E_CONDICION = ("E7", "Condición no booleana")


def nombre_identificador(nodo):
    tipo = nodo.get("type", "") if isinstance(nodo, dict) else ""
    if tipo.startswith("Identificador: "):
        return tipo[len("Identificador: "):]
    return None


def lexema_literal(nodo):
    tipo = nodo.get("type", "") if isinstance(nodo, dict) else ""
    if tipo.startswith("Literal: "):
        return tipo[len("Literal: "):]
    return None


ESCAPES = {"n": "\n", "t": "\t", '"': '"', "\\": "\\"}


def texto_cadena(nodo):
    """Texto de un nodo 'Cadena: "..."' con los escapes \n, \t, \" y \\ ya
    interpretados, o None si el nodo no es una cadena."""
    tipo = nodo.get("type", "") if isinstance(nodo, dict) else ""
    if not tipo.startswith("Cadena: "):
        return None
    crudo = tipo[len("Cadena: "):][1:-1]
    texto, i = [], 0
    while i < len(crudo):
        if crudo[i] == "\\" and i + 1 < len(crudo):
            texto.append(ESCAPES.get(crudo[i + 1], crudo[i + 1]))
            i += 2
        else:
            texto.append(crudo[i])
            i += 1
    return "".join(texto)


def formatear_valor(valor):
    if isinstance(valor, bool):
        return "true" if valor else "false"
    return str(valor)


# ════════════════════════════════════════════
# TABLA DE SÍMBOLOS (tabla hash con encadenamiento)
# ════════════════════════════════════════════

class Simbolo:
    def __init__(self, nombre, tipo, ambito, loc, offset, linea, columna, bucket):
        self.nombre = nombre
        self.tipo = tipo
        self.ambito = ambito
        self.loc = loc              # dirección lógica (contador de variables)
        self.offset = offset        # desplazamiento en bytes
        self.lineas = [linea]       # la primera es la línea de declaración
        self.columna = columna
        self.bucket = bucket
        self.activo = True          # False cuando su ámbito se cerró
        self.valor = None           # valor final obtenido en la evaluación

    def agregar_linea(self, linea):
        # Se registra cada aparición, aunque se repita en la misma línea
        if linea is not None:
            self.lineas.append(linea)

    def to_json(self):
        return {
            "name": self.nombre,
            "type": self.tipo,
            "scope": self.ambito,
            "loc": self.loc,
            "offset": self.offset,
            "size": TAMANIOS.get(self.tipo, 0),
            "lines": self.lineas,
            "declLine": self.lineas[0],
            "declColumn": self.columna,
            "bucket": self.bucket,
            "value": self.valor,
        }


class TablaSimbolos:
    """Diccionario implementado como tabla hash de tamaño primo con listas
    encadenadas (misma función hash que la tabla de TINY de Louden).

    Operaciones: insertar, buscar, buscar_en_ambito_actual y eliminación
    lógica al cerrar un ámbito (los símbolos dejan de ser visibles pero se
    conservan para el reporte final)."""

    TAMANIO = 211
    SHIFT = 4

    def __init__(self):
        self.buckets = [[] for _ in range(self.TAMANIO)]
        self.pila_ambitos = []
        self.orden = []             # símbolos en orden de inserción (reporte)
        self.siguiente_loc = 0
        self.siguiente_offset = 0

    @classmethod
    def hash(cls, nombre):
        temp = 0
        for caracter in nombre:
            temp = ((temp << cls.SHIFT) + ord(caracter)) % cls.TAMANIO
        return temp

    @property
    def ambito_actual(self):
        return self.pila_ambitos[-1] if self.pila_ambitos else "global"

    def entrar_ambito(self, nombre):
        self.pila_ambitos.append(nombre)

    def salir_ambito(self):
        ambito = self.pila_ambitos.pop()
        for simbolo in self.orden:
            if simbolo.ambito == ambito:
                simbolo.activo = False
        return ambito

    def insertar(self, nombre, tipo, linea, columna):
        indice = self.hash(nombre)
        simbolo = Simbolo(nombre, tipo, self.ambito_actual,
                          self.siguiente_loc, self.siguiente_offset,
                          linea, columna, indice)
        # Inserción al frente de la cadena: la declaración más interna se
        # encuentra primero en una búsqueda.
        self.buckets[indice].insert(0, simbolo)
        self.orden.append(simbolo)
        self.siguiente_loc += 1
        self.siguiente_offset += TAMANIOS.get(tipo, 0)
        return simbolo

    def buscar(self, nombre):
        """Devuelve el símbolo visible más interno, o None si no existe."""
        for simbolo in self.buckets[self.hash(nombre)]:
            if simbolo.nombre == nombre and simbolo.activo:
                return simbolo
        return None

    def buscar_en_ambito_actual(self, nombre):
        for simbolo in self.buckets[self.hash(nombre)]:
            if (simbolo.nombre == nombre and simbolo.activo
                    and simbolo.ambito == self.ambito_actual):
                return simbolo
        return None

    def to_json(self):
        return {
            "size": self.TAMANIO,
            "symbols": [s.to_json() for s in self.orden],
            "buckets": [
                {"index": i, "chain": [f"{s.nombre} ({s.ambito})" for s in cadena]}
                for i, cadena in enumerate(self.buckets) if cadena
            ],
        }


# ════════════════════════════════════════════
# ANALIZADOR SEMÁNTICO
# ════════════════════════════════════════════

class AnalizadorSemantico:
    def __init__(self):
        self.tabla = TablaSimbolos()
        self.errores = []
        self.recorrido = []
        self.contador_bloques = 0

    # ──── Utilidades ────

    @staticmethod
    def anotar(nodo, **atributos):
        if isinstance(nodo, dict):
            sem = nodo.setdefault("sem", {})
            for clave, valor in atributos.items():
                if valor is not None:
                    sem[clave] = valor

    def registrar(self, accion, nodo, detalle):
        linea = nodo.get("line") if isinstance(nodo, dict) else None
        self.recorrido.append({
            "step": len(self.recorrido) + 1,
            "line": linea,
            "action": accion,
            "detail": detalle,
        })

    def error(self, categoria, nodo, mensaje):
        codigo, nombre = categoria
        linea = nodo.get("line") if isinstance(nodo, dict) else None
        columna = nodo.get("column") if isinstance(nodo, dict) else None
        self.errores.append({
            "type": "SEMANTICO",
            "code": codigo,
            "category": nombre,
            "message": f"{nombre}: {mensaje}",
            "line": linea,
            "column": columna,
        })
        self.anotar(nodo, error=f"{codigo} {nombre}")
        self.registrar("ERROR", nodo, f"{codigo} {nombre}: {mensaje}")

    def convertir(self, nodo, tipo, valor, destino):
        """Aplica la conversión implícita permitida int → float."""
        if tipo == INT and destino == FLOAT:
            promovido = float(valor) if valor is not None else None
            # El tipo y el valor del nodo quedan promovidos: int 4 → float 4.0;
            # el atributo conversion conserva el tipo original.
            self.anotar(nodo, tipo=FLOAT, conversion="int → float", val=promovido)
            detalle = f"'{self.describir(nodo)}' se convierte de int a float"
            if promovido is not None:
                detalle += f" ({formatear_valor(valor)} → {formatear_valor(promovido)})"
            self.registrar("CONVERSION", nodo, detalle)
            return FLOAT, promovido
        return tipo, valor

    @staticmethod
    def describir(nodo):
        if not isinstance(nodo, dict):
            return "?"
        nombre = nombre_identificador(nodo)
        if nombre is not None:
            return nombre
        literal = lexema_literal(nodo)
        if literal is not None:
            return literal
        return f"expresión {nodo.get('type', '?')}"

    # ──── Punto de entrada ────

    def analizar(self, ast):
        anotado = copy.deepcopy(ast)
        if not isinstance(anotado, dict):
            return anotado
        self.tabla.entrar_ambito("global")
        self.registrar("AMBITO", anotado, "Se abre el ámbito 'global' (main)")
        self.lista(anotado.get("body"))
        self.anotar(anotado, ambito="global",
                    variables=len(self.tabla.orden),
                    errores=len(self.errores))
        return anotado

    # ════════════════════════════════════════════
    # SENTENCIAS
    # ════════════════════════════════════════════

    def lista(self, nodos):
        for nodo in nodos or []:
            self.sentencia(nodo)

    def sentencia(self, nodo):
        if not isinstance(nodo, dict):
            return
        tipo = nodo.get("type", "")
        if tipo.startswith("Error"):
            self.registrar("OMITIR", nodo, "Nodo de error sintáctico: no se analiza")
            return
        manejador = {
            "declaracion": self.declaracion,
            "=": self.asignacion,
            "++": self.incremento,
            "--": self.incremento,
            "cin": self.sent_in,
            "cout": self.sent_out,
            "if": self.seleccion,
            "while": self.iteracion,
            "do-while": self.repeticion,
            "do-until": self.repeticion,
            "bloque": self.bloque,
            "switch": self.sentencia_switch,
        }.get(tipo)
        if manejador:
            manejador(nodo)

    # declaracion_variable → tipo id (, id)* ;
    #   L.dtype = T.tipo           (heredado)
    #   id.dtype = L.dtype ; insertar(id.lexema, id.dtype)
    def declaracion(self, nodo):
        dtype = nodo.get("varType")
        self.anotar(nodo, dtype=dtype, regla=f"L.dtype = T.tipo = {dtype}")
        self.registrar("DECLARACION", nodo, f"Tipo declarado {dtype}; se hereda a los identificadores")

        for hijo in nodo.get("children", []):
            nombre = nombre_identificador(hijo)
            if nombre is None:
                continue
            self.anotar(hijo, dtype=dtype, regla=f"id.dtype = L.dtype = {dtype} (heredado)")
            self.registrar("HEREDAR", hijo, f"{nombre}.dtype = {dtype}")

            previo = self.tabla.buscar_en_ambito_actual(nombre)
            if previo is not None:
                previo.agregar_linea(hijo.get("line"))
                self.error(E_DUPLICADO, hijo,
                           f"'{nombre}' ya fue declarado en la línea {previo.lineas[0]} "
                           f"como {previo.tipo} en el ámbito '{previo.ambito}'")
                continue

            simbolo = self.tabla.insertar(nombre, dtype, hijo.get("line"), hijo.get("column"))
            self.anotar(hijo, ambito=simbolo.ambito, loc=simbolo.loc, offset=simbolo.offset)
            self.registrar("INSERTAR", hijo,
                           f"insertar('{nombre}', {dtype}) → bucket {simbolo.bucket}, "
                           f"loc {simbolo.loc}, offset {simbolo.offset}, ámbito '{simbolo.ambito}'")

    # asignacion → id = expresion ;
    #   verificar compatible(id.tipo, E.tipo); int → float permitido
    def asignacion(self, nodo):
        izquierdo = nodo.get("left")
        derecho = nodo.get("right")
        tipo_id = self.identificador(izquierdo)

        if derecho is None:
            self.anotar(nodo, tipo=tipo_id)
            return

        tipo_expr, valor = self.expresion(derecho)
        nombre = nombre_identificador(izquierdo)

        if ERROR in (tipo_id, tipo_expr):
            self.anotar(nodo, tipo=ERROR)
            return

        if tipo_id == tipo_expr:
            self.anotar(nodo, tipo=tipo_id, val=valor, verificacion="ok",
                        regla=f"id.tipo ({tipo_id}) = E.tipo ({tipo_expr})")
            self.registrar("VERIFICAR", nodo, f"Asignación a '{nombre}': {tipo_id} ← {tipo_expr} (compatible)")
        elif tipo_id == FLOAT and tipo_expr == INT:
            _, valor = self.convertir(derecho, tipo_expr, valor, FLOAT)
            self.anotar(nodo, tipo=FLOAT, val=valor, verificacion="ok (int → float)",
                        regla="id.tipo = float, E.tipo = int → inttofloat(E)")
            self.registrar("VERIFICAR", nodo, f"Asignación a '{nombre}': float ← int (conversión implícita)")
        elif tipo_id == INT and tipo_expr == FLOAT:
            self.anotar(nodo, tipo=ERROR, verificacion="error")
            self.error(E_CONVERSION, nodo,
                       f"no se puede asignar un valor float a '{nombre}' de tipo int "
                       "(conversión float → int no permitida, hay pérdida de precisión)")
        else:
            self.anotar(nodo, tipo=ERROR, verificacion="error")
            self.error(E_ASIGNACION, nodo,
                       f"'{nombre}' es de tipo {tipo_id} y la expresión es de tipo {tipo_expr}")

    # id ++ | id --   → id.tipo debe ser numérico
    def incremento(self, nodo):
        argumento = nodo.get("argument")
        tipo = self.identificador(argumento)
        op = nodo.get("type")
        if tipo == ERROR:
            self.anotar(nodo, tipo=ERROR)
        elif tipo in NUMERICOS:
            self.anotar(nodo, tipo=tipo, verificacion="ok", regla=f"id.tipo = {tipo} (numérico)")
            self.registrar("VERIFICAR", nodo, f"'{op}' aplicado a {tipo}: válido")
        else:
            self.anotar(nodo, tipo=ERROR, verificacion="error")
            self.error(E_OPERADOR, nodo,
                       f"el operador '{op}' requiere un operando int o float y "
                       f"'{nombre_identificador(argumento)}' es {tipo}")

    def sent_in(self, nodo):
        tipo = self.identificador(nodo.get("identifier"))
        self.anotar(nodo, tipo=tipo)

    def sent_out(self, nodo):
        expresion = nodo.get("expression")
        if texto_cadena(expresion) is not None:
            # Cadena de texto: sólo puede usarse como dato de salida
            self.anotar(expresion, tipo=CADENA, regla="cadena.tipo = cadena")
            self.anotar(nodo, tipo=CADENA)
            self.registrar("VERIFICAR", nodo, "cout de una cadena de texto: válido")
            return
        tipo, valor = self.expresion(expresion)
        self.anotar(nodo, tipo=tipo, val=valor)

    def condicion(self, nodo_cond, nodo_sentencia, construccion):
        tipo, _ = self.expresion(nodo_cond)
        if tipo == ERROR:
            return
        if tipo == BOOL:
            self.anotar(nodo_sentencia, verificacion=f"condición bool")
            self.registrar("VERIFICAR", nodo_sentencia, f"Condición de {construccion}: bool (válida)")
        else:
            self.anotar(nodo_sentencia, verificacion="error")
            self.error(E_CONDICION, nodo_cond if isinstance(nodo_cond, dict) and nodo_cond.get("line") else nodo_sentencia,
                       f"la condición de '{construccion}' debe ser bool y es {tipo}")

    def seleccion(self, nodo):
        self.condicion(nodo.get("test"), nodo, "if")
        self.lista(nodo.get("consequent"))
        self.lista(nodo.get("alternate"))

    def iteracion(self, nodo):
        self.condicion(nodo.get("test"), nodo, "while")
        self.con_ambito(nodo, "while", lambda: self.lista(nodo.get("body")))

    def repeticion(self, nodo):
        self.lista(nodo.get("body"))
        cond = nodo.get("Cond. de término") or {}
        self.condicion(cond.get("expresion"), cond, nodo.get("type"))

    def bloque(self, nodo):
        self.con_ambito(nodo, "bloque", lambda: self.lista(nodo.get("body")))

    def con_ambito(self, nodo, prefijo, cuerpo):
        """Los cuerpos entre llaves pueden contener declaraciones, por lo que
        abren un ámbito anidado. Las búsquedas se resuelven del ámbito más
        interno al más externo."""
        self.contador_bloques += 1
        nombre = f"{prefijo}#{self.contador_bloques}@L{nodo.get('line', '?')}"
        self.tabla.entrar_ambito(nombre)
        self.registrar("AMBITO", nodo, f"Se abre el ámbito '{nombre}'")
        cuerpo()
        self.tabla.salir_ambito()
        self.registrar("AMBITO", nodo, f"Se cierra el ámbito '{nombre}'")

    def sentencia_switch(self, nodo):
        tipo, _ = self.expresion(nodo.get("discriminant"))
        if tipo not in (INT, ERROR):
            self.error(E_INCOMPATIBLE, nodo,
                       f"la expresión del switch debe ser int y es {tipo}")
        self.anotar(nodo, tipo=tipo)
        for caso in nodo.get("cases", []):
            prueba = caso.get("test")
            if prueba is not None:
                tipo_caso, valor = self.expresion(prueba)
                self.anotar(caso, tipo=tipo_caso, val=valor)
                if tipo == INT and tipo_caso not in (INT, ERROR):
                    self.error(E_INCOMPATIBLE, caso,
                               f"el valor del case es {tipo_caso} y el switch es int")
            self.lista(caso.get("consequent"))

    # ════════════════════════════════════════════
    # EXPRESIONES — devuelven (tipo, val) y anotan el nodo
    # ════════════════════════════════════════════

    def identificador(self, nodo):
        """Uso de identificador → búsqueda en la tabla de símbolos."""
        nombre = nombre_identificador(nodo)
        if nombre is None:
            return ERROR
        simbolo = self.tabla.buscar(nombre)
        if simbolo is None:
            self.anotar(nodo, tipo=ERROR)
            self.registrar("BUSCAR", nodo, f"buscar('{nombre}') → no encontrado")
            self.error(E_NO_DECLARADO, nodo, f"'{nombre}' no ha sido declarado")
            return ERROR
        simbolo.agregar_linea(nodo.get("line"))
        self.anotar(nodo, tipo=simbolo.tipo, ambito=simbolo.ambito, loc=simbolo.loc,
                    regla=f"id.tipo = buscar('{nombre}').tipo = {simbolo.tipo}")
        self.registrar("BUSCAR", nodo,
                       f"buscar('{nombre}') → {simbolo.tipo}, loc {simbolo.loc}, "
                       f"ámbito '{simbolo.ambito}'")
        return simbolo.tipo

    def expresion(self, nodo):
        if not isinstance(nodo, dict):
            return ERROR, None
        tipo = nodo.get("type", "")

        if tipo.startswith("Error"):
            return ERROR, None

        literal = lexema_literal(nodo)
        if literal is not None:
            if literal in ("true", "false"):
                valor = literal == "true"
                self.anotar(nodo, tipo=BOOL, val=valor,
                            regla=f"bool.tipo = bool, bool.val = {literal}")
                return BOOL, valor
            if "." in literal:
                resultado, valor = FLOAT, float(literal)
            else:
                resultado, valor = INT, int(literal)
            self.anotar(nodo, tipo=resultado, val=valor,
                        regla=f"num.tipo = {resultado}, num.val = {literal}")
            return resultado, valor

        if nombre_identificador(nodo) is not None:
            # El valor de una variable se conoce hasta la ejecución.
            return self.identificador(nodo), None

        if tipo == "!":
            return self.negacion(nodo)

        if "left" in nodo and "right" in nodo:
            return self.binaria(nodo)

        return ERROR, None

    def negacion(self, nodo):
        tipo, valor = self.expresion(nodo.get("argument"))
        if tipo == ERROR:
            self.anotar(nodo, tipo=ERROR)
            return ERROR, None
        if tipo != BOOL:
            self.anotar(nodo, tipo=ERROR)
            self.error(E_OPERADOR, nodo, f"el operador '!' requiere un operando bool y recibió {tipo}")
            return ERROR, None
        resultado = (not valor) if valor is not None else None
        self.anotar(nodo, tipo=BOOL, val=resultado, regla="E.tipo = bool si E1.tipo = bool")
        return BOOL, resultado

    def binaria(self, nodo):
        op = nodo.get("type")
        izq, der = nodo.get("left"), nodo.get("right")
        tipo_izq, val_izq = self.expresion(izq)
        tipo_der, val_der = self.expresion(der)

        if ERROR in (tipo_izq, tipo_der):
            self.anotar(nodo, tipo=ERROR)
            return ERROR, None

        descripcion = f"{tipo_izq} {op} {tipo_der}"

        if op in OPS_ARITMETICOS or op == "%":
            if BOOL in (tipo_izq, tipo_der):
                return self.fallo(nodo, E_OPERADOR,
                                  f"el operador aritmético '{op}' no admite operandos bool ({descripcion})")
            if op == "%" and FLOAT in (tipo_izq, tipo_der):
                return self.fallo(nodo, E_OPERADOR,
                                  f"el operador '%' requiere operandos int ({descripcion})")
            resultado = FLOAT if FLOAT in (tipo_izq, tipo_der) else INT
            tipo_izq, val_izq = self.convertir(izq, tipo_izq, val_izq, resultado)
            tipo_der, val_der = self.convertir(der, tipo_der, val_der, resultado)
            valor = self.evaluar(op, val_izq, val_der, resultado)
            regla = f"E.tipo = max({descripcion.replace(f' {op} ', ', ')}) = {resultado}"

        elif op in OPS_RELACIONALES:
            if BOOL in (tipo_izq, tipo_der):
                return self.fallo(nodo, E_OPERADOR,
                                  f"el operador relacional '{op}' requiere operandos numéricos ({descripcion})")
            comun = FLOAT if FLOAT in (tipo_izq, tipo_der) else INT
            tipo_izq, val_izq = self.convertir(izq, tipo_izq, val_izq, comun)
            tipo_der, val_der = self.convertir(der, tipo_der, val_der, comun)
            resultado = BOOL
            valor = self.evaluar(op, val_izq, val_der, BOOL)
            regla = f"E.tipo = bool (operandos {descripcion.replace(f' {op} ', ', ')})"

        elif op in OPS_IGUALDAD:
            ambos_numericos = tipo_izq in NUMERICOS and tipo_der in NUMERICOS
            if not ambos_numericos and tipo_izq != tipo_der:
                return self.fallo(nodo, E_INCOMPATIBLE,
                                  f"no se pueden comparar con '{op}' operandos {tipo_izq} y {tipo_der}")
            if ambos_numericos:
                comun = FLOAT if FLOAT in (tipo_izq, tipo_der) else INT
                tipo_izq, val_izq = self.convertir(izq, tipo_izq, val_izq, comun)
                tipo_der, val_der = self.convertir(der, tipo_der, val_der, comun)
            resultado = BOOL
            valor = self.evaluar(op, val_izq, val_der, BOOL)
            regla = f"E.tipo = bool (operandos {descripcion.replace(f' {op} ', ', ')})"

        elif op in OPS_LOGICOS:
            if tipo_izq != BOOL or tipo_der != BOOL:
                return self.fallo(nodo, E_OPERADOR,
                                  f"el operador lógico '{op}' requiere operandos bool ({descripcion})")
            resultado = BOOL
            valor = self.evaluar(op, val_izq, val_der, BOOL)
            regla = "E.tipo = bool si E1.tipo = E2.tipo = bool"

        else:
            return ERROR, None

        self.anotar(nodo, tipo=resultado, val=valor, regla=regla)
        detalle = f"'{op}': {descripcion} → {resultado}"
        if valor is not None:
            detalle += f", val = {formatear_valor(valor)}"
        self.registrar("SINTETIZAR", nodo, detalle)
        return resultado, valor

    def fallo(self, nodo, categoria, mensaje):
        self.anotar(nodo, tipo=ERROR)
        self.error(categoria, nodo, mensaje)
        return ERROR, None

    @staticmethod
    def evaluar(op, a, b, tipo):
        """Calcula el valor de una expresión constante. Si algún operando se
        conoce hasta la ejecución (o la operación no es válida, como una
        división entre cero) el valor queda indeterminado (None)."""
        if a is None or b is None:
            return None
        try:
            if op == "+":
                v = a + b
            elif op == "-":
                v = a - b
            elif op == "*":
                v = a * b
            elif op == "/":
                if b == 0:
                    return None
                if tipo == INT:
                    v = abs(a) // abs(b) * (1 if (a >= 0) == (b >= 0) else -1)
                else:
                    v = a / b
            elif op == "%":
                if b == 0:
                    return None
                cociente = abs(a) // abs(b) * (1 if (a >= 0) == (b >= 0) else -1)
                v = a - b * cociente
            elif op == "^":
                if tipo == INT and b < 0:
                    return None
                v = a ** b
                if isinstance(v, complex):
                    return None
            elif op == "<":
                v = a < b
            elif op == "<=":
                v = a <= b
            elif op == ">":
                v = a > b
            elif op == ">=":
                v = a >= b
            elif op == "==":
                v = a == b
            elif op == "!=":
                v = a != b
            elif op == "&&":
                v = a and b
            elif op == "||":
                v = a or b
            else:
                return None
        except (OverflowError, ZeroDivisionError):
            return None
        if isinstance(v, float) and not isinstance(v, bool):
            v = round(v, 6)
        return v


# ════════════════════════════════════════════
# EVALUACIÓN DEL ÁRBOL ANOTADO
# ════════════════════════════════════════════

class Evaluador:
    """Segunda pasada: ejecuta el árbol anotado para obtener el atributo val
    de variables, asignaciones, ++/--, salidas y condiciones.

    Usa los atributos de la primera pasada (tipo, loc, conversion) y guarda el
    valor actual de cada variable por su dirección (loc) de la tabla de
    símbolos. Sigue el flujo del programa: en un if sólo se ejecuta la rama
    elegida y los ciclos se repiten mientras su condición lo indique.

    Cuando un valor no puede conocerse (cin, una condición que depende de él o
    un ciclo que supera el límite de iteraciones) las variables afectadas
    quedan como desconocidas en lugar de forzar un valor."""

    LIMITE_ITERACIONES = 1000

    def __init__(self, analizador):
        self.analizador = analizador
        self.tabla = analizador.tabla
        self.valores = {}           # loc → valor actual

    # ──── Utilidades ────

    def registrar(self, accion, nodo, detalle):
        self.analizador.registrar(accion, nodo, detalle)

    @staticmethod
    def sem(nodo):
        return nodo.get("sem", {}) if isinstance(nodo, dict) else {}

    def anotar_valor(self, nodo, valor):
        """El val anotado es el de la última ejecución del nodo."""
        if not isinstance(nodo, dict):
            return
        sem = nodo.setdefault("sem", {})
        if valor is None:
            sem.pop("val", None)
        else:
            sem["val"] = valor

    def simbolo(self, nodo):
        loc = self.sem(nodo).get("loc")
        if loc is None or loc >= len(self.tabla.orden):
            return None
        return self.tabla.orden[loc]

    @staticmethod
    def texto(valor):
        return "desconocido" if valor is None else formatear_valor(valor)

    # ──── Punto de entrada ────

    def ejecutar(self, arbol):
        if not isinstance(arbol, dict):
            return
        self.registrar("EVALUACION", arbol,
                       "Inicia la evaluación del árbol anotado (ejecución de las sentencias)")
        self.lista(arbol.get("body"))
        for simbolo in self.tabla.orden:
            simbolo.valor = self.valores.get(simbolo.loc)
        self.registrar("EVALUACION", arbol, "Termina la evaluación; valores finales en la tabla de símbolos")

    # ════════════════════════════════════════════
    # SENTENCIAS
    # ════════════════════════════════════════════

    def lista(self, nodos):
        for nodo in nodos or []:
            self.sentencia(nodo)

    def sentencia(self, nodo):
        if not isinstance(nodo, dict):
            return
        manejador = {
            "declaracion": self.declaracion,
            "=": self.asignacion,
            "++": self.incremento,
            "--": self.incremento,
            "cin": self.sent_in,
            "cout": self.sent_out,
            "if": self.seleccion,
            "while": self.iteracion,
            "do-while": self.repeticion,
            "do-until": self.repeticion,
            "bloque": lambda n: self.lista(n.get("body")),
            "switch": self.sentencia_switch,
        }.get(nodo.get("type", ""))
        if manejador:
            manejador(nodo)

    def declaracion(self, nodo):
        # Una variable declarada no tiene valor hasta que se le asigna uno
        for hijo in nodo.get("children", []):
            simbolo = self.simbolo(hijo)
            if simbolo is not None:
                self.valores[simbolo.loc] = None

    def asignacion(self, nodo):
        izquierdo, derecho = nodo.get("left"), nodo.get("right")
        simbolo = self.simbolo(izquierdo)
        if derecho is None or simbolo is None or self.sem(nodo).get("tipo") == ERROR:
            self.registrar("OMITIR", nodo,
                           f"Asignación a '{nombre_identificador(izquierdo)}' no se ejecuta (tiene un error semántico)")
            return
        valor = self.expresion(derecho)
        if valor is not None and simbolo.tipo == FLOAT and not isinstance(valor, float):
            valor = float(valor)
        self.valores[simbolo.loc] = valor
        self.anotar_valor(nodo, valor)
        self.anotar_valor(izquierdo, valor)
        self.registrar("ASIGNAR", nodo, f"{simbolo.nombre} ← {self.texto(valor)}")

    def incremento(self, nodo):
        argumento = nodo.get("argument")
        simbolo = self.simbolo(argumento)
        if simbolo is None or self.sem(nodo).get("tipo") == ERROR:
            return
        anterior = self.valores.get(simbolo.loc)
        valor = None
        if anterior is not None:
            valor = anterior + 1 if nodo.get("type") == "++" else anterior - 1
            if isinstance(valor, float):
                valor = round(valor, 6)
        self.valores[simbolo.loc] = valor
        self.anotar_valor(nodo, valor)
        self.anotar_valor(argumento, valor)
        if anterior is None:
            detalle = f"{simbolo.nombre}{nodo.get('type')}: {simbolo.nombre} no tiene un valor conocido"
        else:
            detalle = f"{simbolo.nombre}{nodo.get('type')}: {self.texto(anterior)} → {self.texto(valor)}"
        self.registrar("ASIGNAR", nodo, detalle)

    def sent_in(self, nodo):
        identificador = nodo.get("identifier")
        simbolo = self.simbolo(identificador)
        if simbolo is None:
            return
        self.valores[simbolo.loc] = None
        self.anotar_valor(identificador, None)
        self.analizador.anotar(nodo, entrada="valor leído en ejecución")
        self.registrar("LEER", nodo, f"cin {simbolo.nombre}: el valor se conoce hasta la ejecución")

    def sent_out(self, nodo):
        texto = texto_cadena(nodo.get("expression"))
        if texto is not None:
            self.registrar("MOSTRAR", nodo, f"cout → {json.dumps(texto, ensure_ascii=False)}")
            return
        valor = self.expresion(nodo.get("expression"))
        self.anotar_valor(nodo, valor)
        self.registrar("MOSTRAR", nodo, f"cout → {self.texto(valor)}")

    def condicion(self, expresion, nodo, construccion):
        valor = self.expresion(expresion)
        self.registrar("CONDICION", nodo, f"Condición de {construccion} = {self.texto(valor)}")
        return valor

    def seleccion(self, nodo):
        valor = self.condicion(nodo.get("test"), nodo, "if")
        if valor is True:
            self.analizador.anotar(nodo, rama="then")
            self.lista(nodo.get("consequent"))
        elif valor is False:
            self.analizador.anotar(nodo, rama="else")
            self.lista(nodo.get("alternate"))
        else:
            # Condición desconocida: se ejecutan ambas ramas y sólo se
            # conservan los valores en los que coinciden.
            self.analizador.anotar(nodo, rama="ambas (condición desconocida)")
            inicio = dict(self.valores)
            self.lista(nodo.get("consequent"))
            rama_then = self.valores
            self.valores = dict(inicio)
            self.lista(nodo.get("alternate"))
            for loc in set(rama_then) | set(self.valores):
                if rama_then.get(loc) != self.valores.get(loc):
                    self.valores[loc] = None

    def iteracion(self, nodo):
        iteraciones = 0
        while True:
            valor = self.condicion(nodo.get("test"), nodo, "while")
            if valor is False:
                break
            if valor is None or iteraciones >= self.LIMITE_ITERACIONES:
                self.desconocer(nodo, "while")
                break
            self.lista(nodo.get("body"))
            iteraciones += 1
        self.analizador.anotar(nodo, iteraciones=iteraciones)

    def repeticion(self, nodo):
        cond = nodo.get("Cond. de término") or {}
        until = nodo.get("type") == "do-until"
        iteraciones = 0
        while True:
            self.lista(nodo.get("body"))
            iteraciones += 1
            valor = self.condicion(cond.get("expresion"), cond, nodo.get("type"))
            if valor is None or iteraciones >= self.LIMITE_ITERACIONES:
                self.desconocer(nodo, nodo.get("type"))
                break
            # do-while repite mientras sea verdadera; do-until hasta que lo sea
            if valor == until:
                break
        self.analizador.anotar(nodo, iteraciones=iteraciones)

    def sentencia_switch(self, nodo):
        valor = self.expresion(nodo.get("discriminant"))
        if valor is None:
            self.desconocer(nodo, "switch")
            return
        casos = nodo.get("cases", [])
        elegido = next((c for c in casos if c.get("test") is not None
                        and self.sem(c).get("val") == valor), None)
        if elegido is None:
            elegido = next((c for c in casos if c.get("type") == "default"), None)
        if elegido is not None:
            self.registrar("CONDICION", nodo, f"switch ({formatear_valor(valor)}) → {elegido.get('type')}")
            self.lista(elegido.get("consequent"))

    def desconocer(self, nodo, construccion):
        """Las variables modificadas dentro de una construcción cuyo número de
        ejecuciones no puede determinarse quedan con valor desconocido."""
        afectadas = []

        def recorrer(n):
            if isinstance(n, list):
                for h in n:
                    recorrer(h)
            elif isinstance(n, dict):
                objetivo = {"=": "left", "++": "argument", "--": "argument",
                            "cin": "identifier"}.get(n.get("type"))
                simbolo = self.simbolo(n.get(objetivo)) if objetivo else None
                if simbolo is not None:
                    self.valores[simbolo.loc] = None
                    afectadas.append(simbolo.nombre)
                for k, v in n.items():
                    if k != "sem":
                        recorrer(v)

        recorrer(nodo)
        if afectadas:
            self.registrar("DESCONOCIDO", nodo,
                           f"No se puede determinar cuántas veces se ejecuta el {construccion}: "
                           f"{', '.join(dict.fromkeys(afectadas))} queda(n) con valor desconocido")

    # ════════════════════════════════════════════
    # EXPRESIONES — devuelven el valor y lo anotan en el nodo
    # ════════════════════════════════════════════

    def expresion(self, nodo):
        if not isinstance(nodo, dict):
            return None
        sem = self.sem(nodo)
        if sem.get("tipo") == ERROR:
            return None

        if lexema_literal(nodo) is not None:
            return sem.get("val")

        if nombre_identificador(nodo) is not None:
            simbolo = self.simbolo(nodo)
            valor = self.valores.get(simbolo.loc) if simbolo is not None else None
            return self.promover(nodo, valor)

        if nodo.get("type") == "!":
            valor = self.expresion(nodo.get("argument"))
            valor = (not valor) if valor is not None else None
            self.anotar_valor(nodo, valor)
            return valor

        if "left" in nodo and "right" in nodo:
            op = nodo.get("type")
            izq = self.expresion(nodo.get("left"))
            der = self.expresion(nodo.get("right"))
            if op == "&&" and False in (izq, der):
                valor = False
            elif op == "||" and True in (izq, der):
                valor = True
            else:
                # Un nodo promovido se calcula con su tipo original (int) y
                # después se convierte, p. ej. 1/3 es división entera.
                tipo = INT if sem.get("conversion") else sem.get("tipo")
                valor = AnalizadorSemantico.evaluar(op, izq, der, tipo if tipo in NUMERICOS else BOOL)
            return self.promover(nodo, valor)

        return None

    def promover(self, nodo, valor):
        if valor is not None and self.sem(nodo).get("conversion") and not isinstance(valor, bool):
            valor = float(valor)
        self.anotar_valor(nodo, valor)
        return valor


# ════════════════════════════════════════════
# REPORTES DE TEXTO (evidencias de la fase)
# ════════════════════════════════════════════

CLAVES_OCULTAS = {"type", "line", "column", "sem"}


def formatear_sem(sem):
    orden = ["tipo", "dtype", "val", "conversion", "ambito", "loc", "offset",
             "verificacion", "rama", "iteraciones", "entrada", "error", "variables", "errores"]
    partes = []
    for clave in orden:
        if clave in sem:
            partes.append(f"{clave}={formatear_valor(sem[clave])}")
    return "⟨" + ", ".join(partes) + "⟩" if partes else ""


def arbol_texto(nodo, anotado=False):
    lineas = []

    def etiqueta(n, clave):
        if isinstance(n, dict):
            base = n.get("type", clave)
            if clave and clave not in ("", None) and not clave.startswith("["):
                base = f"{clave}: {base}"
            extras = [f"{k}={v}" for k, v in n.items()
                      if k not in CLAVES_OCULTAS and not isinstance(v, (dict, list)) and v is not None]
            if extras:
                base += "  " + " ".join(extras)
            if n.get("line"):
                base += f"  (L{n['line']})"
            if anotado and n.get("sem"):
                base += "  " + formatear_sem(n["sem"])
            return base
        if isinstance(n, list):
            return f"{clave} [{len(n)}]"
        return f"{clave}: {n}"

    def hijos(n):
        if isinstance(n, list):
            return [(f"[{i}]", h) for i, h in enumerate(n)]
        if isinstance(n, dict):
            return [(k, v) for k, v in n.items()
                    if k not in CLAVES_OCULTAS and isinstance(v, (dict, list))]
        return []

    def visitar(n, clave, prefijo, ultimo, raiz=False):
        conector = "" if raiz else ("└── " if ultimo else "├── ")
        lineas.append(prefijo + conector + etiqueta(n, clave))
        nuevo_prefijo = prefijo if raiz else prefijo + ("    " if ultimo else "│   ")
        lista_hijos = hijos(n)
        for i, (k, h) in enumerate(lista_hijos):
            visitar(h, k, nuevo_prefijo, i == len(lista_hijos) - 1)

    visitar(nodo, "", "", True, raiz=True)
    return "\n".join(lineas)


def tabla_texto(tabla):
    encabezado = (f"{'#':>3}  {'Nombre':<14}{'Tipo':<7}{'Ámbito':<22}{'Loc':>4}{'Offset':>8}"
                  f"{'Bucket':>8}  {'Valor':<12}Líneas")
    filas = [encabezado, "-" * (len(encabezado) + 20)]
    for i, s in enumerate(tabla["symbols"], 1):
        valor = "—" if s["value"] is None else formatear_valor(s["value"])
        filas.append(f"{i:>3}  {s['name']:<14}{s['type']:<7}{s['scope']:<22}{s['loc']:>4}"
                     f"{s['offset']:>8}{s['bucket']:>8}  {valor:<12}{', '.join(map(str, s['lines']))}")
    filas.append("")
    filas.append(f"Tabla hash de {tabla['size']} posiciones (encadenamiento). Buckets ocupados:")
    for b in tabla["buckets"]:
        filas.append(f"  [{b['index']:>3}] → " + " → ".join(b["chain"]))
    return "\n".join(filas)


def errores_texto(errores):
    if not errores:
        return "No se detectaron errores semánticos."
    return "\n".join(
        f"{e['code']}  Línea {e.get('line') or '?'}, Col {e.get('column') or '?'}:  {e['message']}"
        for e in errores)


def recorrido_texto(recorrido):
    return "\n".join(
        f"{r['step']:>4}  L{r['line'] if r['line'] is not None else '?':<4} {r['action']:<12} {r['detail']}"
        for r in recorrido)


# ════════════════════════════════════════════
# ENTRADA / SALIDA
# ════════════════════════════════════════════

def ejecutar_fases(codigo):
    """Corre las fases léxica, sintáctica y semántica. Devuelve los objetos
    internos (árbol anotado y tabla de símbolos) que necesita la generación
    de código, además de los errores de cada fase."""
    resultado_lexico = lexer_module.analizar(codigo)
    tokens = [
        sintactico_module.Token(t.get("type"), t.get("lexeme"), t.get("line"), t.get("column"))
        for t in resultado_lexico.get("tokens", [])
    ]
    tokens.append(sintactico_module.Token(
        "EOF", "",
        tokens[-1].line if tokens else 1,
        tokens[-1].column if tokens else 1))

    parser = sintactico_module.Parser(tokens)
    ast = parser.parse()

    analizador = AnalizadorSemantico()
    anotado = analizador.analizar(ast)
    Evaluador(analizador).ejecutar(anotado)
    return {
        "ast": ast,
        "annotatedAst": anotado,
        "analizador": analizador,
        "lexErrors": resultado_lexico.get("errors", []),
        "syntaxErrors": parser.errores,
    }


def analizar_fuente(codigo):
    fases = ejecutar_fases(codigo)
    ast, anotado, analizador = fases["ast"], fases["annotatedAst"], fases["analizador"]
    tabla = analizador.tabla.to_json()

    errores_lexicos = fases["lexErrors"]
    errores_sintacticos = fases["syntaxErrors"]

    return {
        "ast": ast,
        "annotatedAst": anotado,
        "symbolTable": tabla,
        "trace": analizador.recorrido,
        "errors": analizador.errores,
        "lexErrors": errores_lexicos,
        "syntaxErrors": errores_sintacticos,
        "summary": {
            "symbols": len(tabla["symbols"]),
            "semanticErrors": len(analizador.errores),
            "lexErrors": len(errores_lexicos),
            "syntaxErrors": len(errores_sintacticos),
            "valid": not (analizador.errores or errores_lexicos or errores_sintacticos),
        },
        "reports": {
            "ast_original.txt": arbol_texto(ast),
            "ast_anotado.txt": arbol_texto(anotado, anotado=True),
            "tabla_simbolos.txt": tabla_texto(tabla),
            "errores_semanticos.txt": errores_texto(analizador.errores),
            "recorrido_semantico.txt": recorrido_texto(analizador.recorrido),
        },
    }


def main():
    try:
        argumentos = sys.argv[1:]
        directorio_reportes = None
        if "--reportes" in argumentos:
            i = argumentos.index("--reportes")
            directorio_reportes = Path(argumentos[i + 1])
            del argumentos[i:i + 2]

        if argumentos:
            codigo = Path(argumentos[0]).read_text(encoding="utf-8")
        else:
            codigo = sys.stdin.read()

        resultado = analizar_fuente(codigo)

        if directorio_reportes is not None:
            directorio_reportes.mkdir(parents=True, exist_ok=True)
            for nombre, contenido in resultado["reports"].items():
                (directorio_reportes / nombre).write_text(contenido + "\n", encoding="utf-8")

        print(json.dumps(resultado, ensure_ascii=False, indent=2))
    except Exception as error:
        sys.stderr.write(f"[semantico] {error}\n")
        sys.exit(1)


if __name__ == "__main__":
    main()
