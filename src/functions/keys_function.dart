import '../environment.dart';
import '../interpreter.dart';
import '../keys_callable.dart';
import '../return.dart';
import '../stmt.dart';

class KeysFunction implements KeysCallable {
  final FunctionStmt _declaration;

  KeysFunction(this._declaration);

  @override
  int arity() {
    return _declaration.params.length;
  }

  @override
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    Environment environment = Environment(interpreter.globals);
    for (int i = 0; i < _declaration.params.length; i++) {
      environment.define(_declaration.params[i].lexeme, arguments[i]);
    }

    try {
      interpreter.executeBlock(_declaration.body, environment);
    } on Return catch (r) {
      return r.value;
    } catch (e) {
      rethrow;
    }
    return null;
  }

  @override
  String toString() {
    return '<fn ${_declaration.name.lexeme}>';
  }
}
