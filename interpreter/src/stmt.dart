import 'token.dart';
import 'expr.dart';
import 'stmt_visitor.dart';

abstract class Stmt {
  R accept<R>(StmtVisitor<R> visitor);
}

class BlockStmt extends Stmt {
  final List<Stmt> statements;

  BlockStmt(
    this.statements,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitBlockStmt(this);
  }
}

class ClassStmt extends Stmt {
  final Token name;
  final VariableExpr? superClass;
  final List<FunctionStmt> methods;

  ClassStmt(
    this.name,
    this.superClass,
    this.methods,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitClassStmt(this);
  }
}

class ExpressionStmt extends Stmt {
  final Expr expression;

  ExpressionStmt(
    this.expression,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitExpressionStmt(this);
  }
}

class FunctionStmt extends Stmt {
  final Token name;
  final List<Token> params;
  final List<Stmt> body;

  FunctionStmt(
    this.name,
    this.params,
    this.body,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitFunctionStmt(this);
  }
}

class IfStmt extends Stmt {
  final Expr condition;
  final Stmt thenBranch;
  final Stmt? elseBranch;

  IfStmt(
    this.condition,
    this.thenBranch,
    this.elseBranch,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitIfStmt(this);
  }
}

class PrintStmt extends Stmt {
  final Expr expression;

  PrintStmt(
    this.expression,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitPrintStmt(this);
  }
}

class ReturnStmt extends Stmt {
  final Token keyword;
  final Expr? value;

  ReturnStmt(
    this.keyword,
    this.value,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitReturnStmt(this);
  }
}

class VarStmt extends Stmt {
  final Token name;
  final Expr? initializer;

  VarStmt(
    this.name,
    this.initializer,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitVarStmt(this);
  }
}

class WhileStmt extends Stmt {
  final Expr condition;
  final Stmt body;

  WhileStmt(
    this.condition,
    this.body,
  );

  @override
  R accept<R>(StmtVisitor<R> visitor) {
    return visitor.visitWhileStmt(this);
  }
}

