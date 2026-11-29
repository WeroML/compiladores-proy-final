#!/usr/bin/env python3
# Simulador de la máquina TM (Tiny Machine) — equivalente a tm.c de Louden
#
# Carga un archivo .tm con el formato que escriben code.c / code_tm.py y
# ejecuta sus instrucciones. Conserva el conjunto de instrucciones, los
# registros, las memorias, los resultados de cada paso y los comandos de
# consola de tm.c (h, v, i, d, r, s, g, t, p, c, q).
#
# Extensión respecto de tm.c (necesaria para el tipo float del lenguaje):
#   - Registros y memoria de datos guardan enteros o reales.
#   - LDC acepta constantes reales (p. ej. "LDC 0,2.5(0)").
#   - DIV entre enteros trunca hacia cero, como en C; con reales divide.
#   - IN acepta un número entero o real.
#   - OUTC r escribe el carácter cuyo código es reg(r) (texto de cout). El
#     texto se acumula en la línea actual, como en C++: un OUT numérico lo
#     escribe junto con el número, "\n" termina la línea y, si un IN pide un
#     dato, el texto pendiente se muestra como mensaje de esa petición.
#
# Uso:
#   python3 tm.py programa.tm          consola interactiva, como tm.exe
#   python3 tm.py --ide programa.tm    ejecución para el IDE (eventos JSON por línea)

import json
import re
import sys
from pathlib import Path

# ──── const ────
IADDR_SIZE = 8192   # tm.c usa 1024 ("increase for large programs"); el texto de cout ocupa 2 instrucciones por carácter
DADDR_SIZE = 1024
NO_REGS = 8
PC_REG = 7
LIMITE_PASOS_IDE = 20_000_000

# ──── opcodes (mismo orden y clases que tm.c) ────
OP_RR = ["HALT", "IN", "OUT", "ADD", "SUB", "MUL", "DIV", "OUTC"]
OP_RM = ["LD", "ST"]
OP_RA = ["LDA", "LDC", "JLT", "JLE", "JGT", "JGE", "JEQ", "JNE"]
OPCLASS = {**{op: "RR" for op in OP_RR}, **{op: "RM" for op in OP_RM}, **{op: "RA" for op in OP_RA}}

srOKAY, srHALT, srIMEM_ERR, srDMEM_ERR, srZERODIVIDE = range(5)
STEP_RESULT_TAB = ["Correcto", "Ejecucion finalizada (HALT)", "Error: memoria de instrucciones",
                   "Error: memoria de datos", "Error: division entre cero"]

NUMERO = re.compile(r"[+-]?\d+(\.\d+)?$")


def formatear(valor):
    """Enteros como en tm.c (%d); reales siempre con parte decimal."""
    if isinstance(valor, float):
        texto = f"{valor:.6f}".rstrip("0")
        return texto + "0" if texto.endswith(".") else texto
    return str(valor)


class ErrorCarga(Exception):
    pass


class Instruccion:
    __slots__ = ("iop", "iarg1", "iarg2", "iarg3")

    def __init__(self, iop="HALT", a1=0, a2=0, a3=0):
        self.iop, self.iarg1, self.iarg2, self.iarg3 = iop, a1, a2, a3


class LectorLinea:
    """Reproduce getNum / getWord / skipCh / nonBlank de tm.c sobre una línea."""

    def __init__(self, linea):
        self.linea = linea
        self.col = 0

    def non_blank(self):
        while self.col < len(self.linea) and self.linea[self.col] in " \t":
            self.col += 1
        return self.col < len(self.linea)

    @property
    def ch(self):
        return self.linea[self.col] if self.col < len(self.linea) else " "

    def get_num(self):
        """Entero con signo como tm.c; admite además parte decimal (extensión)."""
        if not self.non_blank():
            return None
        m = re.match(r"[+-]*\s*\d+(\.\d+)?", self.linea[self.col:])
        if not m:
            return None
        texto = m.group(0).replace(" ", "")
        self.col += len(m.group(0))
        signo = -1 if texto.count("-") % 2 else 1
        cuerpo = texto.lstrip("+-")
        return signo * (float(cuerpo) if "." in cuerpo else int(cuerpo))

    def get_word(self):
        if not self.non_blank():
            return None
        inicio = self.col
        while self.col < len(self.linea) and self.linea[self.col].isalnum():
            self.col += 1
        return self.linea[inicio:self.col] or None

    def skip_ch(self, c):
        if self.non_blank() and self.ch == c:
            self.col += 1
            return True
        return False


class TM:
    def __init__(self, entrada=None, salida=None):
        self.iMem = [Instruccion() for _ in range(IADDR_SIZE)]
        self.dMem = [0] * DADDR_SIZE
        self.reg = [0] * NO_REGS
        self.entrada = entrada or self.entrada_consola     # función(mensaje) que devuelve un número
        self.salida = salida or (lambda texto: print(f"Resultado del programa (OUT): {texto}"))
        self.pendiente = ""                                 # texto de OUTC aún sin escribir
        self.pasos = 0
        self.reiniciar()

    def reiniciar(self):
        self.reg = [0] * NO_REGS
        self.dMem = [0] * DADDR_SIZE
        self.dMem[0] = DADDR_SIZE - 1
        self.pendiente = ""
        self.pasos = 0

    def vaciar_texto(self):
        if self.pendiente:
            self.salida(self.pendiente)
            self.pendiente = ""

    # ──── readInstructions ────
    def leer_instrucciones(self, texto):
        for loc in range(IADDR_SIZE):
            self.iMem[loc] = Instruccion()
        self.reiniciar()
        for line_no, linea in enumerate(texto.splitlines(), 1):
            lector = LectorLinea(linea.rstrip("\r\n"))
            if not lector.non_blank() or lector.ch == "*":
                continue
            loc = lector.get_num()
            if loc is None or isinstance(loc, float):
                raise ErrorCarga(f"Line {line_no}   Bad location")
            if loc < 0 or loc >= IADDR_SIZE:
                raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Location too large")
            if not lector.skip_ch(":"):
                raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Missing colon")
            palabra = lector.get_word()
            if palabra is None:
                raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Missing opcode")
            op = next((o for o in OPCLASS if o[:4] == palabra[:4]), None)
            if op is None:
                raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Illegal opcode")

            def registro(nombre):
                n = lector.get_num()
                if n is None or isinstance(n, float) or n < 0 or n >= NO_REGS:
                    raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Bad {nombre} register")
                return n

            def coma():
                if not lector.skip_ch(","):
                    raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Missing comma")

            if OPCLASS[op] == "RR":
                a1 = registro("first"); coma()
                a2 = registro("second"); coma()
                a3 = registro("third")
            else:
                a1 = registro("first"); coma()
                a2 = lector.get_num()
                if a2 is None:
                    raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Bad displacement")
                if not lector.skip_ch("(") and not lector.skip_ch(","):
                    raise ErrorCarga(f"Line {line_no} (Instruction {loc})   Missing LParen")
                a3 = registro("second")
            self.iMem[loc] = Instruccion(op, a1, a2, a3)

    # ──── stepTM ────
    def step(self):
        pc = self.reg[PC_REG]
        if pc < 0 or pc >= IADDR_SIZE:
            return srIMEM_ERR
        self.reg[PC_REG] = pc + 1
        ins = self.iMem[pc]
        clase = OPCLASS[ins.iop]
        r = ins.iarg1
        s = t = m = 0
        if clase == "RR":
            s, t = ins.iarg2, ins.iarg3
        else:
            s = ins.iarg3
            m = ins.iarg2 + self.reg[s]
            if clase == "RM":
                if isinstance(m, float) or m < 0 or m >= DADDR_SIZE:
                    return srDMEM_ERR

        op = ins.iop
        reg = self.reg
        if op == "HALT":
            self.vaciar_texto()
            return srHALT
        if op == "IN":
            mensaje, self.pendiente = self.pendiente, ""
            valor = self.entrada(mensaje)
            if valor is None:
                return srHALT
            reg[r] = valor
        elif op == "OUT":
            texto, self.pendiente = self.pendiente + formatear(reg[r]), ""
            self.salida(texto)
        elif op == "OUTC":
            caracter = chr(int(reg[r]))
            if caracter == "\n":
                texto, self.pendiente = self.pendiente, ""
                self.salida(texto)
            else:
                self.pendiente += caracter
        elif op == "ADD":
            reg[r] = reg[s] + reg[t]
        elif op == "SUB":
            reg[r] = reg[s] - reg[t]
        elif op == "MUL":
            reg[r] = reg[s] * reg[t]
        elif op == "DIV":
            if reg[t] == 0:
                return srZERODIVIDE
            if isinstance(reg[s], int) and isinstance(reg[t], int):
                cociente = abs(reg[s]) // abs(reg[t])        # truncamiento hacia cero (C)
                reg[r] = cociente if (reg[s] >= 0) == (reg[t] >= 0) else -cociente
            else:
                reg[r] = reg[s] / reg[t]
        elif op == "LD":
            reg[r] = self.dMem[m]
        elif op == "ST":
            self.dMem[m] = reg[r]
        elif op == "LDA":
            reg[r] = m
        elif op == "LDC":
            reg[r] = ins.iarg2
        elif op == "JLT":
            if reg[r] < 0: reg[PC_REG] = m
        elif op == "JLE":
            if reg[r] <= 0: reg[PC_REG] = m
        elif op == "JGT":
            if reg[r] > 0: reg[PC_REG] = m
        elif op == "JGE":
            if reg[r] >= 0: reg[PC_REG] = m
        elif op == "JEQ":
            if reg[r] == 0: reg[PC_REG] = m
        elif op == "JNE":
            if reg[r] != 0: reg[PC_REG] = m
        for i, v in enumerate(reg):                         # evita ruido de punto flotante
            if isinstance(v, float):
                reg[i] = round(v, 10)
        return srOKAY

    def write_instruction(self, loc):
        if 0 <= loc < IADDR_SIZE:
            ins = self.iMem[loc]
            texto = f"{loc:5d}: {ins.iop:>6s}{ins.iarg1:3d},"
            if OPCLASS[ins.iop] == "RR":
                texto += f"{ins.iarg2:1d},{ins.iarg3:1d}"
            else:
                texto += f"{formatear(ins.iarg2):>3s}({ins.iarg3:1d})"
            return texto
        return ""

    @staticmethod
    def entrada_consola(mensaje=""):
        while True:
            print(f"{mensaje}(IN) " if mensaje else "Ingrese un numero (IN): ", end="", flush=True)
            linea = sys.stdin.readline()
            if not linea:
                return None
            texto = linea.strip()
            if NUMERO.match(texto):
                return float(texto) if "." in texto else int(texto)
            print("Illegal value")


# ════════════════════════════════════════════
# Consola interactiva (doCommand de tm.c)
# ════════════════════════════════════════════

def consola(ruta):
    tm = TM()
    try:
        tm.leer_instrucciones(Path(ruta).read_text(encoding="utf-8"))
    except (OSError, ErrorCarga) as error:
        print(error)
        return 1
    print("Simulador TM listo. Escriba h para ver la ayuda.")
    traceflag = icountflag = False
    iloc = dloc = 0
    while True:
        print("Comando TM (h=ayuda): ", end="", flush=True)
        linea = sys.stdin.readline()
        if not linea:
            break
        lector = LectorLinea(linea.strip())
        palabra = lector.get_word()
        if not palabra:
            continue
        cmd = palabra[0]
        stepcnt = 0
        if cmd == "t":
            traceflag = not traceflag
            print("Tracing now " + ("on." if traceflag else "off."))
        elif cmd == "h":
            print("\nCOMANDOS DE LA MAQUINA TM:")
            print(" h        Mostrar esta ayuda")
            print(" v        Ver codigo intermedio (.ci) generado por el compilador")
            print(" i b n    Ver n instrucciones TM desde la direccion b")
            print(" d b n    Ver n posiciones de memoria de datos desde b")
            print(" r        Ver el contenido de los registros")
            print(" s [n]    Ejecutar n instrucciones (por defecto 1)")
            print(" g        Ejecutar el programa hasta HALT")
            print(" t        Activar/desactivar rastreo de instrucciones")
            print(" p        Activar/desactivar contador de instrucciones")
            print(" c        Reiniciar registros y memoria de datos")
            print(" q        Salir del simulador\n")
        elif cmd == "v":
            ci = Path(ruta).with_suffix(".ci")
            if ci.exists():
                print(f"\n======= CODIGO INTERMEDIO: {ci} =======")
                print(ci.read_text(encoding="utf-8"), end="")
                print("======= FIN DEL CODIGO INTERMEDIO =======\n")
            else:
                print(f"\nNo se encontro el codigo intermedio: {ci}\n")
        elif cmd == "p":
            icountflag = not icountflag
            print("Printing instruction count now " + ("on." if icountflag else "off."))
        elif cmd == "s":
            n = lector.get_num()
            stepcnt = abs(int(n)) if n is not None else 1
        elif cmd == "g":
            stepcnt = 1
        elif cmd == "r":
            for i in range(NO_REGS):
                print(f"{i:1d}: {formatear(tm.reg[i]):>4s}    ", end="")
                if i % 4 == 3:
                    print()
        elif cmd == "i":
            printcnt = 1
            n = lector.get_num()
            if n is not None:
                iloc = int(n)
                n = lector.get_num()
                if n is not None:
                    printcnt = int(n)
            while 0 <= iloc < IADDR_SIZE and printcnt > 0:
                print(tm.write_instruction(iloc))
                iloc += 1
                printcnt -= 1
        elif cmd == "d":
            printcnt = 1
            n = lector.get_num()
            if n is not None:
                dloc = int(n)
                n = lector.get_num()
                if n is not None:
                    printcnt = int(n)
            while 0 <= dloc < DADDR_SIZE and printcnt > 0:
                print(f"{dloc:5d}: {formatear(tm.dMem[dloc]):>5s}")
                dloc += 1
                printcnt -= 1
        elif cmd == "c":
            iloc = dloc = 0
            tm.reiniciar()
        elif cmd == "q":
            break
        else:
            print(f"Command {cmd} unknown.")

        resultado = srOKAY
        if stepcnt > 0:
            if cmd == "g":
                stepcnt = 0
                while resultado == srOKAY:
                    if traceflag:
                        print(tm.write_instruction(tm.reg[PC_REG]))
                    resultado = tm.step()
                    stepcnt += 1
                if icountflag:
                    print(f"Number of instructions executed = {stepcnt}")
            else:
                while stepcnt > 0 and resultado == srOKAY:
                    if traceflag:
                        print(tm.write_instruction(tm.reg[PC_REG]))
                    resultado = tm.step()
                    stepcnt -= 1
            print(STEP_RESULT_TAB[resultado])
    print("Fin de la simulacion TM.")
    return 0


# ════════════════════════════════════════════
# Ejecución para el IDE (eventos JSON, uno por línea)
# ════════════════════════════════════════════

def emitir(evento):
    print(json.dumps(evento, ensure_ascii=False), flush=True)


def ejecutar_ide(ruta, max_datos=32):
    def entrada(mensaje=""):
        while True:
            emitir({"type": "input", "pc": tm.reg[PC_REG] - 1, "prompt": mensaje})
            linea = sys.stdin.readline()
            if not linea:
                return None
            texto = linea.strip()
            if NUMERO.match(texto):
                valor = float(texto) if "." in texto else int(texto)
                emitir({"type": "echo", "value": formatear(valor)})
                return valor
            emitir({"type": "invalid", "text": texto, "message": "Illegal value"})

    def salida(texto):
        emitir({"type": "output", "value": texto, "pc": tm.reg[PC_REG] - 1})

    tm = TM(entrada, salida)
    try:
        texto = Path(ruta).read_text(encoding="utf-8")
        tm.leer_instrucciones(texto)
    except (OSError, ErrorCarga) as error:
        emitir({"type": "error", "message": f"No se pudo cargar el programa TM: {error}"})
        return 1
    instrucciones = sum(1 for l in texto.splitlines() if l.strip() and not l.lstrip().startswith("*"))
    emitir({"type": "start", "file": str(ruta), "instructions": instrucciones})

    resultado = srOKAY
    pasos = 0
    while resultado == srOKAY and pasos < LIMITE_PASOS_IDE:
        resultado = tm.step()
        pasos += 1
    mensaje = STEP_RESULT_TAB[resultado] if resultado != srOKAY else \
        f"Ejecucion detenida: se alcanzo el limite de {LIMITE_PASOS_IDE} instrucciones"
    emitir({
        "type": "end",
        "ok": resultado == srHALT,
        "result": mensaje,
        "steps": pasos,
        "registers": [formatear(v) for v in tm.reg],
        "memory": [formatear(v) for v in tm.dMem[:max_datos]],
    })
    return 0


def main():
    argumentos = sys.argv[1:]
    if argumentos and argumentos[0] == "--ide":
        max_datos = 32
        if "--datos" in argumentos:
            i = argumentos.index("--datos")
            max_datos = int(argumentos[i + 1])
            del argumentos[i:i + 2]
        if len(argumentos) != 2:
            emitir({"type": "error", "message": "uso: tm.py --ide <archivo.tm>"})
            return 1
        return ejecutar_ide(argumentos[1], max_datos)
    if len(argumentos) != 1:
        print(f"usage: {sys.argv[0]} <filename>")
        return 1
    ruta = argumentos[0]
    if Path(ruta).suffix == "":
        ruta += ".tm"
    return consola(ruta)


if __name__ == "__main__":
    sys.exit(main())
