# Utilidades de emisión de código TM — equivalente a code.h + code.c de Louden
#
# Define las convenciones de registros del generador y las siete funciones de
# emisión (emitComment, emitRO, emitRM, emitSkip, emitBackup, emitRestore y
# emitRM_Abs). Escribe las instrucciones con el mismo formato textual que
# code.c, por lo que el archivo .tm resultante lo puede cargar tm.c.
#
# Diferencia con code.c: en lugar de escribir directamente en FILE *code, las
# líneas se guardan en memoria (la posición de una instrucción "reservada" con
# emitSkip se escribe después, como en el original) y al final se vuelcan al
# archivo .tm en el mismo orden en que se emitieron.

# ──── Convenciones de registros (code.h) ────
pc = 7      # contador del programa
mp = 6      # "memory pointer": apunta al tope de la memoria (temporales)
gp = 5      # "global pointer": apunta al inicio de la memoria (variables)
ac = 0      # acumulador
ac1 = 1     # segundo acumulador


def formatear_numero(valor):
    """Las constantes enteras se escriben como en code.c (%d). Las reales
    (extensión para el tipo float) siempre llevan punto decimal."""
    if isinstance(valor, bool):
        return "1" if valor else "0"
    if isinstance(valor, float):
        texto = repr(valor)
        return texto if "." in texto or "e" in texto else texto + ".0"
    return str(valor)


class EmisorTM:
    """Estado de code.c: emitLoc, highEmitLoc y el flujo de salida."""

    def __init__(self, trace_code=True):
        self.trace_code = trace_code   # TraceCode de globals.h
        self.emitLoc = 0               # posición de la instrucción actual
        self.highEmitLoc = 0           # posición más alta emitida
        self.lineas = []               # texto del archivo .tm, en orden de emisión
        self.instrucciones = {}        # loc → instrucción (para la vista del IDE)

    # void emitComment(char *c)
    def emitComment(self, c):
        if self.trace_code:
            self.lineas.append(f"* {c}")

    def _registrar(self, loc, op, operandos, c, tipo):
        texto = f"{loc:3d}:  {op:>5s}  {operandos} "
        if self.trace_code:
            texto += f"\t{c}"
        self.lineas.append(texto)
        self.instrucciones[loc] = {
            "loc": loc, "op": op, "operands": operandos.strip(),
            "comment": c, "kind": tipo,
        }

    # void emitRO(char *op, int r, int s, int t, char *c)
    def emitRO(self, op, r, s, t, c):
        self._registrar(self.emitLoc, op, f"{r},{s},{t}", c, "RO")
        self.emitLoc += 1
        if self.highEmitLoc < self.emitLoc:
            self.highEmitLoc = self.emitLoc

    # void emitRM(char *op, int r, int d, int s, char *c)
    def emitRM(self, op, r, d, s, c):
        self._registrar(self.emitLoc, op, f"{r},{formatear_numero(d)}({s})", c, "RM")
        self.emitLoc += 1
        if self.highEmitLoc < self.emitLoc:
            self.highEmitLoc = self.emitLoc

    # int emitSkip(int howMany)
    def emitSkip(self, howMany):
        i = self.emitLoc
        self.emitLoc += howMany
        if self.highEmitLoc < self.emitLoc:
            self.highEmitLoc = self.emitLoc
        return i

    # void emitBackup(int loc)
    def emitBackup(self, loc):
        if loc > self.highEmitLoc:
            self.emitComment("BUG in emitBackup")
        self.emitLoc = loc

    # void emitRestore(void)
    def emitRestore(self):
        self.emitLoc = self.highEmitLoc

    # void emitRM_Abs(char *op, int r, int a, char *c)
    #   convierte una dirección absoluta en un desplazamiento relativo a pc:
    #   d = a - (emitLoc + 1)
    def emitRM_Abs(self, op, r, a, c):
        self._registrar(self.emitLoc, op, f"{r},{a - (self.emitLoc + 1)}({pc})", c, "RM")
        self.emitLoc += 1
        if self.highEmitLoc < self.emitLoc:
            self.highEmitLoc = self.emitLoc

    def texto(self):
        return "\n".join(self.lineas) + "\n"
