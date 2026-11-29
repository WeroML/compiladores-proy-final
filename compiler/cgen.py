# Generador de código TM — equivalente a cgen.h + cgen.c de Louden
#
# codeGen recorre el AST ya validado por el análisis semántico (el árbol
# anotado) y elige las instrucciones TM de cada nodo; las funciones de
# emisión de code_tm.py se encargan de escribirlas.
#
# Correspondencia entre el árbol de TINY (TreeNode) y nuestro AST:
#
#   TINY (cgen.c)              Nuestro AST                       Rutina
#   ─────────────────────────  ────────────────────────────────  ─────────
#   StmtK / AssignK            "="                               genStmt
#   StmtK / ReadK              "cin"                             genStmt
#   StmtK / WriteK             "cout"                            genStmt
#   StmtK / IfK                "if" (test, consequent, alternate) genStmt
#   StmtK / RepeatK            "do-until"                        genStmt
#   (no existe en TINY)        "while", "do-while", "++", "--",  genStmt
#                              "switch", "bloque", "declaracion"
#   ExpK / ConstK              "Literal: n"                      genExp
#   ExpK / IdK                 "Identificador: x"                genExp
#   ExpK / OpK (+ - * / < =)   nodos con left/right              genExp
#   (no existe en TINY)        % ^ <= > >= != && || !            genExp
#   tree->sibling              listas (body, consequent, ...)    cGen
#   st_lookup(attr.name)       st_lookup(nodo): dirección (loc)  genStmt/genExp
#                              asignada por el análisis semántico
#
# Representación de los tipos en la TM:
#   int   → número entero.
#   float → número real. LDC acepta constantes reales y la promoción
#           int → float se genera como "ac = ac + 0.0".
#   bool  → 1 (true) / 0 (false), igual que el resultado de las
#           comparaciones en cgen.c.
#   cadena (sólo en cout) → cada carácter se carga con LDC (código ASCII) y se
#           escribe con OUTC, instrucción agregada a la TM para el texto.

from code_tm import EmisorTM, pc, mp, gp, ac, ac1, formatear_numero
import json

from semantico import nombre_identificador, lexema_literal, texto_cadena
from tm import IADDR_SIZE


class ErrorGeneracion(Exception):
    """Construcción que la TM no puede representar correctamente."""

    def __init__(self, mensaje, nodo=None):
        super().__init__(mensaje)
        self.linea = nodo.get("line") if isinstance(nodo, dict) else None
        self.columna = nodo.get("column") if isinstance(nodo, dict) else None


OPERACIONES_RO = {"+": "ADD", "-": "SUB", "*": "MUL", "/": "DIV"}
SALTOS_RELACIONALES = {"<": "JLT", "<=": "JLE", ">": "JGT", ">=": "JGE", "==": "JEQ", "!=": "JNE"}


def sem(nodo):
    return nodo.get("sem", {}) if isinstance(nodo, dict) else {}


class GeneradorTM:
    def __init__(self, tabla, trace_code=True):
        self.tabla = tabla
        self.code = EmisorTM(trace_code)
        # tmpOffset: desplazamiento de los temporales respecto de mp. Se
        # decrementa al guardar un temporal y se incrementa al recuperarlo.
        self.tmpOffset = 0

    # ──── Tabla de símbolos ────

    def st_lookup(self, nodo):
        """Equivalente a st_lookup(tree->attr.name): devuelve la dirección de
        la variable. El análisis semántico ya resolvió el ámbito y anotó la
        dirección (loc) en el nodo; aquí se confirma contra la tabla."""
        nombre = nombre_identificador(nodo)
        loc = sem(nodo).get("loc")
        if loc is None or loc >= len(self.tabla.orden) or self.tabla.orden[loc].nombre != nombre:
            raise ErrorGeneracion(f"'{nombre}' no tiene una dirección asignada en la tabla de símbolos", nodo)
        return loc

    def tipo_variable(self, nodo):
        return self.tabla.orden[self.st_lookup(nodo)].tipo

    # ──── Temporales (relativos a mp) ────

    def push(self, reg, comentario):
        offset = self.tmpOffset
        self.code.emitRM("ST", reg, offset, mp, comentario)
        self.tmpOffset -= 1
        return offset

    def pop(self, cuantos=1):
        self.tmpOffset += cuantos

    # ──── Conversión int → float ────

    def promover(self, comentario="int -> float"):
        self.code.emitRM("LDC", ac1, 0.0, 0, f"{comentario}: load 0.0")
        self.code.emitRO("ADD", ac, ac, ac1, f"{comentario}: ac = ac + 0.0")

    # ════════════════════════════════════════════
    # cGen: recorre el nodo y sus "hermanos"
    # ════════════════════════════════════════════

    def cGen(self, arbol):
        if arbol is None:
            return
        if isinstance(arbol, list):          # sentencias hermanas (sibling)
            for nodo in arbol:
                self.cGen(nodo)
            return
        if self.es_expresion(arbol):
            self.genExp(arbol)
        else:
            self.genStmt(arbol)

    @staticmethod
    def es_expresion(nodo):
        tipo = nodo.get("type", "")
        return (tipo.startswith("Literal: ") or tipo.startswith("Identificador: ")
                or tipo == "!" or ("left" in nodo and "right" in nodo and tipo != "="))

    # ════════════════════════════════════════════
    # genStmt
    # ════════════════════════════════════════════

    def genStmt(self, tree):
        e = self.code
        tipo = tree.get("type", "")

        if tipo.startswith("Error"):
            raise ErrorGeneracion("El árbol contiene un nodo de error sintáctico", tree)

        if tipo == "declaracion":
            for hijo in tree.get("children", []):
                e.emitComment(f"declaracion {tree.get('varType')}: {nombre_identificador(hijo)} "
                              f"-> {self.st_lookup(hijo)}({gp})")

        elif tipo == "=":                                   # AssignK
            if tree.get("right") is None:
                e.emitComment("assign sin expresion: no genera instrucciones")
                return
            e.emitComment("-> assign")
            self.cGen(tree["right"])
            loc = self.st_lookup(tree["left"])
            e.emitRM("ST", ac, loc, gp, "assign: store value")
            e.emitComment("<- assign")

        elif tipo in ("++", "--"):
            e.emitComment(f"-> {tipo}")
            loc = self.st_lookup(tree["argument"])
            e.emitRM("LD", ac, loc, gp, "load id value")
            e.emitRM("LDC", ac1, 1, 0, "load const 1")
            e.emitRO("ADD" if tipo == "++" else "SUB", ac, ac, ac1, f"op {tipo}")
            e.emitRM("ST", ac, loc, gp, f"{tipo}: store value")
            e.emitComment(f"<- {tipo}")

        elif tipo == "cin":                                 # ReadK
            ident = tree["identifier"]
            loc = self.st_lookup(ident)
            real = self.tipo_variable(ident) == "float"
            e.emitRO("IN", ac, 0, 0, "read real value" if real else "read integer value")
            if real:
                self.promover("read")
            e.emitRM("ST", ac, loc, gp, "read: store value")

        elif tipo == "cout":                                # WriteK
            texto = texto_cadena(tree["expression"])
            if texto is not None:
                e.emitComment(f"-> write string {json.dumps(texto, ensure_ascii=False)}")
                for caracter in texto:
                    e.emitRM("LDC", ac, ord(caracter), 0, f"load char {json.dumps(caracter, ensure_ascii=False)}")
                    e.emitRO("OUTC", ac, 0, 0, "write char")
                e.emitComment("<- write string")
            else:
                self.cGen(tree["expression"])
                e.emitRO("OUT", ac, 0, 0, "write ac")

        elif tipo == "if":                                  # IfK
            e.emitComment("-> if")
            self.cGen(tree.get("test"))
            savedLoc1 = e.emitSkip(1)
            e.emitComment("if: jump to else belongs here")
            self.cGen(tree.get("consequent"))
            savedLoc2 = e.emitSkip(1)
            e.emitComment("if: jump to end belongs here")
            currentLoc = e.emitSkip(0)
            e.emitBackup(savedLoc1)
            e.emitRM_Abs("JEQ", ac, currentLoc, "if: jmp to else")
            e.emitRestore()
            self.cGen(tree.get("alternate"))
            currentLoc = e.emitSkip(0)
            e.emitBackup(savedLoc2)
            e.emitRM_Abs("LDA", pc, currentLoc, "jmp to end")
            e.emitRestore()
            e.emitComment("<- if")

        elif tipo == "while":
            e.emitComment("-> while")
            savedLoc1 = e.emitSkip(0)
            e.emitComment("while: jump after body comes back here")
            self.cGen(tree.get("test"))
            savedLoc2 = e.emitSkip(1)
            e.emitComment("while: jump to end belongs here")
            self.cGen(tree.get("body"))
            e.emitRM_Abs("LDA", pc, savedLoc1, "while: jmp back to test")
            currentLoc = e.emitSkip(0)
            e.emitBackup(savedLoc2)
            e.emitRM_Abs("JEQ", ac, currentLoc, "while: jmp to end")
            e.emitRestore()
            e.emitComment("<- while")

        elif tipo in ("do-until", "do-while"):              # RepeatK
            e.emitComment(f"-> {tipo}")
            savedLoc1 = e.emitSkip(0)
            e.emitComment(f"{tipo}: jump after body comes back here")
            self.cGen(tree.get("body"))
            self.cGen((tree.get("Cond. de término") or {}).get("expresion"))
            if tipo == "do-until":   # repite mientras la condición sea falsa
                e.emitRM_Abs("JEQ", ac, savedLoc1, "do-until: jmp back to body")
            else:                    # repite mientras la condición sea verdadera
                e.emitRM_Abs("JNE", ac, savedLoc1, "do-while: jmp back to body")
            e.emitComment(f"<- {tipo}")

        elif tipo == "bloque":
            self.cGen(tree.get("body"))

        elif tipo == "switch":
            e.emitComment("-> switch")
            self.cGen(tree.get("discriminant"))
            valor = self.push(ac, "switch: save value")
            saltos_al_final = []
            casos = tree.get("cases", [])
            for caso in (c for c in casos if c.get("type") == "case"):
                e.emitComment("switch: case")
                self.cGen(caso.get("test"))
                e.emitRM("LD", ac1, valor, mp, "switch: load value")
                e.emitRO("SUB", ac, ac1, ac, "switch: compare")
                savedNext = e.emitSkip(1)
                self.cGen(caso.get("consequent"))
                saltos_al_final.append(e.emitSkip(1))
                currentLoc = e.emitSkip(0)
                e.emitBackup(savedNext)
                e.emitRM_Abs("JNE", ac, currentLoc, "switch: jmp to next case")
                e.emitRestore()
            for caso in (c for c in casos if c.get("type") == "default"):
                e.emitComment("switch: default")
                self.cGen(caso.get("consequent"))
            currentLoc = e.emitSkip(0)
            for loc in saltos_al_final:
                e.emitBackup(loc)
                e.emitRM_Abs("LDA", pc, currentLoc, "switch: jmp to end")
            e.emitRestore()
            self.pop()
            e.emitComment("<- switch")

        else:
            raise ErrorGeneracion(f"La sentencia '{tipo}' no está soportada por el generador TM", tree)

    # ════════════════════════════════════════════
    # genExp
    # ════════════════════════════════════════════

    def genExp(self, tree):
        e = self.code
        tipo = tree.get("type", "")
        atributos = sem(tree)

        literal = lexema_literal(tree)
        if literal is not None:                             # ConstK
            e.emitComment("-> Const")
            if literal in ("true", "false"):
                e.emitRM("LDC", ac, 1 if literal == "true" else 0, 0, f"load const ({literal})")
            elif "." in literal or atributos.get("conversion"):
                # La constante entera promovida ya se carga como real
                e.emitRM("LDC", ac, float(literal), 0,
                         "load const (int -> float)" if "." not in literal else "load const")
            else:
                e.emitRM("LDC", ac, int(literal), 0, "load const")
            e.emitComment("<- Const")
            return

        if nombre_identificador(tree) is not None:          # IdK
            e.emitComment("-> Id")
            e.emitRM("LD", ac, self.st_lookup(tree), gp, "load id value")
            if atributos.get("conversion"):
                self.promover()
            e.emitComment("<- Id")
            return

        if tipo == "!":
            e.emitComment("-> Op")
            self.cGen(tree.get("argument"))
            e.emitRM("JEQ", ac, 2, pc, "op !: br if false")
            e.emitRM("LDC", ac, 0, ac, "true case -> 0")
            e.emitRM("LDA", pc, 1, pc, "unconditional jmp")
            e.emitRM("LDC", ac, 1, ac, "false case -> 1")
            e.emitComment("<- Op")
            return

        if "left" in tree and "right" in tree:              # OpK
            e.emitComment("-> Op")
            p1, p2 = tree["left"], tree["right"]
            if tipo == "^":
                self.genPotencia(tree)
            else:
                self.cGen(p1)
                e.emitRM("ST", ac, self.tmpOffset, mp, "op: push left")
                self.tmpOffset -= 1
                self.cGen(p2)
                self.tmpOffset += 1
                e.emitRM("LD", ac1, self.tmpOffset, mp, "op: load left")
                self.genOperacion(tipo, tree)
            if atributos.get("conversion"):
                self.promover()
            e.emitComment("<- Op")
            return

        raise ErrorGeneracion(f"La expresión '{tipo}' no está soportada por el generador TM", tree)

    def genOperacion(self, op, tree):
        """ac1 = operando izquierdo, ac = operando derecho → resultado en ac."""
        e = self.code
        if op in OPERACIONES_RO:
            e.emitRO(OPERACIONES_RO[op], ac, ac1, ac, f"op {op}")
        elif op in SALTOS_RELACIONALES:
            e.emitRO("SUB", ac, ac1, ac, f"op {op}")
            e.emitRM(SALTOS_RELACIONALES[op], ac, 2, pc, "br if true")
            e.emitRM("LDC", ac, 0, ac, "false case")
            e.emitRM("LDA", pc, 1, pc, "unconditional jmp")
            e.emitRM("LDC", ac, 1, ac, "true case")
        elif op == "&&":
            # true = 1 y false = 0, por lo que el producto es el AND lógico
            e.emitRO("MUL", ac, ac1, ac, "op &&")
        elif op == "||":
            e.emitRO("ADD", ac, ac1, ac, "op ||")
            e.emitRM("JGT", ac, 2, pc, "br if true")
            e.emitRM("LDC", ac, 0, ac, "false case")
            e.emitRM("LDA", pc, 1, pc, "unconditional jmp")
            e.emitRM("LDC", ac, 1, ac, "true case")
        elif op == "%":
            # La TM no tiene MOD: a % b = a - (a / b) * b, con DIV truncado
            izq = self.push(ac1, "op %: save left")
            der = self.push(ac, "op %: save right")
            e.emitRO("DIV", ac, ac1, ac, "op %: ac = left / right")
            e.emitRM("LD", ac1, der, mp, "op %: load right")
            e.emitRO("MUL", ac, ac, ac1, "op %: ac = (left / right) * right")
            e.emitRM("LD", ac1, izq, mp, "op %: load left")
            e.emitRO("SUB", ac, ac1, ac, "op %: ac = left - ac")
            self.pop(2)
        else:
            raise ErrorGeneracion(f"El operador '{op}' no está soportado por el generador TM", tree)

    def genPotencia(self, tree):
        """La TM no tiene potencia: se genera un ciclo de multiplicaciones.
        El exponente debe ser entero (en el lenguaje fuente); si es negativo
        se calcula 1 / base^|exp|."""
        e = self.code
        p1, p2 = tree["left"], tree["right"]
        exp_tipo = "int" if sem(p2).get("conversion") else sem(p2).get("tipo")
        if exp_tipo != "int":
            raise ErrorGeneracion("La TM sólo admite '^' con exponente entero; "
                                  "el exponente de esta expresión es real", tree)
        uno = 1.0 if sem(tree).get("tipo") == "float" else 1

        self.cGen(p1)
        base = self.push(ac, "op ^: save base")
        self.cGen(p2)
        exponente = self.push(ac, "op ^: save exponent")
        e.emitRM("LDC", ac, uno, 0, "op ^: result = 1")
        resultado = self.push(ac, "op ^: save result")
        e.emitRM("LDC", ac, 0, 0, "op ^: negative = 0")
        negativo = self.push(ac, "op ^: save negative flag")
        # Exponente negativo: exp = -exp y negative = 1
        e.emitRM("LD", ac, exponente, mp, "op ^: load exponent")
        savedLoc = e.emitSkip(1)
        e.emitRM("LDC", ac1, 0, 0, "op ^: load 0")
        e.emitRO("SUB", ac, ac1, ac, "op ^: exponent = -exponent")
        e.emitRM("ST", ac, exponente, mp, "op ^: store exponent")
        e.emitRM("LDC", ac, 1, 0, "op ^: negative = 1")
        e.emitRM("ST", ac, negativo, mp, "op ^: store negative flag")
        currentLoc = e.emitSkip(0)
        e.emitBackup(savedLoc)
        e.emitRM_Abs("JGE", ac, currentLoc, "op ^: skip if exponent >= 0")
        e.emitRestore()
        # Ciclo: while (exp > 0) { result = result * base; exp = exp - 1; }
        inicio = e.emitSkip(0)
        e.emitComment("op ^: loop comes back here")
        e.emitRM("LD", ac, exponente, mp, "op ^: load exponent")
        savedSalida = e.emitSkip(1)
        e.emitRM("LD", ac, resultado, mp, "op ^: load result")
        e.emitRM("LD", ac1, base, mp, "op ^: load base")
        e.emitRO("MUL", ac, ac, ac1, "op ^: result = result * base")
        e.emitRM("ST", ac, resultado, mp, "op ^: store result")
        e.emitRM("LD", ac, exponente, mp, "op ^: load exponent")
        e.emitRM("LDC", ac1, 1, 0, "op ^: load const 1")
        e.emitRO("SUB", ac, ac, ac1, "op ^: exponent = exponent - 1")
        e.emitRM("ST", ac, exponente, mp, "op ^: store exponent")
        e.emitRM_Abs("LDA", pc, inicio, "op ^: jmp back to loop")
        currentLoc = e.emitSkip(0)
        e.emitBackup(savedSalida)
        e.emitRM_Abs("JLE", ac, currentLoc, "op ^: exit loop if exponent <= 0")
        e.emitRestore()
        # Si el exponente era negativo: result = 1 / result
        e.emitRM("LD", ac, negativo, mp, "op ^: load negative flag")
        savedLoc = e.emitSkip(1)
        e.emitRM("LDC", ac1, uno, 0, "op ^: load 1")
        e.emitRM("LD", ac, resultado, mp, "op ^: load result")
        e.emitRO("DIV", ac, ac1, ac, "op ^: result = 1 / result")
        e.emitRM("ST", ac, resultado, mp, "op ^: store result")
        currentLoc = e.emitSkip(0)
        e.emitBackup(savedLoc)
        e.emitRM_Abs("JEQ", ac, currentLoc, "op ^: skip if exponent was >= 0")
        e.emitRestore()
        e.emitRM("LD", ac, resultado, mp, "op ^: load result")
        self.pop(4)


# ════════════════════════════════════════════
# codeGen: función principal del generador
# ════════════════════════════════════════════

def codeGen(arbol, codefile, tabla, trace_code=True):
    """Genera el código TM del árbol validado. Devuelve el EmisorTM con el
    texto del archivo .tm y la lista de instrucciones."""
    g = GeneradorTM(tabla, trace_code)
    e = g.code
    e.emitComment("Compilacion a codigo TM")
    e.emitComment(f"File: {codefile}")
    # Preludio estándar
    e.emitComment("Standard prelude:")
    e.emitRM("LD", mp, 0, ac, "load maxaddress from location 0")
    e.emitRM("ST", ac, 0, ac, "clear location 0")
    e.emitComment("End of standard prelude.")
    g.cGen(arbol.get("body") if isinstance(arbol, dict) else arbol)
    e.emitComment("End of execution.")
    e.emitRO("HALT", 0, 0, 0, "")
    if e.highEmitLoc > IADDR_SIZE:
        raise ErrorGeneracion(f"El programa genera {e.highEmitLoc} instrucciones y la memoria de "
                              f"instrucciones de la TM sólo tiene {IADDR_SIZE}")
    return e
