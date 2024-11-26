import 'stmt.dart';

abstract class StmtVisitor<R> {
  R visitBlockStmt(BlockStmt stmt);
  R visitExpressionStmt(ExpressionStmt stmt);
  R visitIfStmt(IfStmt stmt);
  R visitPrintStmt(PrintStmt stmt);
  R visitVarStmt(VarStmt stmt);
  R visitWhileStmt(WhileStmt stmt);
}
