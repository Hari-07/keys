import 'stmt.dart';

abstract class StmtVisitor<R> {
  R visitExpressionStmt(ExpressionStmt stmt);
  R visitPrintStmt(PrintStmt stmt);
}
