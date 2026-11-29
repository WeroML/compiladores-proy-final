# Código intermedio de tres direcciones — equivalente a intermedio.h + intermedio.c
#
# Extensión didáctica: recorre el mismo árbol validado que usa cgen.py y
# escribe operaciones de tres direcciones con temporales (t1, t2, ...) y
# etiquetas (L1, L2, ...) en un archivo .ci. Es una salida paralela para su
# estudio: NO es la entrada de la TM ni se transforma en el archivo .tm.

import json

from semantico import nombre_identificador, lexema_literal, texto_cadena


class ErrorIntermedio(Exception):
    pass


class ContextoIR:
    """Estado de una compilación (temporal, etiqueta y líneas de salida)."""

    def __init__(self):
        self.temporal = 0
        self.etiqueta = 0
        self.lineas = []

    def nuevo_temporal(self):
        self.temporal += 1
        return f"t{self.temporal}"

    def nueva_etiqueta(self):
        self.etiqueta += 1
        return f"L{self.etiqueta}"

    def emitir(self, texto):
        self.lineas.append(texto)

    # ──── Expresiones (postorden) ────

    def expresion(self, nodo):
        if not isinstance(nodo, dict):
            raise ErrorIntermedio("expresión vacía")
        sem = nodo.get("sem", {})
        tipo = nodo.get("type", "")

        literal = lexema_literal(nodo)
        if literal is not None:
            resultado = literal
        elif nombre_identificador(nodo) is not None:
            resultado = nombre_identificador(nodo)
        elif tipo == "!":
            argumento = self.expresion(nodo.get("argument"))
            resultado = self.nuevo_temporal()
            self.emitir(f"{resultado} = ! {argumento}")
        elif "left" in nodo and "right" in nodo:
            izq = self.expresion(nodo["left"])
            der = self.expresion(nodo["right"])
            resultado = self.nuevo_temporal()
            self.emitir(f"{resultado} = {izq} {tipo} {der}")
        else:
            raise ErrorIntermedio(f"expresión no reconocida: {tipo}")

        if sem.get("conversion"):
            convertido = self.nuevo_temporal()
            self.emitir(f"{convertido} = (float) {resultado}")
            resultado = convertido
        return resultado

    # ──── Sentencias ────

    def sentencias(self, nodos):
        for nodo in nodos or []:
            self.sentencia(nodo)

    def sentencia(self, nodo):
        tipo = nodo.get("type", "")

        if tipo == "declaracion":
            return
        if tipo == "=":
            if nodo.get("right") is not None:
                resultado = self.expresion(nodo["right"])
                self.emitir(f"{nombre_identificador(nodo['left'])} = {resultado}")
        elif tipo in ("++", "--"):
            nombre = nombre_identificador(nodo["argument"])
            t = self.nuevo_temporal()
            self.emitir(f"{t} = {nombre} {'+' if tipo == '++' else '-'} 1")
            self.emitir(f"{nombre} = {t}")
        elif tipo == "cin":
            self.emitir(f"read {nombre_identificador(nodo['identifier'])}")
        elif tipo == "cout":
            texto = texto_cadena(nodo["expression"])
            if texto is not None:
                self.emitir(f"write {json.dumps(texto, ensure_ascii=False)}")
            else:
                self.emitir(f"write {self.expresion(nodo['expression'])}")
        elif tipo == "if":
            resultado = self.expresion(nodo.get("test"))
            et1 = self.nueva_etiqueta()
            self.emitir(f"if_false {resultado} goto {et1}")
            self.sentencias(nodo.get("consequent"))
            et2 = None
            if nodo.get("alternate"):
                # Si existe else, se necesita saltar el brazo else
                et2 = self.nueva_etiqueta()
                self.emitir(f"goto {et2}")
            self.emitir(f"label {et1}")
            if et2:
                self.sentencias(nodo.get("alternate"))
                self.emitir(f"label {et2}")
        elif tipo == "while":
            inicio = self.nueva_etiqueta()
            fin = self.nueva_etiqueta()
            self.emitir(f"label {inicio}")
            resultado = self.expresion(nodo.get("test"))
            self.emitir(f"if_false {resultado} goto {fin}")
            self.sentencias(nodo.get("body"))
            self.emitir(f"goto {inicio}")
            self.emitir(f"label {fin}")
        elif tipo in ("do-until", "do-while"):
            inicio = self.nueva_etiqueta()
            self.emitir(f"label {inicio}")
            self.sentencias(nodo.get("body"))
            resultado = self.expresion((nodo.get("Cond. de término") or {}).get("expresion"))
            if tipo == "do-until":
                self.emitir(f"if_false {resultado} goto {inicio}")
            else:
                self.emitir(f"if {resultado} goto {inicio}")
        elif tipo == "bloque":
            self.sentencias(nodo.get("body"))
        elif tipo == "switch":
            valor = self.expresion(nodo.get("discriminant"))
            fin = self.nueva_etiqueta()
            casos = nodo.get("cases", [])
            for caso in (c for c in casos if c.get("type") == "case"):
                prueba = self.expresion(caso.get("test"))
                t = self.nuevo_temporal()
                siguiente = self.nueva_etiqueta()
                self.emitir(f"{t} = {valor} == {prueba}")
                self.emitir(f"if_false {t} goto {siguiente}")
                self.sentencias(caso.get("consequent"))
                self.emitir(f"goto {fin}")
                self.emitir(f"label {siguiente}")
            for caso in (c for c in casos if c.get("type") == "default"):
                self.sentencias(caso.get("consequent"))
            self.emitir(f"label {fin}")
        else:
            raise ErrorIntermedio(f"sentencia no reconocida: {tipo}")


def generarCodigoIntermedio(raiz):
    """Devuelve el texto del archivo .ci generado desde el árbol validado."""
    ctx = ContextoIR()
    ctx.emitir("# CODIGO INTERMEDIO DE TRES DIRECCIONES")
    ctx.emitir("# Extension didactica: salida paralela al codigo TM, no es la entrada de la TM.")
    ctx.emitir("# Los temporales t1, t2... y etiquetas L1, L2... son simbolicos.")
    ctx.emitir("")
    ctx.sentencias(raiz.get("body") if isinstance(raiz, dict) else raiz)
    ctx.emitir("halt")
    return "\n".join(ctx.lineas) + "\n"
