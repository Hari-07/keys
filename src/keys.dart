import 'dart:convert';
import 'dart:io';

import 'ast_printer.dart';
import 'parser.dart';
import 'scanner.dart';
import 'token.dart';
import 'token_types.dart';

void main(List<String> args) {
  Keys.main(args);
}

class Keys {
  static bool hadError = false;

  static void main(List<String> args) {
    if (args.length > 1) {
      print('Usage: jlox [script]');
      exit(64);
    }

    if (args.length == 1) {
      runFile(args[0]);
    } else {
      runPrompt();
    }

    if (hadError) exit(65);
  }

  static void runFile(String path) async {
    final file = File(path);
    final bytes = await file.readAsBytes();
    final content = utf8.decode(bytes);
    run(content);
  }

  static void runPrompt() {
    while (true) {
      stdout.write('> ');
      final line = stdin.readLineSync();
      if (line == null) break;
      run(line);
    }
  }

  static void run(String line) {
    final tokens = Scanner(line).scanTokens();
    final parser = Parser(tokens);
    final expression = parser.parse();
    if (hadError || expression == null) return;

    print(AstPrinter().print(expression));
  }

  static void simplerError(int line, String message) {
    _report(line, '', message);
  }

  static void error(Token token, String message) {
    if (token.type == TokenType.EOF) {
      _report(token.line, ' at end', message);
    }
    _report(token.line, " at '${token.lexeme}'", message);
  }

  static void _report(int line, String location, String message) {
    stderr.writeln('[line $line] Error$location: $message');
    hadError = true;
  }
}
