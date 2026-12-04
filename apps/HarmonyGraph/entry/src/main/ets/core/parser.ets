/**
 * HarmonyGraph 递归下降表达式解析器
 *
 * 文法（优先级从低到高）：
 *   expression := term (('+' | '-') term)*
 *   term       := unary (('*' | '/') unary)*
 *   unary      := ('-' | '+') unary | power
 *   power      := atom ('^' unary)?            // 右结合
 *   atom       := NUMBER | CONSTANT | VARIABLE
 *               | IDENT '(' expression ')'      // 内置函数
 *               | '(' expression ')'
 *
 * 隐式乘法在 tokenizer 层完成，因此 term 中只需要处理显式乘除。
 */

import { ExprError, FUNCTION_NAMES, Token, TokenKind, Tokenizer } from './tokenizer'

export enum NodeKind {
  NUMBER = 0,
  CONSTANT = 1,
  VARIABLE = 2,
  UNARY = 3,
  BINARY = 4,
  CALL = 5
}

export class AstNode {
  kind: NodeKind = NodeKind.NUMBER
  value: number = 0
  name: string = ''
  op: string = ''
  left: AstNode | null = null
  right: AstNode | null = null
  args: AstNode[] = []
  position: number = 0

  constructor(kind: NodeKind, position: number) {
    this.kind = kind
    this.position = position
  }

  static number(value: number, position: number): AstNode {
    const node = new AstNode(NodeKind.NUMBER, position)
    node.value = value
    return node
  }

  static constant(name: string, position: number): AstNode {
    const node = new AstNode(NodeKind.CONSTANT, position)
    node.name = name
    return node
  }

  static variable(name: string, position: number): AstNode {
    const node = new AstNode(NodeKind.VARIABLE, position)
    node.name = name
    return node
  }

  static unary(op: string, operand: AstNode, position: number): AstNode {
    const node = new AstNode(NodeKind.UNARY, position)
    node.op = op
    node.left = operand
    return node
  }

  static binary(op: string, left: AstNode, right: AstNode, position: number): AstNode {
    const node = new AstNode(NodeKind.BINARY, position)
    node.op = op
    node.left = left
    node.right = right
    return node
  }

  static callNode(name: string, args: AstNode[], position: number): AstNode {
    const node = new AstNode(NodeKind.CALL, position)
    node.name = name
    node.args = args
    return node
  }
}

class Parser {
  private tokens: Token[] = []
  private index: number = 0
  private variables: string[] = []

  constructor(tokens: Token[], variables: string[]) {
    this.tokens = tokens
    this.variables = variables
  }

  parse(): AstNode {
    if (this.peek().kind === TokenKind.EOF) {
      throw new ExprError('表达式不能为空', 0)
    }
    const node = this.parseExpression()
    const tail = this.peek()
    if (tail.kind !== TokenKind.EOF) {
      throw new ExprError('表达式在「' + tail.text + '」处存在多余内容', tail.pos)
    }
    return node
  }

  private peek(): Token {
    return this.tokens[this.index]
  }

  private advance(): Token {
    const token = this.tokens[this.index]
    if (this.index < this.tokens.length - 1) {
      this.index++
    }
    return token
  }

  private parseExpression(): AstNode {
    let node = this.parseTerm()
    while (true) {
      const token = this.peek()
      if (token.isOperator('+') || token.isOperator('-')) {
        this.advance()
        const right = this.parseTerm()
        node = AstNode.binary(token.text, node, right, token.pos)
      } else {
        break
      }
    }
    return node
  }

  private parseTerm(): AstNode {
    let node = this.parseUnary()
    while (true) {
      const token = this.peek()
      if (token.isOperator('*') || token.isOperator('/')) {
        this.advance()
        const right = this.parseUnary()
        node = AstNode.binary(token.text, node, right, token.pos)
      } else {
        break
      }
    }
    return node
  }

  private parseUnary(): AstNode {
    const token = this.peek()
    if (token.isOperator('-') || token.isOperator('+')) {
      this.advance()
      const operand = this.parseUnary()
      return AstNode.unary(token.text, operand, token.pos)
    }
    return this.parsePower()
  }

  private parsePower(): AstNode {
    const base = this.parseAtom()
    if (this.peek().isOperator('^')) {
      const opToken = this.advance()
      const exponent = this.parseUnary()
      return AstNode.binary('^', base, exponent, opToken.pos)
    }
    return base
  }

  private parseAtom(): AstNode {
    const token = this.peek()
    if (token.kind === TokenKind.NUMBER) {
      this.advance()
      return AstNode.number(token.value, token.pos)
    }
    if (token.kind === TokenKind.LPAREN) {
      this.advance()
      const inner = this.parseExpression()
      if (this.peek().kind !== TokenKind.RPAREN) {
        throw new ExprError('缺少右括号「)」', this.peek().pos)
      }
      this.advance()
      return inner
    }
    if (token.kind === TokenKind.IDENT) {
      return this.parseIdentifier(token)
    }
    if (token.kind === TokenKind.EOF) {
      throw new ExprError('表达式不完整，末尾缺少操作数', token.pos)
    }
    throw new ExprError('此处不应出现「' + token.text + '」', token.pos)
  }

  private parseIdentifier(token: Token): AstNode {
    this.advance()
    const name = token.text
    if (this.peek().kind === TokenKind.LPAREN) {
      if (FUNCTION_NAMES.indexOf(name) < 0) {
        throw new ExprError('未知函数「' + name + '」', token.pos)
      }
      this.advance()
      const args: AstNode[] = []
      if (this.peek().kind === TokenKind.RPAREN) {
        throw new ExprError('函数 ' + name + ' 需要 1 个参数', token.pos)
      }
      args.push(this.parseExpression())
      while (this.peek().kind === TokenKind.COMMA) {
        this.advance()
        args.push(this.parseExpression())
      }
      if (this.peek().kind !== TokenKind.RPAREN) {
        throw new ExprError('函数调用缺少右括号「)」', this.peek().pos)
      }
      this.advance()
      if (args.length !== 1) {
        throw new ExprError('函数 ' + name + ' 只支持 1 个参数', token.pos)
      }
      return AstNode.callNode(name, args, token.pos)
    }
    const normalized = this.normalizeConstant(name)
    if (normalized.length > 0) {
      return AstNode.constant(normalized, token.pos)
    }
    if (this.variables.indexOf(name) >= 0) {
      return AstNode.variable(name, token.pos)
    }
    if (name === 'theta') {
      throw new ExprError('当前模式不支持变量 theta，请使用 θ', token.pos)
    }
    if (name === 'x' || name === 't') {
      throw new ExprError('当前模式不支持变量 ' + name, token.pos)
    }
    throw new ExprError('未知标识符「' + name + '」', token.pos)
  }

  private normalizeConstant(name: string): string {
    if (name === 'π' || name === 'pi') {
      return 'pi'
    }
    if (name === 'Π' || name === 'PI' || name === 'Pi') {
      return 'pi'
    }
    if (name === 'e' || name === 'E') {
      return 'e'
    }
    if (name === 'tau' || name === 'τ') {
      return 'tau'
    }
    return ''
  }
}

const COMPILED_CACHE: Map<string, AstNode> = new Map<string, AstNode>()
const MAX_CACHE_SIZE: number = 256

export class ExpressionCompiler {
  /**
   * 编译表达式并校验变量集合。
   * @param source 用户输入的表达式
   * @param variables 允许的变量名，例如 ['x'] / ['theta', 'θ'] / ['t']
   */
  static compile(source: string, variables: string[]): AstNode {
    const trimmed = source.trim()
    if (trimmed.length === 0) {
      throw new ExprError('表达式不能为空', 0)
    }
    const cacheKey = variables.join(',') + '::' + trimmed
    const cached = COMPILED_CACHE.get(cacheKey)
    if (cached !== undefined) {
      return cached
    }
    const tokens = Tokenizer.tokenize(trimmed)
    const parser = new Parser(tokens, variables)
    const ast = parser.parse()
    if (COMPILED_CACHE.size >= MAX_CACHE_SIZE) {
      COMPILED_CACHE.clear()
    }
    COMPILED_CACHE.set(cacheKey, ast)
    return ast
  }

  static compileCartesian(source: string): AstNode {
    return ExpressionCompiler.compile(source, ['x'])
  }

  static compilePolar(source: string): AstNode {
    return ExpressionCompiler.compile(source, ['theta', 'θ'])
  }

  static compileParametric(source: string): AstNode {
    return ExpressionCompiler.compile(source, ['t'])
  }

  /**
   * 根据函数类型选择变量集合。
   * @param type 'cartesian' | 'polar' | 'parametric'
   */
  static compileForType(source: string, type: string): AstNode {
    if (type === 'polar') {
      return ExpressionCompiler.compilePolar(source)
    }
    if (type === 'parametric') {
      return ExpressionCompiler.compileParametric(source)
    }
    return ExpressionCompiler.compileCartesian(source)
  }

  static clearCache(): void {
    COMPILED_CACHE.clear()
  }

  static cacheSize(): number {
    return COMPILED_CACHE.size
  }
}
