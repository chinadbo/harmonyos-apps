/**
 * HarmonyGraph AST 求值器
 *
 * 支持的内置函数：sin cos tan asin acos atan ln log sqrt abs exp
 * 其中 log 以 10 为底，ln 为自然对数。
 * 常量：pi / π、e、tau。
 *
 * 角度模式：
 *   - 弧度模式下三角函数直接使用弧度；
 *   - 角度模式下 sin/cos/tan 的入参按角度解释，asin/acos/atan 的返回值按角度输出。
 */

import { AstNode, NodeKind } from './parser'
import { ExprError } from './tokenizer'

export class AngleModes {
  static readonly RADIAN: string = 'rad'
  static readonly DEGREE: string = 'deg'
}

export class EvalEnv {
  variables: Map<string, number> = new Map<string, number>()
  angleMode: string = AngleModes.RADIAN

  constructor(angleMode: string) {
    this.angleMode = angleMode
  }

  setVariable(name: string, value: number): void {
    this.variables.set(name, value)
  }
}

export function toRadians(value: number, angleMode: string): number {
  if (angleMode === AngleModes.DEGREE) {
    return value * Math.PI / 180
  }
  return value
}

export function toDegrees(value: number, angleMode: string): number {
  if (angleMode === AngleModes.DEGREE) {
    return value * 180 / Math.PI
  }
  return value
}

export class Evaluator {
  static evaluate(node: AstNode, env: EvalEnv): number {
    switch (node.kind) {
      case NodeKind.NUMBER:
        return node.value
      case NodeKind.CONSTANT:
        return Evaluator.constantValue(node.name)
      case NodeKind.VARIABLE:
        return Evaluator.variableValue(node, env)
      case NodeKind.UNARY:
        return Evaluator.unaryValue(node, env)
      case NodeKind.BINARY:
        return Evaluator.binaryValue(node, env)
      case NodeKind.CALL:
        return Evaluator.callValue(node, env)
      default:
        throw new ExprError('无法求值的节点类型', node.position)
    }
  }

  /**
   * 便捷方法：以单个变量求值（用于绘图 / 数值分析）。
   * 注意：高频采样时请复用 EvalEnv，避免重复分配 Map。
   */
  static evaluateWith(node: AstNode, variableName: string, value: number, angleMode: string): number {
    const env = new EvalEnv(angleMode)
    env.setVariable(variableName, value)
    return Evaluator.evaluate(node, env)
  }

  private static constantValue(name: string): number {
    if (name === 'pi') {
      return Math.PI
    }
    if (name === 'e') {
      return Math.E
    }
    if (name === 'tau') {
      return Math.PI * 2
    }
    throw new ExprError('未知常量「' + name + '」', 0)
  }

  private static variableValue(node: AstNode, env: EvalEnv): number {
    const value = env.variables.get(node.name)
    if (value === undefined) {
      throw new ExprError('变量「' + node.name + '」没有赋值', node.position)
    }
    return value
  }

  private static unaryValue(node: AstNode, env: EvalEnv): number {
    if (node.left === null) {
      throw new ExprError('一元运算缺少操作数', node.position)
    }
    const value = Evaluator.evaluate(node.left, env)
    if (node.op === '-') {
      return -value
    }
    if (node.op === '+') {
      return value
    }
    throw new ExprError('未知一元运算符「' + node.op + '」', node.position)
  }

  private static binaryValue(node: AstNode, env: EvalEnv): number {
    if (node.left === null || node.right === null) {
      throw new ExprError('二元运算缺少操作数', node.position)
    }
    const left = Evaluator.evaluate(node.left, env)
    const right = Evaluator.evaluate(node.right, env)
    if (node.op === '+') {
      return left + right
    }
    if (node.op === '-') {
      return left - right
    }
    if (node.op === '*') {
      return left * right
    }
    if (node.op === '/') {
      // 0 除返回 Infinity / NaN，由绘图层负责断笔
      return left / right
    }
    if (node.op === '^') {
      return Math.pow(left, right)
    }
    throw new ExprError('未知二元运算符「' + node.op + '」', node.position)
  }

  private static callValue(node: AstNode, env: EvalEnv): number {
    if (node.args.length !== 1) {
      throw new ExprError('函数 ' + node.name + ' 需要 1 个参数', node.position)
    }
    const argument = Evaluator.evaluate(node.args[0], env)
    return Evaluator.applyFunction(node.name, argument, env.angleMode, node.position)
  }

  static applyFunction(name: string, x: number, angleMode: string, position: number): number {
    switch (name) {
      case 'sin':
        return Math.sin(toRadians(x, angleMode))
      case 'cos':
        return Math.cos(toRadians(x, angleMode))
      case 'tan':
        return Math.tan(toRadians(x, angleMode))
      case 'asin':
        return toDegrees(Math.asin(x), angleMode)
      case 'acos':
        return toDegrees(Math.acos(x), angleMode)
      case 'atan':
        return toDegrees(Math.atan(x), angleMode)
      case 'ln':
        return x > 0 ? Math.log(x) : NaN
      case 'log':
        return x > 0 ? Math.log(x) / Math.LN10 : NaN
      case 'sqrt':
        return x >= 0 ? Math.sqrt(x) : NaN
      case 'abs':
        return Math.abs(x)
      case 'exp':
        return Math.exp(x)
      default:
        throw new ExprError('未知函数「' + name + '」', position)
    }
  }
}
