/**
 * 函数条目数据模型
 * 与 RDB 表 functions 的字段一一对应。
 */

export class FunctionType {
  static readonly CARTESIAN: string = 'cartesian'
  static readonly POLAR: string = 'polar'
  static readonly PARAMETRIC: string = 'parametric'
}

export class FunctionItem {
  id: string = ''
  expr: string = ''
  name: string = ''
  color: string = '#5B9DFF'
  enabled: boolean = true
  type: string = FunctionType.CARTESIAN
  paramExpr: string = ''
  sort: number = 0

  constructor(id: string = '', expr: string = '', name: string = '', color: string = '#5B9DFF',
              enabled: boolean = true, type: string = FunctionType.CARTESIAN,
              paramExpr: string = '', sort: number = 0) {
    this.id = id
    this.expr = expr
    this.name = name
    this.color = color
    this.enabled = enabled
    this.type = type
    this.paramExpr = paramExpr
    this.sort = sort
  }

  static create(expr: string, name: string, color: string, type: string,
                paramExpr: string, sort: number): FunctionItem {
    return new FunctionItem(FunctionItem.newId(), expr, name, color, true, type, paramExpr, sort)
  }

  static newId(): string {
    const stamp = Date.now().toString(36)
    const random = Math.floor(Math.random() * 1000000).toString(36)
    return 'f_' + stamp + '_' + random
  }

  clone(): FunctionItem {
    return new FunctionItem(this.id, this.expr, this.name, this.color, this.enabled,
      this.type, this.paramExpr, this.sort)
  }

  variableName(): string {
    if (this.type === FunctionType.POLAR) {
      return 'θ'
    }
    if (this.type === FunctionType.PARAMETRIC) {
      return 't'
    }
    return 'x'
  }

  typeLabel(): string {
    if (this.type === FunctionType.POLAR) {
      return '极坐标'
    }
    if (this.type === FunctionType.PARAMETRIC) {
      return '参数方程'
    }
    return '直角坐标'
  }

  /**
   * 生成列表展示用的单行表达式。
   */
  displayExpression(): string {
    if (this.type === FunctionType.POLAR) {
      return 'r = ' + this.expr
    }
    if (this.type === FunctionType.PARAMETRIC) {
      return 'x = ' + this.expr + '，y = ' + this.paramExpr
    }
    return 'y = ' + this.expr
  }

  isValidShape(): boolean {
    if (this.expr.trim().length === 0) {
      return false
    }
    if (this.type === FunctionType.PARAMETRIC && this.paramExpr.trim().length === 0) {
      return false
    }
    return true
  }
}
