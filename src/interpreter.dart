import 'environment.dart';
import 'expr.dart';
import 'expr_visitor.dart';
import 'functions/keys_function.dart';
import 'functions/native_functions.dart';
import 'keys.dart';
import 'keys_callable.dart';
import 'keys_class.dart';
import 'keys_instance.dart';
import 'return.dart';
import 'runtime_error.dart';
import 'stmt.dart';
import 'stmt_visitor.dart';
import 'token.dart';
import 'token_types.dart';

class Interpreter implements ExprVisitor<Object?>, StmtVisitor<void> {
  // Global scope
  final Environment globals = Environment();
  late Environment _environment;
  final Map<Expr, int> _locals = {};

  Interpreter() {
    _environment = globals;

    globals.define('clock', Clock());
  }

  void interpret(List<Stmt> stmts) {
    try {
      for (final stmt in stmts) {
        _execute(stmt);
      }
    } on RuntimeError catch (error) {
      Keys.runtimeError(error);
    }
  }

  void _execute(Stmt stmt) {
    stmt.accept(this);
  }

  String _stringify(Object? object) {
    if (object == null) return 'nil';

    if (object is num) {
      String text = object.toString();
      if (text.endsWith('.0')) {
        text = text.substring(0, text.length - 2);
      }
      return text;
    }

    return object.toString();
  }

  @override
  Object? visitBinaryExpr(BinaryExpr expr) {
    final left = _evaluate(expr.left);
    final right = _evaluate(expr.right);

    switch (expr.operator.type) {
      case TokenType.MINUS:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num) - (right as num);
      case TokenType.SLASH:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num) / (right as num);
      case TokenType.STAR:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num) * (right as num);
      case TokenType.PLUS:
        if (left is num && right is num) {
          return left + right;
        }
        if (left is String && right is String) {
          return '$left$right';
        }
        throw RuntimeError(
            expr.operator, 'Operands must be two numbers or two strings');
      case TokenType.GREATER:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num) > (right as num);
      case TokenType.GREATER_EQUAL:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num) >= (right as num);
      case TokenType.LESS:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num) < (right as num);
      case TokenType.LESS_EQUAL:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num) <= (right as num);
      case TokenType.BANG_EQUAL:
        return !_isEqual(left, right);
      case TokenType.EQUAL_EQUAL:
        return _isEqual(left, right);
      default:
        return null;
    }
  }

  @override
  Object? visitGroupingExpr(GroupingExpr expr) {
    return _evaluate(expr.expression);
  }

  @override
  Object? visitLiteralExpr(LiteralExpr expr) {
    return expr.value;
  }

  @override
  Object? visitUnaryExpr(UnaryExpr expr) {
    final right = _evaluate(expr.right);

    if (right == null) return null;

    switch (expr.operator.type) {
      case TokenType.MINUS:
        _checkNumberOperand(expr.operator, right);
        return -(right as num);
      case TokenType.BANG:
        return !_isTruthy(right);
      default:
        return null;
    }
  }

  Object? _evaluate(Expr expr) {
    return expr.accept(this);
  }

  bool _isTruthy(Object? obj) {
    if (obj == null) return false;
    if (obj is bool) return obj;

    return true;
  }

  bool _isEqual(Object? a, Object? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;

    return a == b;
  }

  void _checkNumberOperand(Token operator, Object? operand) {
    if (operand is num) return;
    throw RuntimeError(operator, 'Operand must be a number');
  }

  void _checkNumberOperands(Token operator, Object? left, Object? right) {
    if (left is num && right is num) return;

    throw RuntimeError(operator, 'Operand must be numbers');
  }

  @override
  void visitExpressionStmt(ExpressionStmt stmt) {
    _evaluate(stmt.expression);
  }

  @override
  void visitPrintStmt(PrintStmt stmt) {
    final value = _evaluate(stmt.expression);
    print(value);
  }

  @override
  void visitVarStmt(VarStmt stmt) {
    Object? value;

    final initializer = stmt.initializer;
    if (initializer != null) {
      value = _evaluate(initializer);
    }

    _environment.define(stmt.name.lexeme, value);
  }

  @override
  Object? visitVariableExpr(VariableExpr expr) {
    return _lookUpVariable(expr.name, expr);
  }

  @override
  Object? visitAssignExpr(AssignExpr expr) {
    Object? value = _evaluate(expr.value);

    final depth = _locals[expr];
    if (depth == null) {
      globals.assign(expr.name, value);
    } else {
      _environment.assignAt(depth, expr.name, value);
    }

    return value;
  }

  @override
  void visitBlockStmt(BlockStmt stmt) {
    executeBlock(stmt.statements, Environment(_environment));
  }

  void executeBlock(List<Stmt> statements, Environment environment) {
    final previous = _environment;

    try {
      _environment = environment;
      for (final stmt in statements) {
        _execute(stmt);
      }
    } finally {
      _environment = previous;
    }
  }

  @override
  void visitIfStmt(IfStmt stmt) {
    if (_isTruthy(_evaluate(stmt.condition))) {
      _execute(stmt.thenBranch);
    } else if (stmt.elseBranch != null) {
      _execute(stmt.elseBranch!);
    }

    return;
  }

  @override
  Object? visitLogicalExpr(LogicalExpr expr) {
    final left = _evaluate(expr.left);

    if (expr.operator.type == TokenType.OR) {
      if (_isTruthy(left)) return left;
    } else {
      if (!_isTruthy(left)) return left;
    }

    return _evaluate(expr.right);
  }

  @override
  void visitWhileStmt(WhileStmt stmt) {
    while (_isTruthy(_evaluate(stmt.condition))) {
      _execute(stmt.body);
    }
  }

  @override
  Object? visitCallExpr(CallExpr expr) {
    final callee = _evaluate(expr.callee);

    List<Object?> evaluatedArgs = [];
    for (final arg in expr.arguments) {
      evaluatedArgs.add(_evaluate(arg));
    }

    if (callee is! KeysCallable) {
      throw RuntimeError(expr.paren, 'Cannot invoke a non callable');
    }

    KeysCallable function = callee;

    if (evaluatedArgs.length != function.arity()) {
      throw RuntimeError(
        expr.paren,
        'Expected ${function.arity()} arguments but got ${evaluatedArgs.length}.',
      );
    }

    return function.call(this, evaluatedArgs);
  }

  @override
  void visitFunctionStmt(FunctionStmt stmt) {
    KeysFunction fn = KeysFunction(stmt, _environment, false);
    _environment.define(stmt.name.lexeme, fn);
  }

  @override
  void visitReturnStmt(ReturnStmt stmt) {
    Object? value;
    final returnValue = stmt.value;
    if (returnValue != null) value = _evaluate(returnValue);

    throw Return(value);
  }

  /// Remembers the depth of the binded var
  void resolve(Expr expr, int depth) {
    _locals[expr] = depth;
  }

  @override
  void visitClassStmt(ClassStmt stmt) {
    KeysClass? superClass;
    if (stmt.superClass != null) {
      final maybeSuperClass = _evaluate(stmt.superClass!);
      if (maybeSuperClass is! KeysClass) {
        throw RuntimeError(stmt.superClass!.name, 'Superclass must be a class');
      }
      superClass = maybeSuperClass;
    }

    _environment.define(stmt.name.lexeme, null);

    if (superClass != null) {
      _environment = Environment(_environment);
      _environment.define('super', superClass);
    }

    final Map<String, KeysFunction> methods = {};
    for (final method in stmt.methods) {
      final fn =
          KeysFunction(method, _environment, (method.name.lexeme == 'init'));
      methods[method.name.lexeme] = fn;
    }

    KeysClass klass = KeysClass(stmt.name.lexeme, superClass, methods);

    if (superClass != null) {
      _environment = _environment.enclosing!;
    }

    _environment.assign(stmt.name, klass);
  }

  @override
  Object? visitGetExpr(GetExpr expr) {
    final object = _evaluate(expr.object);

    if (object is KeysInstance) {
      return object.get(expr.name);
    }

    throw RuntimeError(expr.name, 'Cannot access property on a non-instance');
  }

  @override
  Object? visitSetExpr(SetExpr expr) {
    final object = _evaluate(expr.object);

    if (object is! KeysInstance) {
      throw RuntimeError(expr.name, 'Cannot access property on a non-instance');
    }

    final value = _evaluate(expr.value);
    object.set(expr.name, value);
    return value;
  }

  @override
  Object? visitThisExpr(ThisExpr expr) {
    return _lookUpVariable(expr.keyword, expr);
  }

  Object? _lookUpVariable(Token name, Expr expr) {
    final depth = _locals[expr];
    if (depth == null) {
      return globals.get(name);
    } else {
      return _environment.getAt(depth, name.lexeme);
    }
  }

  @override
  Object? visitSuperExpr(SuperExpr expr) {
    final depth = _locals[expr]!;
    KeysClass superClass = _environment.getAt(depth, 'super') as KeysClass;
    KeysInstance object = _environment.getAt(depth - 1, 'this') as KeysInstance;

    final method = superClass.findMethod(expr.method.lexeme);

    if (method == null) {
      throw RuntimeError(
          expr.method, 'Undefined property ${expr.method.lexeme}');
    }

    return method.bind(object);
  }
}
