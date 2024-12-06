import 'token.dart';
import 'expr_visitor.dart';

abstract class Expr {
  R accept<R>(ExprVisitor<R> visitor);
}

class AssignExpr extends Expr {
  final Token name;
  final Expr value;

  AssignExpr(
    this.name,
    this.value,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitAssignExpr(this);
  }
}

class BinaryExpr extends Expr {
  final Expr left;
  final Token operator;
  final Expr right;

  BinaryExpr(
    this.left,
    this.operator,
    this.right,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitBinaryExpr(this);
  }
}

class CallExpr extends Expr {
  final Expr callee;
  final Token paren;
  final List<Expr> arguments;

  CallExpr(
    this.callee,
    this.paren,
    this.arguments,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitCallExpr(this);
  }
}

class GetExpr extends Expr {
  final Expr object;
  final Token name;

  GetExpr(
    this.object,
    this.name,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitGetExpr(this);
  }
}

class GroupingExpr extends Expr {
  final Expr expression;

  GroupingExpr(
    this.expression,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitGroupingExpr(this);
  }
}

class LiteralExpr extends Expr {
  final Object? value;

  LiteralExpr(
    this.value,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitLiteralExpr(this);
  }
}

class LogicalExpr extends Expr {
  final Expr left;
  final Token operator;
  final Expr right;

  LogicalExpr(
    this.left,
    this.operator,
    this.right,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitLogicalExpr(this);
  }
}

class SetExpr extends Expr {
  final Expr object;
  final Token name;
  final Expr value;

  SetExpr(
    this.object,
    this.name,
    this.value,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitSetExpr(this);
  }
}

class SuperExpr extends Expr {
  final Token keyword;
  final Token method;

  SuperExpr(
    this.keyword,
    this.method,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitSuperExpr(this);
  }
}

class ThisExpr extends Expr {
  final Token keyword;

  ThisExpr(
    this.keyword,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitThisExpr(this);
  }
}

class UnaryExpr extends Expr {
  final Token operator;
  final Expr right;

  UnaryExpr(
    this.operator,
    this.right,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitUnaryExpr(this);
  }
}

class VariableExpr extends Expr {
  final Token name;

  VariableExpr(
    this.name,
  );

  @override
  R accept<R>(ExprVisitor<R> visitor) {
    return visitor.visitVariableExpr(this);
  }
}

