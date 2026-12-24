# Documentación técnica para la ejecución del proyecto

## Requisitos previos
- Tener instalado JDK 25 u otra versión compatible.

## Dependecias utilizadas:
- JFlex 1.9.1
- CUP 0.11b

Los archivos de las dependencias se encuentran en `/lib`

## Archivos .bat

Los archivos .bat sirven para simplificar la ejecución de los comandos, ya que son bastante complejos. Estos permiten ejecutar los comandos necesarios sin tener que escribir uno por uno.

Se corren desde `programa/` con:

```bash
.\build.bat
.\run.bat nombre_archivo.txt
.\pruebas.bat
```

### Resumen de archivos .bat

- `build.bat` se encarga de compilar el proyecto.
- `run.bat` ejecuta el análisis léxico sobre el archivo especificado, el resultado se guarda en `resultado/`. Dicho archivo debe añadirse previamente a la carpeta `pruebas/`.
- `pruebas.bat` ejecuta la totalidad de las pruebas y muestra los resultados en la terminal. 