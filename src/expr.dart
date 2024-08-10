import 'token.dart';

abstract class Expr {}

class BinaryExpr extends Expr {
  final Expr left;
  final Token operator;
  final Expr right;

  BinaryExpr(
    this.left,
    this.operator,
    this.right,
  );
}

class GroupingExpr extends Expr {
  final Expr expression;

  GroupingExpr(
    this.expression,
  );
}

class LiteralExpr extends Expr {
  final Object value;

  LiteralExpr(
    this.value,
  );
}

class UnaryExpr extends Expr {
  final Token operator;
  final Expr right;

  UnaryExpr(
    this.operator,
    this.right,
  );
}
