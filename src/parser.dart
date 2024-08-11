import 'expr.dart';
import 'keys.dart';
import 'token.dart';
import 'token_types.dart';

/// expression     → equality ;
/// equality       → comparison ( ( "!=" | "==" ) comparison )* ;
/// comparison     → term ( ( ">" | ">=" | "<" | "<=" ) term )* ;
/// term           → factor ( ( "-" | "+" ) factor )* ;
/// factor         → unary ( ( "/" | "*" ) unary )* ;
/// unary          → ( "!" | "-" ) unary
///                | primary ;
/// primary        → NUMBER | STRING | "true" | "false" | "nil"
///                | "(" expression ")" ;

class Parser {
  final List<Token> _tokens;
  int _current = 0;

  Parser(this._tokens);

  Expr? parse() {
    try {
      return _expression();
    } on ParseError catch (error) {
      return null;
    }
  }

  /// Grammar rules

  Expr _expression() {
    return _equality();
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

    return _primary();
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

    if (_match([TokenType.NUMBER, TokenType.STRING])) {
      return LiteralExpr(_previous().literal);
    }

    if (_match([TokenType.LEFT_PAREN])) {
      Expr expr = _expression();
      _consume(TokenType.RIGHT_PAREN, "Expect ')' after expression.");
      return GroupingExpr(expr);
    }

    throw _error(_peek(), 'Expect expression.');
  }

  /// Utility Methods

  bool _match(List<TokenType> types) {
    for (final type in types) {
      if (_check(type)) {
        _advance();
        return true;
      }
    }

    return false;
  }

  bool _check(TokenType type) {
    if (_isAtEnd()) return false;
    return _peek().type == type;
  }

  Token _advance() {
    if (!_isAtEnd()) _current++;
    return _previous();
  }

  bool _isAtEnd() {
    return _peek().type == TokenType.EOF;
  }

  Token _peek() {
    return _tokens[_current];
  }

  Token _previous() {
    return _tokens[_current - 1];
  }

  // Error Recovery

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
}

class ParseError extends Error {}
