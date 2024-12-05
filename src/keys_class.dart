import 'functions/keys_function.dart';
import 'interpreter.dart';
import 'keys_callable.dart';
import 'keys_instance.dart';

class KeysClass implements KeysCallable {
  final String name;
  final Map<String, KeysFunction> _methods;

  KeysClass(this.name, this._methods);

  @override
  String toString() {
    return name;
  }

  @override
  int arity() {
    final initializer = findMethod('init');

    if (initializer == null) return 0;
    return initializer.arity();
  }

  @override
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    final instance = KeysInstance(this);

    // Constructor
    final initializer = findMethod('init');
    if (initializer != null) {
      initializer.bind(instance).call(interpreter, arguments);
    }

    return instance;
  }

  KeysFunction? findMethod(String name) {
    return _methods[name];
  }
}
