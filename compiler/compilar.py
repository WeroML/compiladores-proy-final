#!/usr/bin/env python3
# Coordinador de fases del compilador — equivalente a main.c de Louden
#
# 1. Análisis léxico, sintáctico y semántico (árbol validado + tabla de símbolos).
# 2. Sólo si no hubo errores (bandera Error = FALSE en main.c):
#    - genera el código intermedio de tres direcciones  → archivo .ci
#    - genera el código para la máquina TM              → archivo .tm
#    Ambas salidas se producen por caminos paralelos desde el mismo árbol.
# 3. Antes de compilar se eliminan los .ci/.tm anteriores, para que nunca se
#    muestre ni se ejecute una salida previa como si fuera la del fuente actual.
#
# Uso:
#   python3 compilar.py programa.txt                  genera programa.ci y programa.tm
#   python3 compilar.py --salida ruta/base < fuente   genera ruta/base.ci y ruta/base.tm
# Salida (stdout): JSON con el código generado, las rutas y los errores.

import json
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPT_DIR))

from semantico import ejecutar_fases
from cgen import codeGen, ErrorGeneracion
from intermedio import generarCodigoIntermedio, ErrorIntermedio


def compilar(codigo, base_salida):
    base = Path(base_salida)
    ruta_tm = base.with_suffix(".tm")
    ruta_ci = base.with_suffix(".ci")
    for ruta in (ruta_tm, ruta_ci):
        ruta.unlink(missing_ok=True)

    fases = ejecutar_fases(codigo)
    analizador = fases["analizador"]
    tabla = analizador.tabla
    errores = {
        "lexErrors": fases["lexErrors"],
        "syntaxErrors": fases["syntaxErrors"],
        "semanticErrors": analizador.errores,
        "generationErrors": [],
    }
    simbolos = [{"name": s.nombre, "type": s.tipo, "loc": s.loc, "scope": s.ambito}
                for s in tabla.orden]
    resultado = {"ok": False, "tmPath": None, "ciPath": None, "tm": "", "ci": "",
                 "instructions": [], "symbols": simbolos, **errores}

    if fases["lexErrors"] or fases["syntaxErrors"] or analizador.errores:
        resultado["stage"] = ("lexico" if fases["lexErrors"] else
                              "sintactico" if fases["syntaxErrors"] else "semantico")
        return resultado

    arbol = fases["annotatedAst"]
    try:
        ci = generarCodigoIntermedio(arbol)
        emisor = codeGen(arbol, ruta_tm.name, tabla)
    except (ErrorGeneracion, ErrorIntermedio) as error:
        resultado["stage"] = "generacion"
        resultado["generationErrors"] = [{
            "type": "GENERACION",
            "message": f"Generación de código: {error}",
            "line": getattr(error, "linea", None),
            "column": getattr(error, "columna", None),
        }]
        return resultado

    tm = emisor.texto()
    ruta_ci.parent.mkdir(parents=True, exist_ok=True)
    ruta_ci.write_text(ci, encoding="utf-8")
    ruta_tm.write_text(tm, encoding="utf-8")
    resultado.update({
        "ok": True,
        "stage": "generacion",
        "tmPath": str(ruta_tm),
        "ciPath": str(ruta_ci),
        "tm": tm,
        "ci": ci,
        "instructions": [emisor.instrucciones[loc] for loc in sorted(emisor.instrucciones)],
    })
    return resultado


def main():
    try:
        argumentos = sys.argv[1:]
        base = None
        if "--salida" in argumentos:
            i = argumentos.index("--salida")
            base = argumentos[i + 1]
            del argumentos[i:i + 2]
        if argumentos:
            fuente = Path(argumentos[0])
            codigo = fuente.read_text(encoding="utf-8")
            base = base or str(fuente.with_suffix(""))
        else:
            codigo = sys.stdin.read()
        if base is None:
            raise ValueError("indique el archivo fuente o --salida <ruta/base>")
        print(json.dumps(compilar(codigo, base), ensure_ascii=False, indent=2))
    except Exception as error:
        sys.stderr.write(f"[compilar] {error}\n")
        sys.exit(1)


if __name__ == "__main__":
    main()
