import 'dart:io';

void main(List<String> args) {
  if (args.length != 1) {
    print('Usage: generate_ast <OUTPUT DIR>');
    exit(64);
  }

  String outputDir = args[0];

  _defineAst(
    outputDir,
    'Expr',
    [
      'Assign: Token name, Expr value',
      'Binary : Expr left, Token operator, Expr right',
      'Call   : Expr callee, Token paren, List<Expr> arguments',
      'Get  : Expr object, Token name',
      'Grouping: Expr expression',
      'Literal : Object? value',
      'Logical : Expr left, Token operator, Expr right',
      'Set     : Expr object, Token name, Expr value',
      'Super   : Token keyword, Token method',
      'This    : Token keyword',
      'Unary : Token operator, Expr right',
      'Variable: Token name',
    ],
    additionalImportFiles: ['token'],
  );

  _defineAst(
    outputDir,
    'Stmt',
    [
      'Block      : List<Stmt> statements',
      'Class      :Token name, VariableExpr? superClass, List<FunctionStmt> methods',
      'Expression : Expr expression',
      'Function   : Token name, List<Token> params, List<Stmt> body',
      'If         : Expr condition, Stmt thenBranch, Stmt? elseBranch',
      'Print      : Expr expression',
      'Return     : Token keyword, Expr? value',
      'Var        : Token name, Expr? initializer',
      'While      : Expr condition, Stmt body',
    ],
    additionalImportFiles: ['token', 'expr'],
  );
}

void _defineAst(
  String outputDir,
  String baseClassName,
  List<String> types, {
  List<String> additionalImportFiles = const [],
}) async {
  String astPath = '$outputDir/${baseClassName.toLowerCase()}.dart';
  String visitorPath = '$outputDir/${baseClassName.toLowerCase()}_visitor.dart';

  final astFile = File(astPath).openWrite();
  final visitorFile = File(visitorPath).openWrite();

  _defineVisitor(visitorFile, baseClassName, types);
  _defineASTClass(astFile, baseClassName, types, additionalImportFiles);

  await astFile.close();
  await visitorFile.close();
}

void _defineVisitor(
  IOSink outputFile,
  String baseClassName,
  List<String> types,
) {
  outputFile.writeln("import '${baseClassName.toLowerCase()}.dart';");
  outputFile.writeln();
  outputFile.writeln('abstract class ${baseClassName}Visitor<R> {');

  for (final type in types) {
    final className = type.split(':')[0].trim();
    outputFile.writeln(
      '  R visit$className$baseClassName($className$baseClassName ${baseClassName.toLowerCase()});',
    );
  }

  outputFile.writeln('}');
}

void _defineASTClass(
  IOSink outputFile,
  String baseClassName,
  List<String> types,
  List<String> additionalImportFiles,
) {
  for (final import in additionalImportFiles) {
    outputFile.writeln("import '$import.dart';");
  }
  outputFile.writeln("import '${baseClassName.toLowerCase()}_visitor.dart';");
  outputFile.writeln();

  _defineAbstractClass(outputFile, baseClassName);

  outputFile.writeln();

  for (final type in types) {
    final typeSplit = type.split(':');
    final className = typeSplit[0].trim();
    final fields = typeSplit[1].trim();

    _defineType(outputFile, baseClassName, className, fields);
    outputFile.writeln();
  }
}

void _defineAbstractClass(IOSink outputFile, String baseClassName) {
  outputFile.writeln('abstract class $baseClassName {');
  outputFile.writeln('  R accept<R>(${baseClassName}Visitor<R> visitor);');
  outputFile.writeln('}');
}

void _defineType(IOSink outputFile, String baseClassName, String className,
    String fieldList) {
  final modifiedClassName = '$className$baseClassName';

  outputFile.writeln('class $modifiedClassName extends $baseClassName {');

  final fields = fieldList.split(', ');

  for (final field in fields) {
    outputFile.writeln('  final ${field.trim()};');
  }
  outputFile.writeln();
  outputFile.writeln('  $modifiedClassName(');
  for (final field in fields) {
    final name = field.split(' ')[1];
    outputFile.writeln('    this.$name,');
  }
  outputFile.writeln('  );');
  outputFile.writeln();

  outputFile.writeln('  @override');
  outputFile.writeln('  R accept<R>(${baseClassName}Visitor<R> visitor) {');
  outputFile.writeln('    return visitor.visit$className$baseClassName(this);');
  outputFile.writeln('  }');

  outputFile.writeln('}');
}
