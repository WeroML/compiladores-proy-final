# Analizador sintactico — Recursive Descent Parser
# Gramática base implementada:
#   programa → main { lista_declaracion }
#   lista_declaracion → (declaracion)*
#   declaracion → declaracion_variable | sentencia
#   declaracion_variable → tipo identificador (, identificador)* ;
#   tipo → int | float | bool
#   sentencia → seleccion | iteracion | repeticion | sent_in | sent_out | asignacion
#   seleccion → if expresion then lista_sentencias [else lista_sentencias] end
#   iteracion → while expresion (lista_sentencias end | { lista_declaracion } [;])
#   repeticion → do lista_sentencias (while | until) expresion
#   sent_in → cin [>>] id ;
#   sent_out → cout [<<] (cadena | expresion) ;
#   asignacion → id = sent_expresion | id ++ ; | id -- ;
#   sent_expresion → expresion ; | ;
#   expresion → expresion_relacional (log_op expresion_relacional)*
#   log_op → && | ||
#   expresion_relacional → expresion_simple [rel_op expresion_simple]
#   expresion_simple → termino (suma_op termino)*
#   termino → factor (mult_op factor)*
#   factor → componente (pot_op componente)*
#   componente → ( expresion ) | numero | true | false | id | '!' componente

import json
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPT_DIR))

try:
    import lexer as lexer_module
except Exception:
    lexer_module = None

PALABRAS_TIPO = {"int", "float", "bool"}


class Token:
    def __init__(self, tipo, lexema, linea, columna):
        self.type = tipo
        self.lexeme = lexema
        self.line = linea
        self.column = columna


class Parser:
    def __init__(self, tokens):
        self.tokens = self.fusionar_tokens(tokens)
        self.actual = 0
        self.errores = []

    # ──── Pre-procesamiento ────

    def fusionar_tokens(self, tokens):
        """Fusiona operadores compuestos que pudieron quedar separados
        por saltos de línea en el código fuente."""
        pares = {
            ("+", "+"): ("INCREMENTO", "++"),
            ("-", "-"): ("DECREMENTO", "--"),
            ("=", "="): ("RELACIONAL", "=="),
            ("!", "="): ("RELACIONAL", "!="),
            ("<", "="): ("RELACIONAL", "<="),
            (">", "="): ("RELACIONAL", ">="),
            (">", ">"): ("ENTRADA", ">>"),
            ("<", "<"): ("SALIDA", "<<"),
        }
        procesados = []
        i = 0
        while i < len(tokens):
            tok = tokens[i]
            if i + 1 < len(tokens):
                sig = tokens[i + 1]
                par = pares.get((tok.lexeme, sig.lexeme))
                if par:
                    procesados.append(Token(par[0], par[1], tok.line, tok.column))
                    i += 2
                    continue
            procesados.append(tok)
            i += 1
        return procesados

    # ──── Utilidades de navegación ────

    def es_fin(self):
        return self.tokens[self.actual].type == "EOF"

    def token_actual(self):
        return self.tokens[self.actual]

    def avanzar(self):
        if not self.es_fin():
            self.actual += 1
        return self.tokens[self.actual - 1]

    def coincide(self, tipo=None, lexema=None):
        if self.es_fin():
            return False
        tok = self.token_actual()
        if tipo and tok.type != tipo:
            return False
        if lexema and tok.lexeme != lexema:
            return False
        return True

    def consumir(self, tipo=None, lexema=None, mensaje="", esperado=""):
        if self.coincide(tipo, lexema):
            return self.avanzar()
        tok = self.token_actual()
        self.registrar_error(tok, mensaje or "Error de sintaxis", esperado)
        return None

    def registrar_error(self, tok, mensaje, esperado=""):
        self.errores.append({
            "message": mensaje,
            "line": tok.line,
            "column": tok.column,
            "expected": esperado,
            "found": tok.lexeme,
            "type": "SINTACTICO",
        })

    # ──── Recuperación de errores (Panic Mode) ────

    def sincronizar(self):
        """Avanza hasta encontrar un punto de anclaje seguro para reanudar."""
        while not self.es_fin():
            tok = self.token_actual()
            # Delimitadores estructurales
            if tok.type == "SIMBOLO" and tok.lexeme in {";", "}", "{"}:
                if tok.lexeme == ";":
                    self.avanzar()
                return
            # Palabras clave que inician o cierran bloques
            if tok.type == "PALABRA_RESERVADA" and tok.lexeme in {
                "int", "float", "bool",
                "if", "while", "do", "switch",
                "end", "else", "then",
                "case", "default",
                "cin", "cout",
                "until",
            }:
                return
            # Identificadores (posible inicio de asignación)
            if tok.type == "IDENTIFICADOR":
                return
            self.avanzar()

    # ──── Helpers ────

    @staticmethod
    def pos(tok):
        """Posición (línea, columna) de un token, que se conserva en el AST
        para que las fases posteriores (semántica) puedan reportar errores."""
        if tok is None:
            return {}
        return {"line": tok.line, "column": tok.column}

    def es_tipo_actual(self):
        if self.es_fin():
            return False
        return self.token_actual().lexeme in PALABRAS_TIPO

    def es_inicio_sentencia(self):
        """Determina si el token actual puede iniciar una sentencia válida."""
        if self.es_fin():
            return False
        tok = self.token_actual()
        if tok.type == "IDENTIFICADOR":
            return True
        if tok.type == "PALABRA_RESERVADA" and tok.lexeme in {
            "if", "while", "do", "cin", "cout", "switch",
        }:
            return True
        # Extensión: bloques con llaves
        if tok.type == "SIMBOLO" and tok.lexeme == "{":
            return True
        return False

    # ──── PUNTO DE ENTRADA ────

    def parse(self):
        return self.programa()

    # ════════════════════════════════════════════
    # ESTRUCTURA DEL PROGRAMA
    # ════════════════════════════════════════════

    # programa → main { lista_declaracion }
    def programa(self):
        if not self.coincide("PALABRA_RESERVADA", "main"):
            self.registrar_error(self.token_actual(), "Se esperaba 'main' al inicio", "main")
        else:
            self.avanzar()

        if not self.coincide("SIMBOLO", "{"):
            self.registrar_error(self.token_actual(), "Se esperaba '{' despues de main", "{")
        else:
            self.avanzar()

        cuerpo = self.lista_declaracion()

        if not self.coincide("SIMBOLO", "}"):
            self.registrar_error(self.token_actual(), "Se esperaba '}' al final del programa", "}")
        else:
            self.avanzar()

        return {"type": "programa", "body": cuerpo, "line": 1, "column": 1}

    # lista_declaracion → (declaracion_variable | sentencia)*
    def lista_declaracion(self):
        declaraciones = []
        while not self.es_fin() and not self.coincide("SIMBOLO", "}"):
            pos_antes = self.actual
            if self.es_tipo_actual():
                decl = self.declaracion_variable()
                if decl is not None:
                    declaraciones.append(decl)
            elif self.es_inicio_sentencia():
                stmt = self.sentencia()
                if stmt is not None:
                    declaraciones.append(stmt)
            else:
                tok = self.token_actual()
                self.registrar_error(
                    tok, f"Token inesperado: '{tok.lexeme}'", "declaracion o sentencia")
                self.sincronizar()
            # Guardia de progreso
            if self.actual == pos_antes:
                self.avanzar()
        return declaraciones

    # declaracion_variable → tipo identificador (, identificador)* ;
    def declaracion_variable(self):
        tok_tipo = self.token_actual()
        tipo = self.tipo()
        if tipo is None:
            return None

        nombres = []
        while True:
            ident = self.consumir(
                "IDENTIFICADOR",
                mensaje="Se esperaba identificador",
                esperado="IDENTIFICADOR")
            if ident is None:
                self.sincronizar()
                return None
            nombres.append(ident)
            if self.coincide("SIMBOLO", ","):
                self.avanzar()
            else:
                break

        if not self.coincide("SIMBOLO", ";"):
            self.registrar_error(
                self.token_actual(),
                "Se esperaba ';' al final de la declaracion", ";")
            self.sincronizar()
        else:
            self.avanzar()

        # Construimos un solo nodo con múltiples hijos
        return {
            "type": "declaracion",
            "varType": tipo,
            "children": [
                {"type": f"Identificador: {n.lexeme}", **self.pos(n)}
                for n in nombres
            ],
            **self.pos(tok_tipo),
        }

    # tipo → int | float | bool
    def tipo(self):
        if self.es_tipo_actual():
            return self.avanzar().lexeme
        self.registrar_error(
            self.token_actual(), "Se esperaba un tipo", "int | float | bool")
        return None

    # ════════════════════════════════════════════
    # SENTENCIAS
    # ════════════════════════════════════════════

    # lista_sentencias → sentencia*  (para cuerpos de if / while / do)
    def lista_sentencias(self, stop_at_while_do=False, stop_at_until=False):
        """Parsea sentencias hasta que el token actual ya no pueda iniciar una.

        stop_at_until=True    → detiene ante 'until' (siempre cierre de do).
        stop_at_while_do=True → detiene ante el 'while' que CIERRA el do,
                                distinguiéndolo de un 'while' sentencia interna.

        Estrategia de distinción:
        - Un 'while' INTERNO siempre tiene un cuerpo: va seguido de su condición
          y luego de '{' (variante con llaves) o sentencias + 'end'.
        - El 'while' TERMINADOR del do va seguido de '(condición)' y luego de ';'.
        Se escanea la secuencia '(' ... ')' y se verifica si el token siguiente
        al ')' de cierre es ';', lo que indica terminador del do.
        """
        sentencias = []
        while self.es_inicio_sentencia():
            if stop_at_until and self.coincide("PALABRA_RESERVADA", "until"):
                break
            if stop_at_while_do and self.coincide("PALABRA_RESERVADA", "while"):
                if self._while_es_terminador_do():
                    break  # Es el while de cierre del do, salir
            pos_antes = self.actual
            stmt = self.sentencia()
            if stmt is not None:
                sentencias.append(stmt)
            if self.actual == pos_antes:
                self.avanzar()
        return sentencias

    def _while_es_terminador_do(self):
        """Determina mediante lookahead si el 'while' actual cierra un 'do'.

        Un while es TERMINADOR del do cuando tiene la forma:
            while ( condicion ) ;
        Es decir: condicion entre parentesis y, despues del ')' de cierre,
        aparece directamente ';' — sin cuerpo de ningun tipo.

        Un while INTERNO siempre tiene un cuerpo posterior al ')':
            while ( cond ) { ... }          -> variante con llaves
            while ( cond ) sentencias end   -> variante clasica
            while expr sentencias end       -> variante sin parentesis

        Algoritmo (no consume tokens):
        1. Saltar 'while'.
        2. Si no hay '(' inmediato -> while clasico interno -> False.
        3. Saltar la condicion '(' ... ')' con conteo de profundidad.
        4. Inspeccionar el token que sigue al ')' de cierre:
               ';'  -> terminador del do -> True
               '{'  -> while interno con llaves -> False
               otro -> while clasico interno -> False

        NOTA CLAVE: solo nos importa que hay INMEDIATAMENTE despues del ')'
        de la condicion, porque eso distingue inequivocamente ambos casos:
          - Terminador:       while(y==5);       -> ')' seguido de ';'
          - Interno con {}:   while(x>7){ ... }  -> ')' seguido de '{'
          - Interno clasico:  while expr ...     -> no hay '(' tras 'while'
        """
        pos = self.actual + 1
        n = len(self.tokens)

        if pos >= n:
            return False

        # Paso 2: debe haber '(' inmediatamente despues de 'while'
        if self.tokens[pos].lexeme != "(":
            return False

        # Paso 3: saltar la condicion '(' ... ')' con profundidad balanceada
        pos += 1      # saltar el '(' de apertura
        profundidad = 1
        while pos < n and profundidad > 0:
            lex = self.tokens[pos].lexeme
            if lex == "(":
                profundidad += 1
            elif lex == ")":
                profundidad -= 1
            pos += 1
        # pos apunta ahora al token INMEDIATAMENTE despues del ')' de cierre

        if pos >= n:
            return False

        # Paso 4: ';' tras el ')' => terminador; '{' o cualquier otra cosa => interno
        return self.tokens[pos].lexeme == ";"

    def _lookahead(self, n=1):
        """Devuelve el token n posiciones adelante sin avanzar, o None si no existe."""
        pos = self.actual + n
        if pos < len(self.tokens):
            return self.tokens[pos]
        return None

    # sentencia → seleccion | iteracion | repeticion | sent_in | sent_out | asignacion
    def sentencia(self):
        if self.coincide("PALABRA_RESERVADA", "if"):
            return self.seleccion()
        if self.coincide("PALABRA_RESERVADA", "while"):
            return self.iteracion()
        if self.coincide("PALABRA_RESERVADA", "do"):
            return self.repeticion()
        if self.coincide("PALABRA_RESERVADA", "cin"):
            return self.sent_in()
        if self.coincide("PALABRA_RESERVADA", "cout"):
            return self.sent_out()
        # Extensión: switch
        if self.coincide("PALABRA_RESERVADA", "switch"):
            return self.sentencia_switch()
        # Extensión: bloque { }
        if self.coincide("SIMBOLO", "{"):
            return self.bloque()
        # Asignación / Incremento: debe empezar con identificador
        if self.coincide("IDENTIFICADOR"):
            return self.asignacion()
        # Error: token no reconocido como inicio de sentencia
        tok = self.token_actual()
        desc = f"Sentencia no reconocida: '{tok.lexeme}'"
        self.registrar_error(tok, desc, "sentencia valida")
        self.sincronizar()
        return {"type": "Error", "description": desc, **self.pos(tok)}

    # ──── seleccion → if expresion then lista_sentencias [else lista_sentencias] end ────

    def seleccion(self):
        tok_if = self.avanzar()  # if
        condicion = self.expresion()

        if not self.coincide("PALABRA_RESERVADA", "then"):
            self.registrar_error(
                self.token_actual(),
                "Se esperaba 'then' despues de la condicion del if", "then")
        else:
            self.avanzar()

        consecuencia = self.lista_sentencias()
        alternativa = None

        if self.coincide("PALABRA_RESERVADA", "else"):
            self.avanzar()
            alternativa = self.lista_sentencias()

        if not self.coincide("PALABRA_RESERVADA", "end"):
            self.registrar_error(
                self.token_actual(),
                "Se esperaba 'end' para cerrar el if", "end")
        else:
            self.avanzar()
            # Consumir ';' opcional despues de 'end'
            if self.coincide("SIMBOLO", ";"):
                self.avanzar()

        return {
            "type": "if",
            "test": condicion,
            "consequent": consecuencia,
            "alternate": alternativa,
            **self.pos(tok_if),
        }

    # ──── iteracion → while expresion (lista_sentencias end | { lista_declaracion } [;]) ────

    def iteracion(self):
        tok_while = self.avanzar()  # while
        condicion = self.expresion()

        # Variante con llaves: while(cond){ ... };
        if self.coincide("SIMBOLO", "{"):
            self.avanzar()  # {
            cuerpo = self.lista_declaracion()
            if not self.coincide("SIMBOLO", "}"):
                self.registrar_error(
                    self.token_actual(),
                    "Se esperaba '}' para cerrar el while", "}")
            else:
                self.avanzar()
            # Consumir ';' opcional despues de '}'
            if self.coincide("SIMBOLO", ";"):
                self.avanzar()
            return {"type": "while", "test": condicion, "body": cuerpo, **self.pos(tok_while)}

        # Variante clásica: while expr sentencias end
        cuerpo = self.lista_sentencias()

        if not self.coincide("PALABRA_RESERVADA", "end"):
            self.registrar_error(
                self.token_actual(),
                "Se esperaba 'end' para cerrar el while", "end")
        else:
            self.avanzar()
            # Consumir ';' opcional despues de 'end'
            if self.coincide("SIMBOLO", ";"):
                self.avanzar()

        return {"type": "while", "test": condicion, "body": cuerpo, **self.pos(tok_while)}

    # ──── repeticion → do lista_sentencias (while | until) expresion ────

    def repeticion(self):
        tok_do = self.avanzar()  # do

        # Parsear el cuerpo del do.
        # stop_at_while_do=True evita que un 'while(cond){...}' interno sea
        # confundido con el 'while' que cierra el do.
        # stop_at_until=True detiene ante 'until' (también es cierre del do).
        cuerpo = self.lista_sentencias(stop_at_while_do=True, stop_at_until=True)

        # Descartar ';' residuales que hayan quedado tras el último bloque
        # interno (p.ej. el '}' + ';' del while-con-llaves interno).
        while self.coincide("SIMBOLO", ";"):
            self.avanzar()

        # Ahora el token actual DEBE ser 'while' o 'until' (terminador del do)
        if self.coincide("PALABRA_RESERVADA", "while") or self.coincide("PALABRA_RESERVADA", "until"):
            tok_term = self.avanzar()
            terminador = tok_term.lexeme  # while | until
        else:
            tok_term = self.token_actual()
            terminador = "while"
            self.registrar_error(
                self.token_actual(),
                "Se esperaba 'while' o 'until' despues del bloque do",
                "while | until")

        # La condición del do-while/do-until SIEMPRE va entre paréntesis.
        # Llamamos a expresion() directamente; los paréntesis son parte de
        # la expresión y componente() los maneja como subexpresión agrupada.
        condicion = self.expresion()

        # Consumir ';' al final de do-while/do-until
        if self.coincide("SIMBOLO", ";"):
            self.avanzar()

        tipo_nodo = "do-until" if terminador == "until" else "do-while"
        return {
            "type": tipo_nodo,
            "body": cuerpo,
            "Cond. de término": {
                "type": "Cond. de término",
                "expresion": condicion,
                **self.pos(tok_term),
            },
            **self.pos(tok_do),
        }

    # ──── sent_in → cin [>>] id ; ────

    def sent_in(self):
        tok_cin = self.avanzar()  # cin

        # >> (opcional — se acepta tanto 'cin >> x' como 'cin x')
        if self.coincide("ENTRADA"):
            self.avanzar()

        ident = self.consumir(
            "IDENTIFICADOR",
            mensaje="Se esperaba identificador despues de cin",
            esperado="IDENTIFICADOR")
        if ident is None:
            self.sincronizar()
            return {
                "type": "cin",
                # ── MODIFICACIÓN 1: nodo hoja simplificado en caso de error ──
                "identifier": {"type": "Error: Identificador faltante despues de cin"},
                **self.pos(tok_cin),
            }

        if not self.coincide("SIMBOLO", ";"):
            self.registrar_error(
                self.token_actual(), "Se esperaba ';' despues de cin", ";")
            self.sincronizar()
        else:
            self.avanzar()

        return {
            "type": "cin",
            # ── MODIFICACIÓN 1: nodo hoja simplificado ──
            "identifier": {"type": f"Identificador: {ident.lexeme}", **self.pos(ident)},
            **self.pos(tok_cin),
        }

    # ──── sent_out → cout [<<] expresion ; ────

    def sent_out(self):
        tok_cout = self.avanzar()  # cout

        # << (opcional — se acepta tanto 'cout << expr' como 'cout expr')
        if self.coincide("SALIDA"):
            self.avanzar()

        # Cadena de texto: sólo se permite como dato de salida
        if self.coincide("CADENA"):
            tok = self.avanzar()
            expr = {"type": f"Cadena: {tok.lexeme}", **self.pos(tok)}
        else:
            expr = self.expresion()

        if not self.coincide("SIMBOLO", ";"):
            self.registrar_error(
                self.token_actual(), "Se esperaba ';' despues de cout", ";")
            self.sincronizar()
        else:
            self.avanzar()

        return {"type": "cout", "expression": expr, **self.pos(tok_cout)}

    # ──── asignacion → id = sent_expresion | id ++ ; | id -- ; ────
    # sent_expresion → expresion ; | ;

    def asignacion(self):
        ident = self.avanzar()  # id

        # ── MODIFICACIÓN 2a: incremento — argument simplificado ──
        if self.coincide("INCREMENTO"):
            op = self.avanzar().lexeme
            if self.coincide("SIMBOLO", ";"):
                self.avanzar()
            else:
                self.registrar_error(self.token_actual(), "Se esperaba ';' despues de ++", ";")
                self.sincronizar()
            return {
                "type": op,
                "argument": {"type": f"Identificador: {ident.lexeme}", **self.pos(ident)},
                **self.pos(ident),
            }

        # ── MODIFICACIÓN 2b: decremento — argument simplificado ──
        if self.coincide("DECREMENTO"):
            op = self.avanzar().lexeme
            if self.coincide("SIMBOLO", ";"):
                self.avanzar()
            else:
                self.registrar_error(self.token_actual(), "Se esperaba ';' despues de --", ";")
                self.sincronizar()
            return {
                "type": op,
                "argument": {"type": f"Identificador: {ident.lexeme}", **self.pos(ident)},
                **self.pos(ident),
            }

        # Asignación id = ...
        if not self.coincide("ASIGNACION"):
            tok = self.token_actual()
            desc = f"Se esperaba '=', '++' o '--' despues de '{ident.lexeme}'"
            self.registrar_error(tok, desc, "=")
            self.sincronizar()
            return {"type": "Error", "description": desc, **self.pos(tok)}

        tok_asig = self.avanzar()  # =

        # sent_expresion → ;   (asignación vacía)
        if self.coincide("SIMBOLO", ";"):
            self.avanzar()
            return {
                "type": "=",
                # ── MODIFICACIÓN 2c: left simplificado ──
                "left": {"type": f"Identificador: {ident.lexeme}", **self.pos(ident)},
                "right": None,
                **self.pos(tok_asig),
            }

        # sent_expresion → expresion ;
        expr = self.expresion()

        if not self.coincide("SIMBOLO", ";"):
            self.registrar_error(
                self.token_actual(),
                "Se esperaba ';' despues de la expresion", ";")
            self.sincronizar()
        else:
            self.avanzar()

        return {
            "type": "=",
            # ── MODIFICACIÓN 2c: left simplificado ──
            "left": {"type": f"Identificador: {ident.lexeme}", **self.pos(ident)},
            "right": expr,
            **self.pos(tok_asig),
        }

    # ════════════════════════════════════════════
    # EXPRESIONES
    # ════════════════════════════════════════════

    # expresion → expresion_relacional (log_op expresion_relacional)*
    # log_op → && | ||
    def expresion(self):
        izq = self.expresion_relacional()
        while not self.es_fin() and self.coincide("LOGICO") and self.token_actual().lexeme in {"&&", "||"}:
            tok_op = self.avanzar()
            op = tok_op.lexeme
            der = self.expresion_relacional()
            izq = {
                "type": op,
                "left": izq,
                "right": der,
                **self.pos(tok_op),
            }
        return izq

    # expresion_relacional → expresion_simple [rel_op expresion_simple]
    # rel_op → < | <= | > | >= | == | !=
    def expresion_relacional(self):
        izq = self.expresion_simple()
        if self.coincide("RELACIONAL"):
            tok_op = self.avanzar()
            op = tok_op.lexeme
            der = self.expresion_simple()
            return {
                "type": op,
                "left": izq,
                "right": der,
                **self.pos(tok_op),
            }
        return izq

    # expresion_simple → termino (suma_op termino)*
    # suma_op → + | -
    def expresion_simple(self):
        izq = self.termino()
        while not self.es_fin():
            tok = self.token_actual()
            if tok.type == "ARITMETICO" and tok.lexeme in {"+", "-"}:
                tok_op = self.avanzar()
                op = tok_op.lexeme
                der = self.termino()
                izq = {
                    "type": op,
                    "left": izq,
                    "right": der,
                    **self.pos(tok_op),
                }
            else:
                break
        return izq

    # termino → factor (mult_op factor)*
    # mult_op → * | / | %
    def termino(self):
        izq = self.factor()
        while (self.coincide("ARITMETICO")
               and self.token_actual().lexeme in {"*", "/", "%"}):
            tok_op = self.avanzar()
            op = tok_op.lexeme
            der = self.factor()
            izq = {
                "type": op,
                "left": izq,
                "right": der,
                **self.pos(tok_op),
            }
        return izq

    # factor → componente (pot_op componente)*
    # pot_op → ^
    def factor(self):
        izq = self.componente()
        while (self.coincide("ARITMETICO")
               and self.token_actual().lexeme == "^"):
            tok_op = self.avanzar()
            op = tok_op.lexeme
            der = self.componente()
            izq = {
                "type": op,
                "left": izq,
                "right": der,
                **self.pos(tok_op),
            }
        return izq

    # componente → ( expresion ) | numero | true | false | id | '!' componente
    def componente(self):
        tok = self.token_actual()

        # Negación lógica como prefijo (solo '!')
        if self.coincide("LOGICO") and tok.lexeme == "!":
            tok_op = self.avanzar()
            arg = self.componente()
            return {
                "type": tok_op.lexeme,
                "argument": arg,
                **self.pos(tok_op),
            }

        # ( expresion )
        if self.coincide("SIMBOLO", "("):
            self.avanzar()
            expr = self.expresion()
            self.consumir(
                "SIMBOLO", ")",
                "Se esperaba ')' despues de la expresion", ")")
            return expr

        # ── MODIFICACIÓN 3a: número entero — nodo hoja simplificado ──
        if self.coincide("ENTERO"):
            lit = self.avanzar()
            return {"type": f"Literal: {lit.lexeme}", **self.pos(lit)}

        # ── MODIFICACIÓN 3b: número real — nodo hoja simplificado ──
        if self.coincide("REAL"):
            lit = self.avanzar()
            return {"type": f"Literal: {lit.lexeme}", **self.pos(lit)}

        # Literal booleano: true | false
        if self.coincide("PALABRA_RESERVADA", "true") or self.coincide("PALABRA_RESERVADA", "false"):
            lit = self.avanzar()
            return {"type": f"Literal: {lit.lexeme}", **self.pos(lit)}

        # ── MODIFICACIÓN 3c: identificador — nodo hoja simplificado ──
        if self.coincide("IDENTIFICADOR"):
            ident = self.avanzar()
            return {"type": f"Identificador: {ident.lexeme}", **self.pos(ident)}

        # Error: expresion no reconocida
        desc = f"Se esperaba expresion, se encontro '{tok.lexeme}'"
        self.registrar_error(
            tok, "Se esperaba una expresion",
            "IDENTIFICADOR | LITERAL | ( )")
        self.sincronizar()
        return {"type": "Error", "description": desc, **self.pos(tok)}

    # ════════════════════════════════════════════
    # EXTENSIONES (fuera de gramática base)
    # ════════════════════════════════════════════

    # bloque → { lista_declaracion }
    def bloque(self):
        tok_llave = self.avanzar()  # {
        declaraciones = self.lista_declaracion()
        if not self.coincide("SIMBOLO", "}"):
            self.registrar_error(
                self.token_actual(),
                "Se esperaba '}' para cerrar bloque", "}")
            self.sincronizar()
        else:
            self.avanzar()
        return {"type": "bloque", "body": declaraciones, **self.pos(tok_llave)}

    # switch → switch ( expresion ) { lista_casos }
    def sentencia_switch(self):
        tok_switch = self.avanzar()  # switch
        self.consumir("SIMBOLO", "(", "Se esperaba '(' despues de switch", "(")
        expresion_switch = self.expresion()
        self.consumir("SIMBOLO", ")", "Se esperaba ')' despues de la expresion", ")")
        self.consumir("SIMBOLO", "{", "Se esperaba '{' despues de switch", "{")
        casos = self.lista_casos()
        self.consumir("SIMBOLO", "}", "Se esperaba '}' al cerrar switch", "}")
        return {
            "type": "switch",
            "discriminant": expresion_switch,
            "cases": casos,
            **self.pos(tok_switch),
        }

    def lista_casos(self):
        casos = []
        while not self.es_fin() and not self.coincide("SIMBOLO", "}"):
            if self.coincide("PALABRA_RESERVADA", "case"):
                casos.append(self.caso_switch())
                continue
            if self.coincide("PALABRA_RESERVADA", "default"):
                casos.append(self.caso_default())
                continue
            self.registrar_error(
                self.token_actual(),
                "Se esperaba 'case' o 'default'", "case | default")
            self.sincronizar()
            if self.coincide("SIMBOLO", "}"):
                break
        return casos

    def caso_switch(self):
        tok_case = self.avanzar()  # case
        valor = self.componente()
        self.consumir("SIMBOLO", ":", "Se esperaba ':' despues del case", ":")
        cuerpo = self.sentencias_hasta({"case", "default", "}"})
        return {"type": "case", "test": valor, "consequent": cuerpo, **self.pos(tok_case)}

    def caso_default(self):
        tok_default = self.avanzar()  # default
        self.consumir("SIMBOLO", ":", "Se esperaba ':' despues de default", ":")
        cuerpo = self.sentencias_hasta({"case", "default", "}"})
        return {"type": "default", "test": None, "consequent": cuerpo, **self.pos(tok_default)}

    def sentencias_hasta(self, delimitadores):
        sentencias = []
        while not self.es_fin():
            tok = self.token_actual()
            if tok.lexeme in delimitadores:
                break
            pos_antes = self.actual
            stmt = self.sentencia()
            if stmt is not None:
                sentencias.append(stmt)
            else:
                self.sincronizar()
            if self.actual == pos_antes:
                self.avanzar()
        return sentencias


# ════════════════════════════════════════════
# ENTRADA / SALIDA
# ════════════════════════════════════════════

def leer_entrada():
    if len(sys.argv) > 1:
        ruta = Path(sys.argv[1])
        return ruta.read_text(encoding="utf-8")
    return sys.stdin.read()


def cargar_tokens(entrada):
    entrada = entrada.strip()
    if not entrada:
        return []

    if entrada.startswith("{") or entrada.startswith("["):
        try:
            data = json.loads(entrada)
            if isinstance(data, dict) and "tokens" in data:
                return data["tokens"]
            if isinstance(data, list):
                return data
        except json.JSONDecodeError:
            pass

    if lexer_module is None:
        raise RuntimeError("No se pudo cargar lexer.py para generar tokens")

    resultado = lexer_module.analizar(entrada)
    return resultado.get("tokens", [])


def main():
    try:
        entrada = leer_entrada()
        tokens_raw = cargar_tokens(entrada)
        tokens = [
            Token(t.get("type"), t.get("lexeme"), t.get("line"), t.get("column"))
            for t in tokens_raw
        ]
        tokens.append(Token(
            "EOF", "",
            tokens[-1].line if tokens else 1,
            tokens[-1].column if tokens else 1))

        parser = Parser(tokens)
        ast = parser.parse()

        salida = {
            "ast": ast,
            "errors": parser.errores,
        }

        print(json.dumps(salida, ensure_ascii=False, indent=2))
    except Exception as error:
        sys.stderr.write(f"[sintactico] {error}\n")
        sys.exit(1)


if __name__ == "__main__":
    main()
