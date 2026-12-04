/**
 * HarmonyGraph 词法分析器
 *
 * 将用户输入的数学表达式切分为 Token 序列，并在 Token 层处理隐式乘法：
 *   2x      -> 2 * x
 *   2(x+1)  -> 2 * (x+1)
 *   (x)(x)  -> (x) * (x)
 *   sin(x)  -> 函数调用，不插入乘号
 */

export enum TokenKind {
  NUMBER = 0,
  IDENT = 1,
  OPERATOR = 2,
  LPAREN = 3,
  RPAREN = 4,
  COMMA = 5,
  EOF = 6
}

export class ExprError extends Error {
  position: number = 0

  constructor(message: string, position: number) {
    super(message)
    this.name = 'ExprError'
    this.position = position
  }
}

export class Token {
  kind: TokenKind = TokenKind.EOF
  text: string = ''
  value: number = 0
  pos: number = 0

  constructor(kind: TokenKind, text: string, value: number, pos: number) {
    this.kind = kind
    this.text = text
    this.value = value
    this.pos = pos
  }

  isOperator(op: string): boolean {
    return this.kind === TokenKind.OPERATOR && this.text === op
  }

  isIdent(name: string): boolean {
    return this.kind === TokenKind.IDENT && this.text === name
  }
}

export const FUNCTION_NAMES: string[] = [
  'sin', 'cos', 'tan',
  'asin', 'acos', 'atan',
  'ln', 'log', 'sqrt', 'abs', 'exp'
]

export const CONSTANT_NAMES: string[] = ['pi', 'π', 'e', 'tau']

class Scanner {
  private source: string = ''
  private index: number = 0
  private tokens: Token[] = []

  constructor(source: string) {
    this.source = source
  }

  scan(): Token[] {
    this.index = 0
    this.tokens = []
    while (this.index < this.source.length) {
      const ch = this.source.charAt(this.index)
      if (ch === ' ' || ch === '\t' || ch === '\n' || ch === '\r') {
        this.index++
        continue
      }
      if (this.isDigit(ch) || (ch === '.' && this.isDigit(this.peekAt(this.index + 1)))) {
        this.tokens.push(this.readNumber())
        continue
      }
      if (this.isIdentStart(ch)) {
        this.tokens.push(this.readIdentifier())
        continue
      }
      this.tokens.push(this.readSymbol(ch))
    }
    this.tokens.push(new Token(TokenKind.EOF, '', 0, this.source.length))
    return this.tokens
  }

  private peekAt(index: number): string {
    if (index < 0 || index >= this.source.length) {
      return ''
    }
    return this.source.charAt(index)
  }

  private isDigit(ch: string): boolean {
    return ch.length === 1 && ch >= '0' && ch <= '9'
  }

  private isIdentStart(ch: string): boolean {
    if (ch.length !== 1) {
      return false
    }
    if (ch >= 'a' && ch <= 'z') {
      return true
    }
    if (ch >= 'A' && ch <= 'Z') {
      return true
    }
    if (ch === '_' || ch === 'π' || ch === 'Π' || ch === 'θ' || ch === 'Θ' || ch === 'τ') {
      return true
    }
    return false
  }

  private isIdentPart(ch: string): boolean {
    return this.isIdentStart(ch) || this.isDigit(ch)
  }

  private readNumber(): Token {
    const start = this.index
    let hasDigit = false
    while (this.index < this.source.length && this.isDigit(this.source.charAt(this.index))) {
      this.index++
      hasDigit = true
    }
    if (this.index < this.source.length && this.source.charAt(this.index) === '.') {
      this.index++
      while (this.index < this.source.length && this.isDigit(this.source.charAt(this.index))) {
        this.index++
        hasDigit = true
      }
    }
    if (!hasDigit) {
      throw new ExprError('数字格式不正确', start)
    }
    if (this.index < this.source.length) {
      const expChar = this.source.charAt(this.index)
      if (expChar === 'e' || expChar === 'E') {
        let look = this.index + 1
        if (look < this.source.length) {
          const sign = this.source.charAt(look)
          if (sign === '+' || sign === '-') {
            look++
          }
        }
        if (look < this.source.length && this.isDigit(this.source.charAt(look))) {
          this.index = look
          while (this.index < this.source.length && this.isDigit(this.source.charAt(this.index))) {
            this.index++
          }
        }
      }
    }
    const text = this.source.substring(start, this.index)
    const value = Number.parseFloat(text)
    if (!Number.isFinite(value)) {
      throw new ExprError('无法识别的数字：' + text, start)
    }
    return new Token(TokenKind.NUMBER, text, value, start)
  }

  private readIdentifier(): Token {
    const start = this.index
    this.index++
    while (this.index < this.source.length && this.isIdentPart(this.source.charAt(this.index))) {
      this.index++
    }
    const text = this.source.substring(start, this.index)
    return new Token(TokenKind.IDENT, text, 0, start)
  }

  private readSymbol(ch: string): Token {
    const start = this.index
    this.index++
    if (ch === '(') {
      return new Token(TokenKind.LPAREN, ch, 0, start)
    }
    if (ch === ')') {
      return new Token(TokenKind.RPAREN, ch, 0, start)
    }
    if (ch === ',' || ch === '，') {
      return new Token(TokenKind.COMMA, ',', 0, start)
    }
    if (ch === '×' || ch === '·') {
      return new Token(TokenKind.OPERATOR, '*', 0, start)
    }
    if (ch === '÷') {
      return new Token(TokenKind.OPERATOR, '/', 0, start)
    }
    if (ch === '−' || ch === '–') {
      return new Token(TokenKind.OPERATOR, '-', 0, start)
    }
    if (ch === '*') {
      if (this.peekAt(this.index) === '*') {
        this.index++
        return new Token(TokenKind.OPERATOR, '^', 0, start)
      }
      return new Token(TokenKind.OPERATOR, '*', 0, start)
    }
    if (ch === '+' || ch === '-' || ch === '/' || ch === '^') {
      return new Token(TokenKind.OPERATOR, ch, 0, start)
    }
    throw new ExprError('无法识别的字符「' + ch + '」', start)
  }
}

export class Tokenizer {
  static tokenize(source: string): Token[] {
    const scanner = new Scanner(Tokenizer.normalizeInput(source))
    const raw = scanner.scan()
    return Tokenizer.injectImplicitMultiplication(raw)
  }

  /**
   * 支持直接输入上标数字，例如 x² -> x^2、x³ -> x^3。
   */
  private static normalizeInput(source: string): string {
    let result = ''
    for (let i = 0; i < source.length; i++) {
      const ch = source.charAt(i)
      if (ch === '²') {
        result += '^2'
      } else if (ch === '³') {
        result += '^3'
      } else {
        result += ch
      }
    }
    return result
  }

  private static injectImplicitMultiplication(tokens: Token[]): Token[] {
    const result: Token[] = []
    for (let i = 0; i < tokens.length; i++) {
      const current = tokens[i]
      if (i > 0) {
        const previous = tokens[i - 1]
        if (Tokenizer.needsMultiplication(previous, current)) {
          result.push(new Token(TokenKind.OPERATOR, '*', 0, current.pos))
        }
      }
      result.push(current)
    }
    return result
  }

  private static needsMultiplication(previous: Token, current: Token): boolean {
    const previousEndsValue: boolean =
      previous.kind === TokenKind.NUMBER ||
      previous.kind === TokenKind.IDENT ||
      previous.kind === TokenKind.RPAREN
    const currentStartsValue: boolean =
      current.kind === TokenKind.NUMBER ||
      current.kind === TokenKind.IDENT ||
      current.kind === TokenKind.LPAREN
    if (!previousEndsValue || !currentStartsValue) {
      return false
    }
    if (current.kind === TokenKind.LPAREN) {
      // 函数名后跟括号是函数调用，不能插入乘号
      if (previous.kind === TokenKind.IDENT && FUNCTION_NAMES.indexOf(previous.text) >= 0) {
        return false
      }
      return true
    }
    // 数字与标识符、标识符与标识符、右括号与后续值之间均为隐式乘法
    return true
  }
}
