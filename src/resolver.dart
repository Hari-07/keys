import 'expr.dart';
import 'expr_visitor.dart';
import 'interpreter.dart';
import 'keys.dart';
import 'stmt.dart';
import 'stmt_visitor.dart';
import 'token.dart';

class Resolver implements ExprVisitor<void>, StmtVisitor<void> {
  final Interpreter _interpreter;
  final List<Map<String, bool>> scopes = [];

  _FunctionType _currentFunction = _FunctionType.none;
  _ClassType _currentKlass = _ClassType.none;

  Resolver(this._interpreter);

  @override
  void visitAssignExpr(AssignExpr expr) {
    _resolveExpr(expr.value);
    _resolveLocal(expr, expr.name);

    return;
  }

  @override
  void visitBinaryExpr(BinaryExpr expr) {
    _resolveExpr(expr.left);
    _resolveExpr(expr.right);
    return;
  }

  @override
  void visitBlockStmt(BlockStmt stmt) {
    _beginScope();
    resolveStatements(stmt.statements);
    _endScope();
  }

  @override
  void visitCallExpr(CallExpr expr) {
    _resolveExpr(expr.callee);

    for (final arg in expr.arguments) {
      _resolveExpr(arg);
    }
    return;
  }

  @override
  void visitExpressionStmt(ExpressionStmt stmt) {
    _resolveExpr(stmt.expression);
  }

  @override
  // The function itself is binded to the outer scope
  // The params are bound to the scope inside the function
  void visitFunctionStmt(FunctionStmt stmt) {
    _declare(stmt.name);
    _define(stmt.name);

    _resolveFunction(stmt, _FunctionType.function);
  }

  @override
  void visitGroupingExpr(GroupingExpr expr) {
    _resolveExpr(expr.expression);
    return;
  }

  @override
  void visitIfStmt(IfStmt stmt) {
    _resolveExpr(stmt.condition);
    _resolveStatement(stmt.thenBranch);
    if (stmt.elseBranch != null) _resolveStatement(stmt.elseBranch!);
  }

  @override
  void visitLiteralExpr(LiteralExpr expr) {
    return;
  }

  @override
  void visitLogicalExpr(LogicalExpr expr) {
    _resolveExpr(expr.left);
    _resolveExpr(expr.right);
    return;
  }

  @override
  void visitPrintStmt(PrintStmt stmt) {
    _resolveExpr(stmt.expression);
  }

  @override
  void visitReturnStmt(ReturnStmt stmt) {
    if (_currentFunction == _FunctionType.none) {
      Keys.error(stmt.keyword, 'Top level return not allowed');
    }

    final value = stmt.value;
    if (value != null) {
      if (_currentFunction == _FunctionType.initializer) {
        Keys.error(stmt.keyword, 'Initializer cannot return a value');
      }
      _resolveExpr(value);
    }
  }

  @override
  void visitUnaryExpr(UnaryExpr expr) {
    _resolveExpr(expr.right);
    return;
  }

  @override
  void visitVarStmt(VarStmt stmt) {
    _declare(stmt.name);

    if (stmt.initializer != null) {
      _resolveExpr(stmt.initializer!);
    }
    _define(stmt.name);
  }

  @override
  void visitVariableExpr(VariableExpr expr) {
    if (scopes.isNotEmpty && scopes.last[expr.name.lexeme] == false) {
      Keys.error(expr.name, "Can't read local variable in its own initializer");
    }

    _resolveLocal(expr, expr.name);
    return;
  }

  @override
  void visitWhileStmt(WhileStmt stmt) {
    _resolveExpr(stmt.condition);
    _resolveStatement(stmt.body);
  }

  void _beginScope() {
    scopes.add({});
  }

  void _endScope() {
    scopes.removeLast();
  }

  void resolveStatements(List<Stmt> statements) {
    for (final stmt in statements) {
      _resolveStatement(stmt);
    }
  }

  void _resolveStatement(Stmt statement) {
    statement.accept(this);
  }

  void _resolveExpr(Expr expression) {
    expression.accept(this);
  }

  void _declare(Token name) {
    if (scopes.isEmpty) return;

    final scope = scopes.last;
    if (scope.containsKey(name.lexeme)) {
      Keys.error(name, 'Local scope variable collision');
    }
    scope[name.lexeme] = false;
  }

  void _define(Token name) {
    if (scopes.isEmpty) return;
    final scope = scopes.last;
    scope[name.lexeme] = true;
  }

  void _resolveLocal(Expr expr, Token name) {
    for (final (index, scope) in scopes.reversed.indexed) {
      if (scope.containsKey(name.lexeme)) {
        _interpreter.resolve(expr, index);
        return;
      }
    }
  }

  void _resolveFunction(FunctionStmt stmt, _FunctionType functionType) {
    _FunctionType enclosingFunctionType = _currentFunction;
    _currentFunction = functionType;

    _beginScope();
    for (final param in stmt.params) {
      _declare(param);
      _define(param);
    }
    resolveStatements(stmt.body);
    _endScope();

    _currentFunction = enclosingFunctionType;
  }

  @override
  void visitClassStmt(ClassStmt stmt) {
    _ClassType enclosingClass = _currentKlass;
    _currentKlass = _ClassType.klass;

    _declare(stmt.name);
    _define(stmt.name);

    final superClass = stmt.superClass;
    if (superClass != null) {
      _currentKlass = _ClassType.subClass;
      if (superClass.name.lexeme == stmt.name.lexeme) {
        Keys.error(superClass.name, 'Class cannot inherit from itself');
      }
      _resolveExpr(superClass);

      _beginScope();
      scopes.last['super'] = true;
    }

    _beginScope();
    scopes.last['this'] = true;

    for (final method in stmt.methods) {
      _FunctionType declaration = _FunctionType.method;
      if (method.name.lexeme == 'init') {
        declaration = _FunctionType.initializer;
      }
      _resolveFunction(method, declaration);
    }

    _currentKlass = enclosingClass;
    _endScope();

    if (superClass != null) _endScope();
  }

  @override
  void visitGetExpr(GetExpr expr) {
    _resolveExpr(expr.object);
    return;
  }

  @override
  void visitSetExpr(SetExpr expr) {
    _resolveExpr(expr.value);
    _resolveExpr(expr.object);
    throw UnimplementedError();
  }

  @override
  void visitThisExpr(ThisExpr expr) {
    if (_currentKlass == _ClassType.none) {
      Keys.error(expr.keyword, "Cant't use this outside a class");
      return;
    }

    _resolveLocal(expr, expr.keyword);
    return;
  }

  @override
  void visitSuperExpr(SuperExpr expr) {
    if (_currentKlass == _ClassType.none) {
      Keys.error(expr.keyword, "Can't user super outside of a class.");
    } else if (_currentKlass == _ClassType.klass) {
      Keys.error(
          expr.keyword, "Can't use super in a class with no superclass.");
    }

    _resolveLocal(expr, expr.keyword);
    return;
  }
}

enum _FunctionType { none, function, method, initializer }

enum _ClassType { none, klass, subClass }
