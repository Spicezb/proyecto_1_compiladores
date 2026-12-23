import java.io.BufferedReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java_cup.runtime.Symbol;

public class TestLexer {

    public static void main(String[] args) throws Exception {

        // Verificar que recibimos un archivo
        if (args.length == 0) {
            System.out.println("Debe indicar un archivo.");
            return;
        }

        // Abrir el archivo fuente
        try (BufferedReader reader =
                 Files.newBufferedReader(
                     Path.of(args[0]),
                     StandardCharsets.UTF_8)) {

            // Crear el analizador léxico
            Lexer lexer = new Lexer(reader);

            Symbol token;

            // Recorrer los tokens hasta EOF
            while ((token = lexer.next_token()).sym != sym.EOF) {

                String tipo = sym.terminalNames[token.sym];
                String lexema = (String) token.value;

                System.out.printf(
                    "%-20s %-15s linea=%d columna=%d%n",
                    tipo,
                    lexema,
                    token.left,
                    token.right
                );
            }
        }
    }
}
