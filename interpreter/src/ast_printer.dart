// import 'expr.dart';
// import 'expr_visitor.dart';

// class AstPrinter implements ExprVisitor<String> {
//   String print(Expr expr) {
//     return expr.accept(this);
//   }

//   @override
//   String visitBinaryExpr(BinaryExpr expr) {
//     return _paranthesize(expr.operator.lexeme, [expr.left, expr.right]);
//   }

//   @override
//   String visitGroupingExpr(GroupingExpr expr) {
//     return _paranthesize('group', [expr.expression]);
//   }

//   @override
//   String visitLiteralExpr(LiteralExpr expr) {
//     if (expr.value == null) {
//       return 'nil';
//     }
//     return expr.value.toString();
//   }

//   @override
//   String visitUnaryExpr(UnaryExpr expr) {
//     return _paranthesize(expr.operator.lexeme, [expr.right]);
//   }

//   String _paranthesize(String name, Iterable<Expr> exprs) {
//     String result = '($name';

//     for (final expr in exprs) {
//       result = '$result ${expr.accept(this)}';
//     }
//     result = '$result)';

//     return result;
//   }

//   @override
//   String visitVariableExpr(VariableExpr expr) {
//     return expr.name.toString();
//   }
// }
