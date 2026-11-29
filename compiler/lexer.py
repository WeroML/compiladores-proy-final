#!/usr/bin/env python3
# Analizador léxico — Fase 1 del compilador
# Recibe código fuente por stdin o como argumento y devuelve JSON con tokens y errores.

import json
import re
import sys
from pathlib import Path


# Conjunto de palabras reservadas del lenguaje
PALABRAS_RESERVADAS = {
    "if",
    "then",
    "else",
    "end",
    "do",
    "while",
    "switch",
    "case",
    "default",
    "int",
    "float",
    "bool",
    "main",
    "cin",
    "cout",
    "until",
    "true",
    "false",
}

# Lista ordenada de expresiones regulares: (nombre_del_tipo, expresión_regular)
# Las reglas más específicas van primero para evitar coincidencias incorrectas.
REGLAS_TOKENS = [
    ("COMENTARIO_LINEA",       re.compile(r"//[^\n]*")),
    ("COMENTARIO_BLOQUE",      re.compile(r"/\*.*?\*/", re.DOTALL)),
    ("ESPACIO_EN_BLANCO",      re.compile(r"[ \t\r\u00a0]+")),  # incluye espacio no separable
    ("NUEVA_LINEA",            re.compile(r"\n")),
    ("IDENTIFICADOR_INVALIDO", re.compile(r"\d+[A-Za-z][A-Za-z0-9]*")),  # Ej: 9abc
    ("REAL_INCOMPLETO",        re.compile(r"\d+\.(?!\d)")),  # Ej: 32.
    ("REAL",                   re.compile(r"\d+\.\d+")),
    ("ENTERO",                 re.compile(r"\d+")),
    ("INCREMENTO",             re.compile(r"\+\+")),
    ("DECREMENTO",             re.compile(r"--")),
    ("LOGICO",                 re.compile(r"&&|\|\||!")),
    ("RELACIONAL",             re.compile(r"<=|>=|!=|==|<|>")),
    ("ARITMETICO",             re.compile(r"\+|-|\*|/|%|\^")),
    ("ASIGNACION",             re.compile(r"=")),
    ("CADENA",                 re.compile(r'"(?:[^"\\\n]|\\.)*"')),  # Ej: "Ingrese A: "
    ("SIMBOLO",                re.compile(r"[(){};,:']")),
    ("IDENTIFICADOR",          re.compile(r"[A-Za-z][A-Za-z0-9]*")),
]

REGLAS_TOKENS_CADENA = dict(REGLAS_TOKENS)["CADENA"]

# Crea un diccionario que representa un token reconocido
def construir_token(tipo, lexema, linea, columna):
    return {
        "type": tipo,
        "lexeme": lexema,
        "line": linea,
        "column": columna,
    }

# Crea un diccionario que representa un error léxico con su ubicación
def construir_error(lexema, linea, columna, mensaje):
    return {
        "lexeme": lexema,
        "line": linea,
        "column": columna,
        "message": mensaje,
    }

# Formatea el lexema para mostrarlo de forma segura entre comillas simples.
def formatear_lexema(lexema):
    return lexema.replace("\\", "\\\\").replace("'", "\\'")

# Actualiza la línea y columna actuales después de consumir un lexema.
# Si el lexema contiene saltos de línea, reinicia la columna
def avanzar_posicion(lexema, linea, columna):
    nuevas_lineas = lexema.count("\n")
    if nuevas_lineas == 0:
        return linea, columna + len(lexema)

    # La nueva columna es la longitud de lo que quedó después del último salto
    longitud_ultima_linea = len(lexema.rsplit("\n", 1)[-1])
    return linea + nuevas_lineas, longitud_ultima_linea + 1

# Intenta reconocer operadores de dos caracteres permitiendo espacios y saltos de línea entre ellos.
def reconocer_operador_compuesto(codigo_fuente, indice, linea, columna):
    if indice >= len(codigo_fuente):
        return None

    caracter_inicial = codigo_fuente[indice]
    operadores = {
        "+": {"+": "INCREMENTO"},
        "-": {"-": "DECREMENTO"},
        "=": {"=": "RELACIONAL"},
        "!": {"=": "RELACIONAL"},
        "<": {"=": "RELACIONAL", "<": "SALIDA"},
        ">": {"=": "RELACIONAL", ">": "ENTRADA"},
        "&": {"&": "LOGICO"},
        "|": {"|": "LOGICO"},
    }

    if caracter_inicial not in operadores:
        return None

    linea_actual = linea
    columna_actual = columna

    # Consumir el primer carácter del operador.
    linea_actual, columna_actual = avanzar_posicion(caracter_inicial, linea_actual, columna_actual)
    indice_actual = indice + 1

    # Saltar espacios y saltos de línea de forma lógica, como en la máquina de estados.
    while indice_actual < len(codigo_fuente) and codigo_fuente[indice_actual] in " \t\r\n\u00a0":
        caracter_espacio = codigo_fuente[indice_actual]
        linea_actual, columna_actual = avanzar_posicion(caracter_espacio, linea_actual, columna_actual)
        indice_actual += 1

    if indice_actual >= len(codigo_fuente):
        return None

    caracter_final = codigo_fuente[indice_actual]
    tipo_token = operadores.get(caracter_inicial, {}).get(caracter_final)
    if tipo_token is None:
        return None

    # Consumir el segundo carácter y devolver el operador completo.
    linea_actual, columna_actual = avanzar_posicion(caracter_final, linea_actual, columna_actual)
    return {
        "tipo": tipo_token,
        "lexema": caracter_inicial + caracter_final,
        "linea_fin": linea_actual,
        "columna_fin": columna_actual,
        "indice_fin": indice_actual + 1,
    }

# Recorre el código fuente carácter a carácter aplicando las reglas léxicas
# Devuelve un diccionario con dos listas: 'tokens' y 'errors'
def analizar(codigo_fuente):

    tokens = []
    errores = []
    indice = 0
    linea = 1
    columna = 1
    longitud = len(codigo_fuente)

    while indice < longitud:
        restante = codigo_fuente[indice:]

        # Primero intentar operadores compuestos con separación lógica de espacios/saltos de línea.
        operador_compuesto = reconocer_operador_compuesto(codigo_fuente, indice, linea, columna)
        if operador_compuesto is not None:
            tokens.append(
                construir_token(
                    operador_compuesto["tipo"],
                    operador_compuesto["lexema"],
                    linea,
                    columna,
                )
            )
            linea = operador_compuesto["linea_fin"]
            columna = operador_compuesto["columna_fin"]
            indice = operador_compuesto["indice_fin"]
            continue

        # Detección temprana de comentario de bloque sin cerrar
        if restante.startswith("/*"):
            coincidencia_bloque = REGLAS_TOKENS[1][1].match(restante)
            if coincidencia_bloque is None:
                errores.append(
                    construir_error(
                        "/*",
                        linea,
                        columna,
                        f"Comentario multilínea no cerrado: '{formatear_lexema('/*')}'",
                    )
                )
                break

        # Cadena sin comilla de cierre en la misma línea
        if restante.startswith('"') and REGLAS_TOKENS_CADENA.match(restante) is None:
            fin = restante.find("\n")
            lexema = restante if fin < 0 else restante[:fin]
            errores.append(construir_error(lexema, linea, columna,
                                           f"Cadena no cerrada: '{formatear_lexema(lexema)}'"))
            linea, columna = avanzar_posicion(lexema, linea, columna)
            indice += len(lexema)
            continue

        encontrado = False

        # Intentar cada regla en orden hasta encontrar una coincidencia al inicio
        for tipo_token, patron in REGLAS_TOKENS:

            coincidencia = patron.match(restante)
            if coincidencia is None:
                continue

            # Si hay coincidencia, extraer el lexema y su posición
            lexema = coincidencia.group(0)
            linea_inicio = linea
            columna_inicio = columna

            # Avanzar el cursor de posición y de índice
            linea, columna = avanzar_posicion(lexema, linea, columna)
            indice += len(lexema)
            encontrado = True

            # Ignorar espacios, saltos de línea y comentarios (no generan token)
            if tipo_token in {"ESPACIO_EN_BLANCO", "NUEVA_LINEA", "COMENTARIO_LINEA", "COMENTARIO_BLOQUE"}:
                break

            # Identificador que empieza con dígito → error léxico
            if tipo_token == "IDENTIFICADOR_INVALIDO":
                errores.append(
                    construir_error(
                        lexema,
                        linea_inicio,
                        columna_inicio,
                        (
                            f"Identificador inválido: '{formatear_lexema(lexema)}' "
                            "(no puede comenzar con un dígito)"
                        ),
                    )
                )
                break

            # Número real con punto final sin parte decimal → error léxico
            if tipo_token == "REAL_INCOMPLETO":
                errores.append(
                    construir_error(
                        lexema,
                        linea_inicio,
                        columna_inicio,
                        f"Número real incompleto: '{formatear_lexema(lexema)}'",
                    )
                )
                break

            # Si el identificador coincide con una palabra reservada, reclasificarlo
            if tipo_token == "IDENTIFICADOR" and lexema in PALABRAS_RESERVADAS:
                tokens.append(construir_token("PALABRA_RESERVADA", lexema, linea_inicio, columna_inicio))
                break

            # Token válido reconocido
            tokens.append(construir_token(tipo_token, lexema, linea_inicio, columna_inicio))
            break

        if encontrado:
            continue

        # Ninguna regla coincidió, se detecta carácter inválido
        caracter_invalido = codigo_fuente[indice]
        errores.append(
            construir_error(
                caracter_invalido,
                linea,
                columna,
                f"Carácter no reconocido: '{formatear_lexema(caracter_invalido)}'",
            )
        )
        indice += 1
        columna += 1

    return {"tokens": tokens, "errors": errores}

# Lee el código fuente desde un archivo (argumento) o desde la entrada estándar
def leer_fuente():
    if len(sys.argv) > 1:
        ruta_entrada = Path(sys.argv[1])
        return ruta_entrada.read_text(encoding="utf-8")
    return sys.stdin.read()


def main():
    try:
        codigo_fuente = leer_fuente()
        resultado = analizar(codigo_fuente)
        # Imprimir el resultado como JSON para que el IDE lo consuma
        print(json.dumps(resultado, ensure_ascii=False, indent=2))
    except Exception as error:
        sys.stderr.write(f"[lexer] {error}\n")
        sys.exit(1)


if __name__ == "__main__":
    main()