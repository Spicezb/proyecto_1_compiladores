import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java_cup.runtime.Symbol;

/** Punto de entrada del analizador lexico. Lee un archivo fuente y guarda tipo, lexema, linea y columna de cada token */

public class Main {

    /* Punto de entrada del analizador lexico, puede ser solo el que queremos analizar y de manera opcional el archivo de salida */
    public static void main(String[] args) {
        if (args.length < 1 || args.length > 2) {
            System.err.println("Uso: java Main <archivoFuente> [archivoSalida]");
            System.exit(1);
        }

        /* Define donde guardar el archivo de salida */
        Path fuente = Path.of(args[0]).toAbsolutePath().normalize();
        Path salida = args.length == 2
                ? Path.of(args[1]).toAbsolutePath().normalize()
                : Path.of("resultados", fuente.getFileName().toString() + ".tokens.txt")
                        .toAbsolutePath().normalize();

        if (!Files.isRegularFile(fuente)) {
            System.err.println("No existe el archivo: " + fuente);
            System.exit(1);
        }

        if (fuente.equals(salida)) {
            System.err.println("El archivo de salida debe ser distinto del archivo fuente.");
            System.exit(1);
        }
        
        /* Abre el archivo y crea el lexer */
        try {
            Files.createDirectories(salida.getParent());

            try (BufferedReader lector = Files.newBufferedReader(fuente, StandardCharsets.UTF_8);
                 BufferedWriter escritor = Files.newBufferedWriter(
                         salida,
                         StandardCharsets.UTF_8,
                         StandardOpenOption.CREATE,
                         StandardOpenOption.TRUNCATE_EXISTING,
                         StandardOpenOption.WRITE)) {

                Lexer lexer = new Lexer(lector);
                escritor.write("TIPO\tLEXEMA\tLINEA\tCOLUMNA");
                escritor.newLine();

                /* Extrae y procesa cada token */
                int totalTokens = 0;
                Symbol token;

                while ((token = lexer.next_token()).sym != sym.EOF) {
                    String tipo = sym.terminalNames[token.sym];
                    String lexema = token.value == null ? "" : token.value.toString();

                    // Evita que un lexema con saltos o tabulaciones rompa el reporte.
                    lexema = lexema.replace("\\", "\\\\")
                                   .replace("\r", "\\r")
                                   .replace("\n", "\\n")
                                   .replace("\t", "\\t");

                    /* Escribe el token en el archivo de salida para generar el reporte */
                    escritor.write(tipo + "\t" + lexema + "\t" + token.left + "\t" + token.right);
                    escritor.newLine();
                    totalTokens++;
                }
                int errores = lexer.getErroresLexicos();
                System.out.println("");
                System.out.println("Tokens válidos encontrados: " + totalTokens);
                System.out.println("Errores encontrados: " + errores);
                System.out.println("Reporte generado: " + salida);
                System.out.println("Nota: los errores lexicos, si existen, aparecen en la consola.");
            }
        } catch (IOException e) {
            System.err.println("No se pudo procesar el archivo: " + e.getMessage());
            System.exit(1);
        }
    }
}
