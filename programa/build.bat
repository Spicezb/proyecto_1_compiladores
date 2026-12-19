@echo off
title Compilación - Proyecto 1 - Compiladores e Intérpretes

REM Ubicarse en la carpeta del proyecto
cd /d "%~dp0"

echo   Proyecto 1 - Compiladores e Intérpretes

REM Verificar dependencias
if not exist "lib\jflex-full-1.9.1.jar" (
    echo ERROR: No se encontró JFlex.
    pause
    exit /b 1
)

if not exist "lib\java-cup-11b-20151001.jar" (
    echo ERROR: No se encontró Java CUP.
    pause
    exit /b 1
)

echo [1/3] Generando clases de CUP...

java -cp "lib\java-cup-11b-20151001.jar" java_cup.Main -destdir src -parser parser src\parser.cup

if errorlevel 1 (
    echo ERROR al ejecutar CUP.
    pause
    exit /b 1
)

echo.
echo [2/3] Generando analizador léxico...

java -jar lib\jflex-full-1.9.1.jar -d src src\lexer.flex

if errorlevel 1 (
    echo ERROR al ejecutar JFlex.
    pause
    exit /b 1
)

echo.
echo [3/3] Compilando archivos Java...

dir /s /b src\*.java > sources.txt

javac -cp "lib\java-cup-11b-20151001.jar" -d bin @sources.txt

if errorlevel 1 (
    echo ERROR durante la compilación.
    del sources.txt
    pause
    exit /b 1
)

del sources.txt

echo   compilación completada

pause