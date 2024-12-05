import '../environment.dart';
import '../interpreter.dart';
import '../keys_callable.dart';
import '../keys_instance.dart';
import '../return.dart';
import '../stmt.dart';

class KeysFunction implements KeysCallable {
  final FunctionStmt _declaration;
  final Environment _closure;
  final bool _isInitializer;

  KeysFunction(this._declaration, this._closure, this._isInitializer);

  @override
  int arity() {
    return _declaration.params.length;
  }

  @override
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    Environment environment = Environment(_closure);
    for (int i = 0; i < _declaration.params.length; i++) {
      environment.define(_declaration.params[i].lexeme, arguments[i]);
    }

    try {
      interpreter.executeBlock(_declaration.body, environment);
    } on Return catch (r) {
      if (_isInitializer) return _closure.getAt(0, 'this');
      return r.value;
    } catch (e) {
      rethrow;
    }

    if (_isInitializer) return _closure.getAt(0, 'this');
    return null;
  }

  KeysFunction bind(KeysInstance instance) {
    Environment env = Environment(_closure);
    env.define('this', instance);
    return KeysFunction(_declaration, env, _isInitializer);
  }

  @override
  String toString() {
    return '<fn ${_declaration.name.lexeme}>';
  }
}
