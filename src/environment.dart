import 'runtime_error.dart';
import 'token.dart';

/// Implements a table that contains the variables in a particular scope
class Environment {
  // This refers to the scope that's immediately above the scope that this
  // environment represents
  final Environment? enclosing;
  final Map<String, Object?> _values = {};

  Environment([this.enclosing]);

  void define(String name, Object? value) {
    _values[name] = value;
  }

  Object? get(Token name) {
    if (_values.containsKey(name.lexeme)) {
      return _values[name.lexeme];
    }

    if (enclosing != null) return enclosing!.get(name);

    throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
  }

  void assign(Token name, Object? value) {
    if (_values.containsKey(name.lexeme)) {
      _values[name.lexeme] = value;
      return;
    }

    if (enclosing != null) return enclosing!.assign(name, value);

    throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
  }
}
