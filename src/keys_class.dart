import 'functions/keys_function.dart';
import 'interpreter.dart';
import 'keys_callable.dart';
import 'keys_instance.dart';

class KeysClass implements KeysCallable {
  final String name;
  final Map<String, KeysFunction> _methods;
  final KeysClass? superClass;

  KeysClass(this.name, this.superClass, this._methods);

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
    if (_methods.containsKey(name)) {
      return _methods[name];
    }

    if (superClass != null) {
      return superClass!.findMethod(name);
    }

    return null;
  }
}
