import 'keys_class.dart';
import 'runtime_error.dart';
import 'token.dart';

class KeysInstance {
  final KeysClass _klass;
  final Map<String, Object?> fields = {};

  KeysInstance(this._klass);

  @override
  String toString() {
    return '${_klass.name} instance';
  }

  Object get(Token name) {
    if (fields.containsKey(name.lexeme)) {
      return fields[name.lexeme]!;
    }

    final method = _klass.findMethod(name.lexeme);
    if (method != null) return method.bind(this);

    throw RuntimeError(
        name, 'Trying to read undefined property ${name.lexeme}.');
  }

  void set(Token name, Object? value) {
    fields[name.lexeme] = value;
  }
}
