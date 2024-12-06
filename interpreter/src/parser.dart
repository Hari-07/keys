import 'expr.dart';
import 'keys.dart';
import 'stmt.dart';
import 'token.dart';
import 'token_types.dart';

/// program        → declration* EOF ;
/// declaration    → classDecl
///                | funDecl
///                | varDecl
///                | statement;
/// classDecl      → 'class' IDENTIFIER ('<' IDENTIFIER) * '{' function* '}' ;
/// funDecl        → 'fun' function;
/// function       → IDENTIFIER '(' parameters? ')' block ;
/// parameters     → IDENTIFIER ( ',' IDENTIFIER )* ;
/// varDecl        → 'var' IDENTIFIER ('=' expression)? ';';
/// statement      → exprStmt
///                | forStmt
///                | ifStmt
///                | printStmt
///                | returnStmt
///                | whileStmt
///                | block;
/// ifStmt         → 'if' '(' expression ')' statement
///                  ( 'else' statement )?;
/// block          → '{' declaration '}'
/// exprStmt       → expression ';' ;
/// forStmt        → 'for ' '(' (varDecl| exprStmt | ';')
///                   expression? ';'
///                   expression? ')' statement ;
/// printStmt      → 'print' expression ';' ;
/// whileStmt      → 'while ' '(' expression ')' statement;
/// returnStmt     → 'return' expression? ';' ;
/// expression     → assignment
/// assignment     → ( call '.' )? IDENTIFIER '=' assignment
///                | logic_or;
/// logic_or       → logic_and ( 'or' logic_and)*;
/// logic_and      → equality ( 'and' equality)*;
/// equality       → comparison ( ( '!=' | '==' ) comparison )* ;
/// comparison     → term ( ( '>' | '>=' | '<' | '<=' ) term )* ;
/// term           → factor ( ( '-' | '+' ) factor )* ;
/// factor         → unary ( ( '/' | '*' ) unary )* ;
/// unary          → ( '!' | '-' ) unary | call;
/// call           → primary ( '(' arguments ')' | '.' IDENTIFIER )* ;
/// arguments      → expression (',' expression)* ;
/// primary        → NUMBER | STRING
///                | 'true' | 'false' | 'nil'
///                | '(' expression ')'
///                | IDENTIFIER;
///                | super '.' IDENTIFIER ;

class Parser {
  final List<Token> _tokens;
  int _current = 0;

  Parser(this._tokens);

  List<Stmt> parse() {
    List<Stmt?> statements = [];
    while (!_isAtEnd()) {
      statements.add(_declaration());
    }

    return statements.nonNulls.toList();
  }

  /// Grammar rules

  Stmt? _declaration() {
    try {
      if (_match([TokenType.CLASS])) return _classDeclaration();
      if (_match([TokenType.FUN])) return _function('function');
      if (_match([TokenType.VAR])) return _varDeclaration();

      return _statement();
    } catch (e) {
      _synchronize();
      return null;
    }
  }

  Stmt _statement() {
    if (_match([TokenType.FOR])) return _forStatement();
    if (_match([TokenType.IF])) return _ifStatement();
    if (_match([TokenType.PRINT])) return _printStatement();
    if (_match([TokenType.RETURN])) return _returnStatement();
    if (_match([TokenType.WHILE])) return _whileStatement();
    if (_match([TokenType.LEFT_BRACE])) return _blockStatement();

    return _expressionStatement();
  }

  // Desugaring a for loop into a while loop
  Stmt _forStatement() {
    _consume(TokenType.LEFT_PAREN, "Expect '(' after 'for'.");

    Stmt? initializer;
    if (_match([TokenType.SEMICOLON])) {
      initializer = null;
    } else if (_match([TokenType.VAR])) {
      initializer = _varDeclaration();
    } else {
      initializer = _expressionStatement();
    }

    Expr? condition;
    if (!_check(TokenType.SEMICOLON)) {
      condition = _expression();
    }
    _consume(TokenType.SEMICOLON, "Expect ';' after loop condition.");

    Expr? increment;
    if (!_check(TokenType.RIGHT_PAREN)) {
      increment = _expression();
    }
    _consume(TokenType.RIGHT_PAREN, "Expect ')' after for clause.");

    Stmt body = _statement();

    // Modify body to end with increment
    if (increment != null) {
      body = BlockStmt([
        body,
        ExpressionStmt(increment),
      ]);
    }

    // Condition default to always true
    // condition ??= LiteralExpr(true);
    if (condition != null) body = WhileStmt(condition, body);

    // Again coalesce initializer and while loop
    if (initializer != null) {
      body = BlockStmt([
        initializer,
        body,
      ]);
    }

    return body;
  }

  Stmt _ifStatement() {
    _consume(TokenType.LEFT_PAREN, "Expect '(' after 'if'.");
    Expr condition = _expression();
    _consume(TokenType.RIGHT_PAREN, "Expect ')' after if condition.");

    Stmt thenBranch = _statement();

    Stmt? elseBranch;
    if (_match([TokenType.ELSE])) {
      elseBranch = _statement();
    }

    return IfStmt(condition, thenBranch, elseBranch);
  }

  PrintStmt _printStatement() {
    final value = _expression();
    _consume(TokenType.SEMICOLON, "Expect ';' after value.");
    return PrintStmt(value);
  }

  ReturnStmt _returnStatement() {
    Token keyword = _previous();
    Expr? value;

    if (!_check(TokenType.SEMICOLON)) {
      value = _expression();
    }

    _consume(TokenType.SEMICOLON, "Expect ';' after return value");
    return ReturnStmt(keyword, value);
  }

  Stmt _whileStatement() {
    _consume(TokenType.LEFT_PAREN, "Expect '(' after 'while'.");
    Expr condition = _expression();
    _consume(TokenType.RIGHT_PAREN, "Expect ')' after condition.");

    Stmt body = _statement();

    return WhileStmt(condition, body);
  }

  BlockStmt _blockStatement() {
    List<Stmt?> statements = [];

    while (!_check(TokenType.RIGHT_BRACE) && !_isAtEnd()) {
      statements.add(_declaration());
    }
    _consume(TokenType.RIGHT_BRACE, "Expect '}' after block.");

    return BlockStmt(statements.nonNulls.toList());
  }

  ClassStmt _classDeclaration() {
    Token name = _consume(TokenType.IDENTIFIER, 'Expect class name');

    VariableExpr? superClass;
    if (_match([TokenType.LESS])) {
      _consume(TokenType.IDENTIFIER, 'Expect superclass name.');
      superClass = VariableExpr(_previous());
    }

    _consume(TokenType.LEFT_BRACE, 'Expect { after class name');

    List<FunctionStmt> methods = [];
    while (!_check(TokenType.RIGHT_BRACE) && !_isAtEnd()) {
      methods.add(_function('method'));
    }

    _consume(TokenType.RIGHT_BRACE, 'Expect } after class body');
    return ClassStmt(name, superClass, methods);
  }

  Stmt _varDeclaration() {
    Token name = _consume(TokenType.IDENTIFIER, 'Expect variable name.');
    Expr? initializer;
    // If there's an equality operator
    if (_match([TokenType.EQUAL])) {
      initializer = _expression();
    }

    _consume(TokenType.SEMICOLON, "Expect ';' after variable declaration.");
    return VarStmt(name, initializer);
  }

  FunctionStmt _function(String kind) {
    Token name = _consume(TokenType.IDENTIFIER, 'Expect $kind name.');

    _consume(TokenType.LEFT_PAREN, "Expect '(' after $kind name.");
    List<Token> params = [];
    if (!_check(TokenType.RIGHT_PAREN)) {
      do {
        if (params.length > 255) {
          _error(_peek(), "Can't have more than 255 parameters.");
        }

        params.add(_consume(TokenType.IDENTIFIER, 'Expect parameter name'));
      } while (_match([TokenType.COMMA]));
    }

    _consume(TokenType.RIGHT_PAREN, "Expect ')' after parameters.");

    _consume(TokenType.LEFT_BRACE, "Expect '{' before $kind body.");
    List<Stmt> body = _blockStatement().statements;
    return FunctionStmt(name, params, body);
  }

  Stmt _expressionStatement() {
    final expr = _expression();
    _consume(TokenType.SEMICOLON, "Expect ';' after value.");
    return ExpressionStmt(expr);
  }

  /// Consumes the expression currently being parsed and moves the parser ahead
  Expr _expression() {
    return _assignment();
  }

  Expr _assignment() {
    Expr expr = _or();
    if (_match([TokenType.EQUAL])) {
      Token equals = _previous();
      Expr value = _assignment();

      if (expr is VariableExpr) {
        Token name = expr.name;
        return AssignExpr(name, value);
      } else if (expr is GetExpr) {
        return SetExpr(expr.object, expr.name, value);
      }

      _error(equals, 'Invalid assignment target.');
    }

    return expr;
  }

  Expr _or() {
    Expr expr = _and();

    while (_match([TokenType.OR])) {
      Token operator = _previous();
      Expr right = _and();
      expr = LogicalExpr(expr, operator, right);
    }

    return expr;
  }

  Expr _and() {
    Expr expr = _equality();

    while (_match([TokenType.AND])) {
      Token operator = _previous();
      Expr right = _equality();
      expr = LogicalExpr(expr, operator, right);
    }

    return expr;
  }

  Expr _equality() {
    Expr expr = _comparison();

    while (_match([TokenType.BANG_EQUAL])) {
      Token operator = _previous();
      final right = _comparison();
      expr = BinaryExpr(expr, operator, right);
    }

    return expr;
  }

  Expr _comparison() {
    Expr expr = _term();

    while (_match([
      TokenType.GREATER,
      TokenType.GREATER_EQUAL,
      TokenType.LESS,
      TokenType.LESS_EQUAL
    ])) {
      Token operator = _previous();
      Expr right = _term();
      expr = BinaryExpr(expr, operator, right);
    }

    return expr;
  }

  Expr _term() {
    Expr expr = _factor();

    while (_match([TokenType.MINUS, TokenType.PLUS])) {
      Token operator = _previous();
      Expr right = _factor();
      expr = BinaryExpr(expr, operator, right);
    }

    return expr;
  }

  Expr _factor() {
    Expr expr = _unary();

    while (_match([TokenType.SLASH, TokenType.STAR])) {
      Token operator = _previous();
      Expr right = _unary();
      expr = BinaryExpr(expr, operator, right);
    }

    return expr;
  }

  Expr _unary() {
    if (_match([TokenType.BANG, TokenType.MINUS])) {
      Token operator = _previous();
      Expr right = _unary();
      return UnaryExpr(operator, right);
    }

    return _call();
  }

  Expr _call() {
    Expr expr = _primary();

    while (true) {
      if (_match([TokenType.LEFT_PAREN])) {
        expr = _finishCall(expr);
      } else if (_match([TokenType.DOT])) {
        final name =
            _consume(TokenType.IDENTIFIER, "Expect property name after '.'.");
        expr = GetExpr(expr, name);
      } else {
        break;
      }
    }

    return expr;
  }

  Expr _finishCall(Expr callee) {
    List<Expr> args = [];

    if (!_check(TokenType.RIGHT_PAREN)) {
      do {
        if (args.length > 255) {
          _error(_peek(), 'Cannot have more than 255 arguments.');
        }
        args.add(_expression());
      } while (_match([TokenType.COMMA]));
    }

    Token paren =
        _consume(TokenType.RIGHT_PAREN, "Expect ')' after arguments.");

    return CallExpr(callee, paren, args);
  }

  Expr _primary() {
    if (_match([TokenType.FALSE])) {
      return LiteralExpr(false);
    }

    if (_match([TokenType.TRUE])) {
      return LiteralExpr(true);
    }

    if (_match([TokenType.NIL])) {
      return LiteralExpr(null);
    }

    if (_match([TokenType.SUPER])) {
      final keyword = _previous();
      _consume(TokenType.DOT, "Expect '.' after super.");
      Token method =
          _consume(TokenType.IDENTIFIER, 'Expect superclass method name');
      return SuperExpr(keyword, method);
    }

    if (_match([TokenType.NUMBER, TokenType.STRING])) {
      return LiteralExpr(_previous().literal);
    }

    if (_match([TokenType.THIS])) {
      return ThisExpr(_previous());
    }

    if (_match([TokenType.IDENTIFIER])) {
      return VariableExpr(_previous());
    }

    if (_match([TokenType.LEFT_PAREN])) {
      Expr expr = _expression();
      _consume(TokenType.RIGHT_PAREN, "Expect ')' after expression.");
      return GroupingExpr(expr);
    }

    throw _error(_peek(), 'Expect expression.');
  }

  /// Utility Methods

  /// Checks if the token matches the given type and if so advances to the next
  /// token
  bool _match(List<TokenType> types) {
    for (final type in types) {
      if (_check(type)) {
        _advance();
        return true;
      }
    }

    return false;
  }

  /// Checks if the token currently being parsed is of the given [TokenType]
  bool _check(TokenType type) {
    if (_isAtEnd()) return false;
    return _peek().type == type;
  }

  /// Moves the parser to the next token and returns the current token
  Token _advance() {
    if (!_isAtEnd()) _current++;
    return _previous();
  }

  bool _isAtEnd() {
    return _peek().type == TokenType.EOF;
  }

  /// Returns the token currently being parsed
  Token _peek() {
    return _tokens[_current];
  }

  Token _previous() {
    return _tokens[_current - 1];
  }

  // Error Recovery

  /// Consume the current token if it matches the expected [type]
  /// If it doesn't match returns [message] through error
  Token _consume(TokenType type, String message) {
    if (_check(type)) {
      return _advance();
    }

    throw _error(_peek(), message);
  }

  ParseError _error(Token token, String message) {
    Keys.error(token, message);
    return ParseError();
  }

  void _synchronize() {
    _advance();

    while (!_isAtEnd()) {
      if (_previous().type == TokenType.SEMICOLON) return;

      switch (_peek().type) {
        case TokenType.CLASS:
        case TokenType.FUN:
        case TokenType.VAR:
        case TokenType.FOR:
        case TokenType.IF:
        case TokenType.WHILE:
        case TokenType.PRINT:
        case TokenType.RETURN:
          return;
        default:
      }

      _advance();
    }
  }
}

class ParseError extends Error {}
