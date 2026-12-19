@echo off
title Ejecución - Proyecto 1 - Compiladores e Intérpretes

cd /d "%~dp0"

echo   Ejecutando analizador léxico

java -cp "bin;lib\java-cup-11b-20151001.jar" Main %*

if errorlevel 1 (
    echo.
    echo ERROR durante la ejecución.
    pause
    exit /b 1
)

pause