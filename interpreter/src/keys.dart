import 'dart:convert';
import 'dart:io';

import 'interpreter.dart';
import 'parser.dart';
import 'resolver.dart';
import 'runtime_error.dart';
import 'scanner.dart';
import 'token.dart';
import 'token_types.dart';

void main(List<String> args) {
  Keys.main(args);
}

class Keys {
  static bool hadError = false;
  static bool hadRuntimeError = false;

  static final Interpreter interpreter = Interpreter();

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
    if (hadRuntimeError) exit(70);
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
    final stmts = parser.parse();

    if (hadError) return;

    Resolver resolver = Resolver(interpreter);
    resolver.resolveStatements(stmts);

    if (hadError) return;

    interpreter.interpret(stmts);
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

  static void runtimeError(RuntimeError error) {
    print('${error.message} [line ${error.token.line}]');
    hadRuntimeError = true;
  }
}
