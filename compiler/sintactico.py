#!/usr/bin/env python3
# Analizador sintactico — Fase de Analisis Sintactico
# Lee el JSON del analizador lexico o el codigo fuente, construye un AST y reporta errores.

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
        self.tokens = tokens
        self.actual = 0
        self.errores = []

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
        self.errores.append(
            {
                "message": mensaje,
                "line": tok.line,
                "column": tok.column,
                "expected": esperado,
                "found": tok.lexeme,
                "type": "SINTACTICO",
            }
        )

    def sincronizar(self):
        while not self.es_fin():
            tok = self.token_actual()
            if tok.type == "SIMBOLO" and tok.lexeme in {";", "}"}:
                if tok.lexeme == ";":
                    self.avanzar()
                return
            if tok.type == "PALABRA_RESERVADA" and tok.lexeme in {"case", "default"}:
                return
            self.avanzar()

    def parse(self):
        return self.programa()

    # programa -> main { lista_declaracion }
    def programa(self):
        if not self.coincide("PALABRA_RESERVADA", "main"):
            self.registrar_error(self.token_actual(), "Se esperaba 'main' al inicio", "main")
        else:
            self.avanzar()

        if not self.coincide("SIMBOLO", "{"):
            self.registrar_error(self.token_actual(), "Se esperaba '{' despues de main", "{")
        else:
            self.avanzar()

        declaraciones = self.lista_declaracion()

        if not self.coincide("SIMBOLO", "}"):
            self.registrar_error(self.token_actual(), "Se esperaba '}' al final del programa", "}")
        else:
            self.avanzar()

        return {"type": "Program", "declarations": declaraciones}

    # lista_declaracion -> declaracion*
    def lista_declaracion(self):
        declaraciones = []
        while not self.es_fin() and not self.coincide("SIMBOLO", "}"):
            declaracion = self.declaracion()
            if declaracion is not None:
                declaraciones.append(declaracion)
            else:
                self.sincronizar()
        return declaraciones

    # declaracion -> declaracion_variable | sentencia
    def declaracion(self):
        if self.es_tipo_actual():
            return self.declaracion_variable()
        return self.sentencia()

    # declaracion_variable -> tipo identificador ;
    def declaracion_variable(self):
        tipo = self.tipo()
        if tipo is None:
            return None

        ident = self.consumir("IDENTIFICADOR", mensaje="Se esperaba identificador", esperado="IDENTIFICADOR")
        if ident is None:
            self.sincronizar()
            return None

        if not self.coincide("SIMBOLO", ";"):
            self.registrar_error(self.token_actual(), "Se esperaba ';' al final de la declaracion", ";")
            self.sincronizar()
        else:
            self.avanzar()

        return {"type": "VarDeclaration", "varType": tipo, "name": ident.lexeme}

    # tipo -> int | float | bool
    def tipo(self):
        if self.es_tipo_actual():
            return self.avanzar().lexeme
        self.registrar_error(self.token_actual(), "Se esperaba un tipo", "int | float | bool")
        return None

    def es_tipo_actual(self):
        if self.es_fin():
            return False
        tok = self.token_actual()
        return tok.lexeme in PALABRAS_TIPO

    # sentencia -> bloque | if | while | do-while | switch | expresion ;
    def sentencia(self):
        if self.coincide("SIMBOLO", "{"):
            return self.bloque()
        if self.coincide("PALABRA_RESERVADA", "if"):
            return self.sentencia_if()
        if self.coincide("PALABRA_RESERVADA", "while"):
            return self.sentencia_while()
        if self.coincide("PALABRA_RESERVADA", "do"):
            return self.sentencia_do_while()
        if self.coincide("PALABRA_RESERVADA", "switch"):
            return self.sentencia_switch()
        return self.sentencia_expresion()

    # expresion ;
    def sentencia_expresion(self):
        expr = self.expresion()
        if not self.coincide("SIMBOLO", ";"):
            self.registrar_error(self.token_actual(), "Se esperaba ';' despues de la expresion", ";")
            self.sincronizar()
        else:
            self.avanzar()
        return expr

    # bloque -> { lista_declaracion }
    def bloque(self):
        self.avanzar()  # '{'
        declaraciones = self.lista_declaracion()
        if not self.coincide("SIMBOLO", "}"):
            self.registrar_error(self.token_actual(), "Se esperaba '}' para cerrar bloque", "}")
            self.sincronizar()
        else:
            self.avanzar()
        return {"type": "BlockStatement", "body": declaraciones}

    # if -> if ( expresion ) sentencia ( else sentencia )?
    def sentencia_if(self):
        self.avanzar()  # if
        self.consumir("SIMBOLO", "(", "Se esperaba '(' despues de if", "(")
        condicion = self.expresion()
        self.consumir("SIMBOLO", ")", "Se esperaba ')' despues de la condicion", ")")
        consecuencia = self.sentencia()
        alternativa = None
        if self.coincide("PALABRA_RESERVADA", "else"):
            self.avanzar()
            alternativa = self.sentencia()
        return {"type": "IfStatement", "test": condicion, "consequent": consecuencia, "alternate": alternativa}

    # while -> while ( expresion ) sentencia
    def sentencia_while(self):
        self.avanzar()  # while
        self.consumir("SIMBOLO", "(", "Se esperaba '(' despues de while", "(")
        condicion = self.expresion()
        self.consumir("SIMBOLO", ")", "Se esperaba ')' despues de la condicion", ")")
        cuerpo = self.sentencia()
        return {"type": "WhileStatement", "test": condicion, "body": cuerpo}

    # do-while -> do sentencia while ( expresion ) ;
    def sentencia_do_while(self):
        self.avanzar()  # do
        cuerpo = self.sentencia()
        self.consumir("PALABRA_RESERVADA", "while", "Se esperaba 'while' despues de do", "while")
        self.consumir("SIMBOLO", "(", "Se esperaba '(' despues de while", "(")
        condicion = self.expresion()
        self.consumir("SIMBOLO", ")", "Se esperaba ')' despues de la condicion", ")")
        if not self.coincide("SIMBOLO", ";"):
            self.registrar_error(self.token_actual(), "Se esperaba ';' despues de do-while", ";")
            self.sincronizar()
        else:
            self.avanzar()
        return {"type": "DoWhileStatement", "test": condicion, "body": cuerpo}

    # switch -> switch ( expresion ) { lista_casos }
    def sentencia_switch(self):
        self.avanzar()  # switch
        self.consumir("SIMBOLO", "(", "Se esperaba '(' despues de switch", "(")
        expresion_switch = self.expresion()
        self.consumir("SIMBOLO", ")", "Se esperaba ')' despues de la expresion", ")")
        self.consumir("SIMBOLO", "{", "Se esperaba '{' despues de switch", "{")
        casos = self.lista_casos()
        self.consumir("SIMBOLO", "}", "Se esperaba '}' al cerrar switch", "}")
        return {"type": "SwitchStatement", "discriminant": expresion_switch, "cases": casos}

    # lista_casos -> ( case literal : lista_sentencias )*
    def lista_casos(self):
        casos = []
        while not self.es_fin() and not self.coincide("SIMBOLO", "}"):
            if self.coincide("PALABRA_RESERVADA", "case"):
                casos.append(self.caso_switch())
                continue
            if self.coincide("PALABRA_RESERVADA", "default"):
                casos.append(self.caso_default())
                continue
            self.registrar_error(self.token_actual(), "Se esperaba 'case' o 'default'", "case | default")
            self.sincronizar()
            if self.coincide("SIMBOLO", "}"):
                break
        return casos

    def caso_switch(self):
        self.avanzar()  # case
        valor = self.literal()
        self.consumir("SIMBOLO", ":", "Se esperaba ':' despues del case", ":")
        cuerpo = self.sentencias_hasta({"case", "default", "}"})
        return {"type": "SwitchCase", "test": valor, "consequent": cuerpo}

    def caso_default(self):
        self.avanzar()  # default
        self.consumir("SIMBOLO", ":", "Se esperaba ':' despues de default", ":")
        cuerpo = self.sentencias_hasta({"case", "default", "}"})
        return {"type": "SwitchCase", "test": None, "consequent": cuerpo}

    def sentencias_hasta(self, delimitadores):
        sentencias = []
        while not self.es_fin():
            tok = self.token_actual()
            if tok.lexeme in delimitadores:
                break
            stmt = self.sentencia()
            if stmt is not None:
                sentencias.append(stmt)
            else:
                self.sincronizar()
        return sentencias

    # expresion -> asignacion
    def expresion(self):
        return self.asignacion()

    # asignacion -> logico_or ( = asignacion )?
    def asignacion(self):
        expr = self.logico_or()
        if self.coincide("ASIGNACION"):
            operador = self.avanzar().lexeme
            derecho = self.asignacion()
            return {"type": operador, "left": expr, "right": derecho}
        return expr

    # logico_or -> logico_and ( || logico_and )*
    def logico_or(self):
        expr = self.logico_and()
        while self.coincide("LOGICO") and self.token_actual().lexeme == "||":
            operador = self.avanzar().lexeme
            derecho = self.logico_and()
            expr = {"type": operador, "left": expr, "right": derecho}
        return expr

    # logico_and -> igualdad ( && igualdad )*
    def logico_and(self):
        expr = self.igualdad()
        while self.coincide("LOGICO") and self.token_actual().lexeme == "&&":
            operador = self.avanzar().lexeme
            derecho = self.igualdad()
            expr = {"type": operador, "left": expr, "right": derecho}
        return expr

    # igualdad -> relacional ( (==|!=) relacional )*
    def igualdad(self):
        expr = self.relacional()
        while self.coincide("RELACIONAL") and self.token_actual().lexeme in {"==", "!="}:
            operador = self.avanzar().lexeme
            derecho = self.relacional()
            expr = {"type": operador, "left": expr, "right": derecho}
        return expr

    # relacional -> aditiva ( (<|>|<=|>=) aditiva )*
    def relacional(self):
        expr = self.aditiva()
        while self.coincide("RELACIONAL") and self.token_actual().lexeme in {"<", ">", "<=", ">="}:
            operador = self.avanzar().lexeme
            derecho = self.aditiva()
            expr = {"type": operador, "left": expr, "right": derecho}
        return expr

    # aditiva -> multiplicativa ( (+|-) multiplicativa )*
    def aditiva(self):
        expr = self.multiplicativa()
        while self.coincide("ARITMETICO") and self.token_actual().lexeme in {"+", "-"}:
            operador = self.avanzar().lexeme
            derecho = self.multiplicativa()
            expr = {"type": operador, "left": expr, "right": derecho}
        return expr

    # multiplicativa -> unaria ( (*|/|%|^) unaria )*
    def multiplicativa(self):
        expr = self.unaria()
        while self.coincide("ARITMETICO") and self.token_actual().lexeme in {"*", "/", "%", "^"}:
            operador = self.avanzar().lexeme
            derecho = self.unaria()
            expr = {"type": operador, "left": expr, "right": derecho}
        return expr

    # unaria -> (!|+|-|++|--) unaria | postfijo
    def unaria(self):
        if self.coincide("LOGICO") and self.token_actual().lexeme == "!":
            operador = self.avanzar().lexeme
            argumento = self.unaria()
            return {"type": "UnaryExpression", "operator": operador, "argument": argumento, "prefix": True}
        if self.coincide("ARITMETICO") and self.token_actual().lexeme in {"+", "-"}:
            operador = self.avanzar().lexeme
            argumento = self.unaria()
            return {"type": "UnaryExpression", "operator": operador, "argument": argumento, "prefix": True}
        if self.coincide("INCREMENTO") or self.coincide("DECREMENTO"):
            operador = self.avanzar().lexeme
            argumento = self.unaria()
            return {"type": "UpdateExpression", "operator": operador, "argument": argumento, "prefix": True}
        return self.postfijo()

    # postfijo -> primario ( ++ | -- )*
    def postfijo(self):
        expr = self.primario()
        while self.coincide("INCREMENTO") or self.coincide("DECREMENTO"):
            operador = self.avanzar().lexeme
            expr = {"type": "UpdateExpression", "operator": operador, "argument": expr, "prefix": False}
        return expr

    # primario -> IDENTIFICADOR | literal | ( expresion )
    def primario(self):
        if self.coincide("IDENTIFICADOR"):
            tok = self.avanzar()
            return {"type": "Identifier", "name": tok.lexeme}
        if self.coincide("ENTERO") or self.coincide("REAL"):
            tok = self.avanzar()
            return {"type": "Literal", "value": tok.lexeme, "valueType": tok.type}
        if self.coincide("SIMBOLO", "("):
            self.avanzar()
            expr = self.expresion()
            self.consumir("SIMBOLO", ")", "Se esperaba ')' despues de la expresion", ")")
            return expr
        self.registrar_error(self.token_actual(), "Se esperaba una expresion", "IDENTIFICADOR | LITERAL | ( )")
        self.sincronizar()
        return {"type": "Error"}

    def literal(self):
        if self.coincide("ENTERO") or self.coincide("REAL"):
            tok = self.avanzar()
            return {"type": "Literal", "value": tok.lexeme, "valueType": tok.type}
        if self.coincide("IDENTIFICADOR"):
            tok = self.avanzar()
            return {"type": "Identifier", "name": tok.lexeme}
        self.registrar_error(self.token_actual(), "Se esperaba literal despues de case", "ENTERO | REAL | IDENTIFICADOR")
        return {"type": "Error"}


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
        tokens = [Token(t.get("type"), t.get("lexeme"), t.get("line"), t.get("column")) for t in tokens_raw]
        tokens.append(Token("EOF", "", tokens[-1].line if tokens else 1, tokens[-1].column if tokens else 1))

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
