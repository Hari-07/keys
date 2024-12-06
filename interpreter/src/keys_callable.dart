// This is used for everything "callable" - functions, classes
import 'interpreter.dart';

class KeysCallable {
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    return null;
  }

  int arity() {
    return 0;
  }
}
