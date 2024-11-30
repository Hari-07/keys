import '../interpreter.dart';
import '../keys_callable.dart';

class Clock implements KeysCallable {
  @override
  int arity() {
    return 0;
  }

  @override
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    return DateTime.now().millisecondsSinceEpoch / 1000.0;
  }

  @override
  String toString() {
    return '<native fn>';
  }
}
