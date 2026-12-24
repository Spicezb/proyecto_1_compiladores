@echo off
title Ejecución de prueba individual
chcp 65001 > nul

if "%~1"=="" (
    echo ERROR: Debe indicar el nombre de la prueba.
    echo.
    echo Uso: run.bat nombre_archivo.txt
    exit /b 1
)

set "ARCHIVO=pruebas\%~1"

if not exist "%ARCHIVO%" (
    echo ERROR: No se encontro el archivo "%ARCHIVO%".
    exit /b 1
)

echo Ejecutando prueba: %~1
echo.

java "-Dstdout.encoding=UTF-8" "-Dstderr.encoding=UTF-8" ^
    -cp "bin;lib\java-cup-11b-20151001.jar" ^
    Main "%ARCHIVO%"

if errorlevel 1 (
    echo.
    echo ERROR durante la ejecución.
    exit /b 1
)

echo.
echo Prueba finalizada.