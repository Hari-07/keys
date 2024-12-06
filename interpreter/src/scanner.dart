import 'keys.dart';
import 'reserved_words.dart';
import 'token.dart';
import 'token_types.dart';

class Scanner {
  final String source;
  final List<Token> tokens = [];

  int _start = 0;
  int _current = 0;
  int _line = 1;

  Scanner(this.source);

  /// The public face of our scanner
  /// Invoke this to start scanning through the file
  List<Token> scanTokens() {
    while (!_isAtEnd) {
      // We are at the beginning of the next lexeme.
      _start = _current;
      _scanToken();
    }

    tokens.add(Token(TokenType.EOF, '', null, _line));
    return tokens;
  }

  bool get _isAtEnd => _current >= source.length;

  /// Iterates through each character of the file and converts them
  /// into corresponding tokens
  void _scanToken() {
    final char = _advance();

    switch (char) {
      // Single character tokens
      case '(':
        _addToken(TokenType.LEFT_PAREN);
      case ')':
        _addToken(TokenType.RIGHT_PAREN);
      case '{':
        _addToken(TokenType.LEFT_BRACE);
      case '}':
        _addToken(TokenType.RIGHT_BRACE);
      case ',':
        _addToken(TokenType.COMMA);
      case '.':
        _addToken(TokenType.DOT);
      case '-':
        _addToken(TokenType.MINUS);
      case '+':
        _addToken(TokenType.PLUS);
      case ';':
        _addToken(TokenType.SEMICOLON);
      case '*':
        _addToken(TokenType.STAR);

      // Multi-character tokens
      case '!':
        _addToken(_match('=') ? TokenType.BANG_EQUAL : TokenType.BANG);
      case '=':
        _addToken(_match('=') ? TokenType.EQUAL_EQUAL : TokenType.EQUAL);
      case '<':
        _addToken(_match('=') ? TokenType.LESS_EQUAL : TokenType.LESS);
      case '>':
        _addToken(_match('=') ? TokenType.GREATER_EQUAL : TokenType.GREATER);
      case '/':
        if (_match('/')) {
          while (_peek() != '\n' && !_isAtEnd) {
            _advance();
          }
        } else {
          _addToken(TokenType.SLASH);
        }

      // Ignoring whitespaces
      case ' ':
      case '\r':
      case '\t':
        break;

      // Handle newlines
      case '\n':
        _line++;

      // Literals
      case '"':
        _handleStringLiteral();
      default:
        if (_isDigit(char)) {
          _handleNumberLiteral();
        } else if (_isAlpha(char)) {
          _handleIdentifier();
        } else {
          Keys.simplerError(_line, 'Unexpected character');
        }
    }
  }

  /// Consumes the next character if it matches [expected]
  bool _match(String expected) {
    if (_isAtEnd) return false;
    if (source[_current] != expected) return false;

    _current++;
    return true;
  }

  /// Return the character currently being scanned and
  /// moves the scanner one position ahead
  String _advance() {
    return source[_current++];
  }

  /// Adds [type] to the end of [tokens]
  void _addToken(TokenType type) {
    _addTokenWithLiteral(type, null);
  }

  /// Adds [type] to the end of [tokens] along with a literal
  void _addTokenWithLiteral(TokenType type, Object? literal) {
    String text = source.substring(_start, _current);
    tokens.add(Token(type, text, literal, _line));
  }

  /// Looks ahead through the file without advancing the scanner
  String? _peek() {
    if (_isAtEnd) return null;
    return source[_current];
  }

  // Looks at the next character in the file without advancing the scanner
  String? _peekNext() {
    if (_current + 1 >= source.length) return null;
    return source[_current + 1];
  }

  static bool _isDigit(String? char) {
    if (char == null) return false;

    return char.codeUnitAt(0) >= '0'.codeUnitAt(0) &&
        char.codeUnitAt(0) <= '9'.codeUnitAt(0);
  }

  static bool _isAlpha(String? char) {
    if (char == null) return false;

    final isLowerCaseAlpha = char.codeUnitAt(0) >= 'a'.codeUnitAt(0) &&
        char.codeUnitAt(0) <= 'z'.codeUnitAt(0);

    final isUpperCaseAlpha = char.codeUnitAt(0) >= 'A'.codeUnitAt(0) &&
        char.codeUnitAt(0) <= 'Z'.codeUnitAt(0);

    final isHyphen = char == '_';

    return isLowerCaseAlpha || isUpperCaseAlpha || isHyphen;
  }

  static bool _isAlphaNumeric(String? char) {
    return _isAlpha(char) || _isDigit(char);
  }

  void _handleStringLiteral() {
    // Look-ahead till the end quote or EOF
    // TODO: Avoid double checking peek here
    while (_peek() != '"' && !_isAtEnd) {
      if (_peek() == '\n') _line++;
      _advance();
    }

    if (_isAtEnd) {
      // Keys.error(0, 'Unterminated string.');
      return;
    }

    // The closing "
    _advance();

    // Trim the surrounding quotes.
    String value = source.substring(_start + 1, _current - 1);
    _addTokenWithLiteral(TokenType.STRING, value);
  }

  void _handleNumberLiteral() {
    // Move the scanner to the end of the continuous stream of digits
    while (_isDigit(_peek())) {
      _advance();
    }

    // Consume the decimal point if followed by a digit
    if (_peek() == '.' && _isDigit(_peekNext())) {
      _advance();
    }

    // Consume the digits in the fractional part
    while (_isDigit(_peek())) {
      _advance();
    }

    _addTokenWithLiteral(
        TokenType.NUMBER, num.parse(source.substring(_start, _current)));
  }

  void _handleIdentifier() {
    while (_isAlphaNumeric(_peek())) {
      _advance();
    }

    String text = source.substring(_start, _current);

    // If idenitifier is a reserved keyword fetch type, else its [IDENTIFIER]
    final TokenType type =
        ReservedWords.reservedWordMapping[text] ?? TokenType.IDENTIFIER;

    _addToken(type);
  }
}
