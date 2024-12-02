import 'runtime_error.dart';
import 'token.dart';

/// Implements a table that contains the variables in a particular scope
class Environment {
  // This refers to the scope that's immediately above the scope that this
  // environment represents
  final Environment? _enclosing;
  final Map<String, Object?> _values = {};

  Environment([this._enclosing]);

  void define(String name, Object? value) {
    _values[name] = value;
  }

  Object? get(Token name) {
    if (_values.containsKey(name.lexeme)) {
      return _values[name.lexeme];
    }

    if (_enclosing != null) return _enclosing.get(name);

    throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
  }

  Object? getAt(int depth, Token name) {
    final env = _ancestor(depth);
    final value = env.get(name);
    return value;
  }

  void assign(Token name, Object? value) {
    if (_values.containsKey(name.lexeme)) {
      _values[name.lexeme] = value;
      return;
    }

    if (_enclosing != null) return _enclosing.assign(name, value);

    throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
  }

  void assignAt(int depth, Token name, Object? value) {
    final env = _ancestor(depth);
    env.assign(name, value);
  }

  Environment _ancestor(int depth) {
    Environment env = this;
    for (int i = 0; i < depth; i++) {
      final enclosing = env._enclosing;
      if (enclosing == null) {
        throw Error();
      }
      env = enclosing;
    }

    return env;
  }
}
