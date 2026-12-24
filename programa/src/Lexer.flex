import java_cup.runtime.Symbol;

%%

// Declaraciones ------------------------------------------

%public
%class Lexer

// Permite reconocer caracteres unicode, importante para los símbolos
%unicode             
%cup   

// Para el contador de líneas             
%line                

// Para el contador de columnas
%column

// Son estados exclusivos para que no implementen las reglas generales
%xstate CADENA       
%xstate CARACTER
%xstate COMENTARIO
%xstate RECUPERACION

%{
    private Symbol symbol(int tipo, String lexema) {    // tipo es int porque CUP identifica las terminales con enteros
        return new Symbol(tipo, yyline + 1, yycolumn + 1, lexema);      // +1 para que la línea y la columna comiencen desde 1 y no desde 0
    }                  // tipo, línea, columna y lexema

    private StringBuilder lexemaActual = new StringBuilder();

    private int lineaInicio;
    private int columnaInicio;
    private boolean caracterInvalido = false;
    private int erroresLexicos = 0;

    public int getErroresLexicos() {
    return erroresLexicos;
    }
%}

// Expresiones regulares o macros -------------------------

ESPACIO = [ \t\f]
SALTO_LINEA = \r\n|\r|\n
RESTO_LINEA = [^\r\n]+
COMENTARIO_LINEA = \|[^\r\n]*
IDENTIFICADOR = [a-zA-Z_][a-zA-Z0-9_]*
ENTERO = 0|[1-9][0-9]*
FLOTANTE = (0|[1-9][0-9]*)\.([0-9]*[1-9]|0)
INCREMENTO = "++"
DECREMENTO = "--"
SUMA = "+"
RESTA = "-"
MULTIPLICACION = "*"
DIVISION_ENTERA = "//"
DIVISION = "/"
POTENCIA = "pot"
MODULO = "mod"
MENOR_IGUAL = "<="
MAYOR_IGUAL = ">="
IGUAL = "=="
DIFERENTE = "!="
MENOR_QUE = "<"
MAYOR_QUE = ">"
AND = "λ"
OR = "θ"
NOT = "Σ"
ASIGNACION = "Ͱ"
INICIO_BLOQUE = "¿"
FIN_BLOQUE = "?"
PARENTESIS_IZQ = "є"
PARENTESIS_DER = "э"
CORCHETE_IZQ = "ʃ"
CORCHETE_DER = "ʅ"
FIN_EXPRESION = "»"
COMA = ","

%%

// Reglas léxicas -----------------------------------------

// Espacios, saltos de línea y comentarios

{ESPACIO}+           { /* Ignora espacios */ }
{SALTO_LINEA}        { /* Ignora saltos de línea */ }
{COMENTARIO_LINEA}   { /* Ignora un comentario de una línea*/ }

"¡"                  { yybegin(COMENTARIO); }

// Inicio de cadena

\" {
    lineaInicio = yyline + 1;
    columnaInicio = yycolumn + 1;

    lexemaActual.setLength(0);
    lexemaActual.append(yytext());

    yybegin(CADENA);
}

// Inicio de caracter

\' {
    caracterInvalido = false;
    lineaInicio = yyline + 1;
    columnaInicio = yycolumn + 1;

    lexemaActual.setLength(0);
    lexemaActual.append(yytext());

    yybegin(CARACTER);
}

// Palabras reservadas

"glob"               { return symbol(sym.GLOBAL, yytext()); } // yytext() manda el lexema y sym.GLOBAL el int del tipo
"loc"                { return symbol(sym.LOCAL, yytext()); }
"gift"               { return symbol(sym.FUNCION, yytext()); }
"navidad"            { return symbol(sym.MAIN, yytext()); }
"coal"               { return symbol(sym.TIPO_COAL, yytext()); }
"get"                { return symbol(sym.LEER, yytext()); }
"show"               { return symbol(sym.ESCRIBIR, yytext()); }
"if"                 { return symbol(sym.IF, yytext()); }
"elif"               { return symbol(sym.ELIF, yytext()); }
"else"               { return symbol(sym.ELSE, yytext()); }
"loop"               { return symbol(sym.LOOP, yytext()); }
"exit"               { return symbol(sym.EXIT, yytext()); }
"when"               { return symbol(sym.WHEN, yytext()); }
"end"                { return symbol(sym.END, yytext()); }
"switch"             { return symbol(sym.SWITCH, yytext()); }
"case"               { return symbol(sym.CASE, yytext()); }
"default"            { return symbol(sym.DEFAULT, yytext()); }
"return"             { return symbol(sym.RETURN, yytext()); }
"break"              { return symbol(sym.BREAK, yytext()); }

// Tipos de dato

"int"                { return symbol(sym.TIPO_ENTERO, yytext()); }
"float"              { return symbol(sym.TIPO_FLOTANTE, yytext()); }
"bool"               { return symbol(sym.TIPO_BOOLEANO, yytext()); }
"char"               { return symbol(sym.TIPO_CARACTER, yytext()); }
"str"                { return symbol(sym.TIPO_CADENA, yytext()); }

// Literales booleanos

"true"               { return symbol(sym.BOOLEANO, yytext()); }
"false"              { return symbol(sym.BOOLEANO, yytext()); }

// Números

[0-9]+[a-zA-Z_][a-zA-Z0-9_]* { System.err.println("Error léxico: identificador inválido '" + yytext() + "' en línea " + (yyline + 1) + ", columna " + (yycolumn + 1));
    erroresLexicos++;
    yybegin(RECUPERACION); 
}  // Evita reconocer entero e identificador al tener algo como 9abc

0[0-9]+(\.[0-9]+)? { System.err.println("Error léxico: número inválido '" + yytext() + "' en línea " + (yyline + 1) + ", columna " + (yycolumn + 1)); 
    erroresLexicos++;
    yybegin(RECUPERACION); 
}      // Evita algo como 012.01

(0|[1-9][0-9]*)\.[0-9]+0 { System.err.println("Error léxico: número flotante inválido '" + yytext() + "' en línea " + (yyline + 1) + ", columna " + (yycolumn + 1));
    erroresLexicos++;
    yybegin(RECUPERACION);
}     // Evita cosas como .00 o .50

{FLOTANTE}           { return symbol(sym.FLOTANTE, yytext()); }
{ENTERO}             { return symbol(sym.ENTERO, yytext()); }

// Operadores aritméticos

{INCREMENTO}         { return symbol(sym.INCREMENTO, yytext()); }
{DECREMENTO}         { return symbol(sym.DECREMENTO, yytext()); }
{SUMA}               { return symbol(sym.SUMA, yytext()); }
{RESTA}              { return symbol(sym.RESTA, yytext()); }
{MULTIPLICACION}     { return symbol(sym.MULTIPLICACION, yytext()); }
{DIVISION_ENTERA}    { return symbol(sym.DIVISION_ENTERA, yytext()); }
{DIVISION}           { return symbol(sym.DIVISION, yytext()); }
{POTENCIA}           { return symbol(sym.POTENCIA, yytext()); }
{MODULO}             { return symbol(sym.MODULO, yytext()); }

// Operadores relacionales

{MENOR_IGUAL}        { return symbol(sym.MENOR_IGUAL, yytext()); }
{MAYOR_IGUAL}        { return symbol(sym.MAYOR_IGUAL, yytext()); }
{IGUAL}              { return symbol(sym.IGUAL, yytext()); }
{DIFERENTE}          { return symbol(sym.DIFERENTE, yytext()); }
{MENOR_QUE}          { return symbol(sym.MENOR_QUE, yytext()); }
{MAYOR_QUE}          { return symbol(sym.MAYOR_QUE, yytext()); }

// Operadores lógicos

{AND}                { return symbol(sym.AND, yytext()); }
{OR}                 { return symbol(sym.OR, yytext()); }
{NOT}                { return symbol(sym.NOT, yytext()); }

// Asignación

{ASIGNACION}         { return symbol(sym.ASIGNACION, yytext()); }

// Delimitadores y símbolos

{INICIO_BLOQUE}      { return symbol(sym.INICIO_BLOQUE, yytext()); }
{FIN_BLOQUE}         { return symbol(sym.FIN_BLOQUE, yytext()); }
{PARENTESIS_IZQ}     { return symbol(sym.PARENTESIS_IZQ, yytext()); }
{PARENTESIS_DER}     { return symbol(sym.PARENTESIS_DER, yytext()); }
{CORCHETE_IZQ}       { return symbol(sym.CORCHETE_IZQ, yytext()); }
{CORCHETE_DER}       { return symbol(sym.CORCHETE_DER, yytext()); }
{FIN_EXPRESION}      { return symbol(sym.FIN_EXPRESION, yytext()); }
{COMA}               { return symbol(sym.COMA, yytext()); }

// Identificadores

{IDENTIFICADOR}      { return symbol(sym.IDENTIFICADOR, yytext()); }  

// State Cadena

<CADENA> {
    \" {
        lexemaActual.append(yytext());
        yybegin(YYINITIAL);

        return new Symbol(
            sym.CADENA,
            lineaInicio,
            columnaInicio,
            lexemaActual.toString()
        );
    }

    \\[^\r\n] | [^\"\\] | \\ {              // Va agregando a la cadena
        lexemaActual.append(yytext());
    }

    <<EOF>> {
        System.err.println("Error léxico: cadena sin cerrar. Línea " + lineaInicio + ", columna " + columnaInicio);
        erroresLexicos++;
        return new Symbol(sym.EOF);
    }

}

// State CARACTER

<CARACTER> {
    \' {
        if (!caracterInvalido && lexemaActual.length() > 1) {
            lexemaActual.append(yytext());
            yybegin(YYINITIAL);

            return new Symbol(sym.CARACTER, lineaInicio, columnaInicio, lexemaActual.toString());

        } else {
            System.err.println("Error léxico: caracter inválido en línea " + lineaInicio + ", columna " + columnaInicio);
            erroresLexicos++;
            yybegin(RECUPERACION);
        }

    }

    \\[ntr\\'\"] | [^\'\\\r\n] {     // Solo se permite un único caracter dentro de las comillas
        if (lexemaActual.length() == 1 && !caracterInvalido) {
            lexemaActual.append(yytext());

        } else {
            caracterInvalido = true;
        }
    }

    \\[^\r\n] | \\ {                 // No se permiten secuencias de escape inválidas
        caracterInvalido = true;
    }

    {SALTO_LINEA} {
    System.err.println("Error léxico: caracter sin cerrar en línea " + lineaInicio + ", columna " + columnaInicio);
    erroresLexicos++;
    yybegin(YYINITIAL);
    }

    <<EOF>> {
        System.err.println("Error léxico: caracter sin cerrar. Línea " + lineaInicio + ", columna " + columnaInicio);
        erroresLexicos++;
        return new Symbol(sym.EOF);
    }
}

<COMENTARIO> {
    "!" {
        yybegin(YYINITIAL);
    }

    [^!] {
        // Ignora el contenido del comentario
    }

    <<EOF>> {         // El comentario llega hasta el final del archivo, no importa si no cierra
        return new Symbol(sym.EOF);
    }
}

// Errores

. {
    System.err.println("Error léxico: símbolo no reconocido '" + yytext() + "' en línea " + (yyline + 1) + ", columna " + (yycolumn + 1));

    erroresLexicos++;
    yybegin(RECUPERACION);
}

<RECUPERACION> {
    {RESTO_LINEA} { /* Descarta el resto de la línea */ }
    {SALTO_LINEA} { yybegin(YYINITIAL); }
}