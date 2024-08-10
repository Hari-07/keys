import 'dart:convert';
import 'dart:io';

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
    print(line);
  }

  static void error(int line, String message) {
    _report(line, '', message);
  }

  static void _report(int line, String location, String message) {
    stderr.writeln('[line $line] Error$location: $message');
    hadError = true;
  }
}
