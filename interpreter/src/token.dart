import 'token_types.dart';

class Token {
  final TokenType type;
  final String lexeme;
  final Object? literal;
  final int line;

  Token(this.type, this.lexeme, this.literal, this.line);

  @override
  toString() {
    return '$type $lexeme $literal';
  }
}
