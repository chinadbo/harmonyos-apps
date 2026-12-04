/**
 * 预设函数模板与配色
 */

import { FunctionItem, FunctionType } from './FunctionItem'

export class PresetTemplate {
  label: string = ''
  name: string = ''
  expr: string = ''
  color: string = '#5B9DFF'
  type: string = FunctionType.CARTESIAN
  paramExpr: string = ''

  constructor(label: string, name: string, expr: string, color: string,
              type: string = FunctionType.CARTESIAN, paramExpr: string = '') {
    this.label = label
    this.name = name
    this.expr = expr
    this.color = color
    this.type = type
    this.paramExpr = paramExpr
  }
}

export class Presets {
  static readonly PALETTE: string[] = [
    '#5B9DFF',
    '#FF6B6B',
    '#FFB84C',
    '#3DDC97',
    '#B983FF',
    '#FF8FD8',
    '#38D9E6',
    '#C8E64C',
    '#FF9F68'
  ]

  static colorAt(index: number): string {
    if (index < 0) {
      return Presets.PALETTE[0]
    }
    return Presets.PALETTE[index % Presets.PALETTE.length]
  }

  static cartesian(): PresetTemplate[] {
    return [
      new PresetTemplate('sin(x)', '正弦波', 'sin(x)', '#5B9DFF'),
      new PresetTemplate('cos(x)', '余弦波', 'cos(x)', '#3DDC97'),
      new PresetTemplate('x²/4 − 3', '抛物线', 'x^2/4-3', '#FFB84C'),
      new PresetTemplate('x³ − 3x', '三次曲线', 'x^3-3*x', '#FF6B6B'),
      new PresetTemplate('eˣ', '指数函数', 'e^x', '#B983FF'),
      new PresetTemplate('ln(x)', '自然对数', 'ln(x)', '#38D9E6'),
      new PresetTemplate('√x', '平方根', 'sqrt(x)', '#C8E64C'),
      new PresetTemplate('|x|', '绝对值', 'abs(x)', '#FF8FD8'),
      new PresetTemplate('1/x', '双曲线', '1/x', '#FF9F68'),
      new PresetTemplate('sin(x)/x', '取样函数', 'sin(x)/x', '#5B9DFF'),
      new PresetTemplate('e^(−x²)', '高斯钟形', 'exp(-x^2)', '#3DDC97'),
      new PresetTemplate('tan(x)', '正切', 'tan(x)', '#FF6B6B')
    ]
  }

  static polar(): PresetTemplate[] {
    return [
      new PresetTemplate('r=2cos(3θ)', '三叶玫瑰', '2*cos(3*theta)', '#FF6B6B', FunctionType.POLAR),
      new PresetTemplate('r=1−cos(θ)', '心形线', '1-cos(theta)', '#FF8FD8', FunctionType.POLAR),
      new PresetTemplate('r=0.4θ', '阿基米德螺线', '0.4*theta', '#5B9DFF', FunctionType.POLAR),
      new PresetTemplate('r=3', '圆', '3', '#3DDC97', FunctionType.POLAR),
      new PresetTemplate('r=2sin(2θ)', '四叶玫瑰', '2*sin(2*theta)', '#B983FF', FunctionType.POLAR),
      new PresetTemplate('r=1+2cos(θ)', '蜗牛线', '1+2*cos(theta)', '#FFB84C', FunctionType.POLAR)
    ]
  }

  static parametric(): PresetTemplate[] {
    return [
      new PresetTemplate('circle', '圆', '3*cos(t)', '#5B9DFF', FunctionType.PARAMETRIC, '3*sin(t)'),
      new PresetTemplate('lissajous', '李萨如图形', '3*sin(2*t)', '#FF6B6B', FunctionType.PARAMETRIC, '3*sin(3*t)'),
      new PresetTemplate('cycloid', '摆线', 't-sin(t)', '#3DDC97', FunctionType.PARAMETRIC, '1-cos(t)'),
      new PresetTemplate('spiral', '参数螺线', 't*cos(t)/2', '#FFB84C', FunctionType.PARAMETRIC, 't*sin(t)/2'),
      new PresetTemplate('heart', '心形参数曲线', '3*sin(t)^3', '#FF8FD8', FunctionType.PARAMETRIC, '3*cos(t)-1.4*cos(2*t)-0.6*cos(3*t)-0.3*cos(4*t)')
    ]
  }

  /**
   * 首次启动时写入数据库的示例函数。
   */
  static defaults(): FunctionItem[] {
    return [
      FunctionItem.create('sin(x)', '正弦波', '#5B9DFF', FunctionType.CARTESIAN, '', 0),
      FunctionItem.create('x^2/4-3', '抛物线', '#FFB84C', FunctionType.CARTESIAN, '', 1)
    ]
  }
}
