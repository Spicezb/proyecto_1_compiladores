@echo off
title Ejecución de suite de pruebas 
chcp 65001 > nul

echo Ejecutando suite de pruebas

for /f "delims=" %%F in ('dir /b /a-d ".\pruebas\*.txt" ^| sort') do (
    echo.
    echo ===== %%F =====

    java "-Dstdout.encoding=UTF-8" "-Dstderr.encoding=UTF-8" ^
        -cp "bin;lib\java-cup-11b-20151001.jar" ^
        TestLexer ".\pruebas\%%F"
)