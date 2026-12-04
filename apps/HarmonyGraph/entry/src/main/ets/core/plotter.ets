/**
 * HarmonyGraph 曲线采样与 Canvas 渲染
 *
 * 采样策略：
 *   - 直角坐标：每个屏幕像素采样一次，检测 NaN/∞ 以及相邻点跨越奇点，跨越处断笔；
 *   - 极坐标：θ 在 0 … 2π（角度模式下 0 … 360）内均匀采样；
 *   - 参数方程：t 在 -2π … 2π（角度模式下 -360 … 360）内均匀采样。
 *
 * 网格：
 *   - 主刻度按 1 / 2 / 5 × 10^n 自适应；
 *   - 次刻度为主刻度的 1/5，间距过小时自动隐藏。
 */

import { AstNode, ExpressionCompiler } from './parser'
import { AngleModes, EvalEnv, Evaluator } from './evaluator'
import { Bounds, Viewport, Vec2, clamp, formatTick, niceStep } from './coordinate'
import { FunctionItem, FunctionType } from '../model/FunctionItem'

export class ScreenSegment {
  points: Vec2[] = []
}

export class PlotSettings {
  angleMode: string
  gridDensity: number
  lineWidth: number
  showGrid: boolean
  showAxes: boolean
  showLabels: boolean
  theme: string

  constructor(angleMode: string, gridDensity: number, lineWidth: number, showGrid: boolean,
              showAxes: boolean, showLabels: boolean, theme: string) {
    this.angleMode = angleMode
    this.gridDensity = gridDensity
    this.lineWidth = lineWidth
    this.showGrid = showGrid
    this.showAxes = showAxes
    this.showLabels = showLabels
    this.theme = theme
  }
}

export class PlotTheme {
  background: string
  gridMinor: string
  gridMajor: string
  axis: string
  axisLabel: string
  text: string

  constructor(background: string, gridMinor: string, gridMajor: string,
              axis: string, axisLabel: string, text: string) {
    this.background = background
    this.gridMinor = gridMinor
    this.gridMajor = gridMajor
    this.axis = axis
    this.axisLabel = axisLabel
    this.text = text
  }

  static forName(name: string): PlotTheme {
    if (name === 'light') {
      return new PlotTheme('#FFFFFF', '#EEF2F7', '#D6DFEA', '#8493A6', '#5B6B7E', '#1F2A37')
    }
    return new PlotTheme('#0E1116', '#18202A', '#263242', '#64778D', '#93A6BA', '#E6EDF3')
  }
}

class GridMetrics {
  stepX: number = 1
  stepY: number = 1
  minorStepX: number = 0.2
  minorStepY: number = 0.2

  constructor(stepX: number, stepY: number, minorStepX: number, minorStepY: number) {
    this.stepX = stepX
    this.stepY = stepY
    this.minorStepX = minorStepX
    this.minorStepY = minorStepY
  }
}

export class CurveSampler {
  static sampleCartesian(ast: AstNode, view: Viewport, angleMode: string): ScreenSegment[] {
    const segments: ScreenSegment[] = []
    if (view.width <= 0 || view.height <= 0) {
      return segments
    }
    const env = new EvalEnv(angleMode)
    let current: Vec2[] = []
    let previousScreenY = 0
    let hasPrevious = false
    const maxJump = view.height * 4
    const stepPx = 1

    for (let px = 0; px <= view.width; px += stepPx) {
      const mathX = view.centerX + (px - view.width / 2) / view.scaleX
      env.setVariable('x', mathX)
      const mathY = Evaluator.evaluate(ast, env)
      if (!Number.isFinite(mathY)) {
        CurveSampler.flush(segments, current)
        current = []
        hasPrevious = false
        continue
      }
      const screenY = view.height / 2 - (mathY - view.centerY) * view.scaleY
      if (!Number.isFinite(screenY)) {
        CurveSampler.flush(segments, current)
        current = []
        hasPrevious = false
        continue
      }
      if (hasPrevious) {
        const jump = Math.abs(screenY - previousScreenY)
        const crossesInfinity =
          (previousScreenY > view.height * 1.5 && screenY < -view.height * 0.5) ||
          (previousScreenY < -view.height * 1.5 && screenY > view.height * 0.5)
        if (jump > maxJump || crossesInfinity) {
          CurveSampler.flush(segments, current)
          current = []
        }
      }
      const drawY = clamp(screenY, -100000, 100000)
      current.push(new Vec2(px, drawY))
      previousScreenY = screenY
      hasPrevious = true
    }
    CurveSampler.flush(segments, current)
    return segments
  }

  static samplePolar(ast: AstNode, view: Viewport, angleMode: string): ScreenSegment[] {
    const segments: ScreenSegment[] = []
    if (view.width <= 0 || view.height <= 0) {
      return segments
    }
    const env = new EvalEnv(angleMode)
    const isDegree = angleMode === AngleModes.DEGREE
    const angleMax = isDegree ? 360 : Math.PI * 2
    const samples = Math.max(720, Math.floor(view.width * 3))
    const maxDistance = Math.max(view.width, view.height) * 3
    let current: Vec2[] = []

    for (let i = 0; i <= samples; i++) {
      const theta = angleMax * i / samples
      env.setVariable('theta', theta)
      env.setVariable('θ', theta)
      const radius = Evaluator.evaluate(ast, env)
      if (!Number.isFinite(radius) || Math.abs(radius) > 1000000) {
        CurveSampler.flush(segments, current)
        current = []
        continue
      }
      const radians = isDegree ? theta * Math.PI / 180 : theta
      const point = view.mathToScreen(radius * Math.cos(radians), radius * Math.sin(radians))
      if (!Number.isFinite(point.x) || !Number.isFinite(point.y)) {
        CurveSampler.flush(segments, current)
        current = []
        continue
      }
      if (current.length > 0) {
        const previous = current[current.length - 1]
        const dx = point.x - previous.x
        const dy = point.y - previous.y
        if (Math.sqrt(dx * dx + dy * dy) > maxDistance) {
          CurveSampler.flush(segments, current)
          current = []
        }
      }
      current.push(new Vec2(clamp(point.x, -100000, 100000), clamp(point.y, -100000, 100000)))
    }
    CurveSampler.flush(segments, current)
    return segments
  }

  static sampleParametric(xAst: AstNode, yAst: AstNode, view: Viewport,
                          angleMode: string): ScreenSegment[] {
    const segments: ScreenSegment[] = []
    if (view.width <= 0 || view.height <= 0) {
      return segments
    }
    const env = new EvalEnv(angleMode)
    const isDegree = angleMode === AngleModes.DEGREE
    const tStart = isDegree ? -360 : -Math.PI * 2
    const tEnd = isDegree ? 360 : Math.PI * 2
    const samples = Math.max(1200, Math.floor(view.width * 4))
    const maxDistance = Math.max(view.width, view.height) * 3
    let current: Vec2[] = []

    for (let i = 0; i <= samples; i++) {
      const t = tStart + (tEnd - tStart) * i / samples
      env.setVariable('t', t)
      const mathX = Evaluator.evaluate(xAst, env)
      const mathY = Evaluator.evaluate(yAst, env)
      if (!Number.isFinite(mathX) || !Number.isFinite(mathY)) {
        CurveSampler.flush(segments, current)
        current = []
        continue
      }
      if (Math.abs(mathX) > 1000000 || Math.abs(mathY) > 1000000) {
        CurveSampler.flush(segments, current)
        current = []
        continue
      }
      const point = view.mathToScreen(mathX, mathY)
      if (!Number.isFinite(point.x) || !Number.isFinite(point.y)) {
        CurveSampler.flush(segments, current)
        current = []
        continue
      }
      if (current.length > 0) {
        const previous = current[current.length - 1]
        const dx = point.x - previous.x
        const dy = point.y - previous.y
        if (Math.sqrt(dx * dx + dy * dy) > maxDistance) {
          CurveSampler.flush(segments, current)
          current = []
        }
      }
      current.push(new Vec2(clamp(point.x, -100000, 100000), clamp(point.y, -100000, 100000)))
    }
    CurveSampler.flush(segments, current)
    return segments
  }

  private static flush(segments: ScreenSegment[], points: Vec2[]): void {
    if (points.length >= 2) {
      const segment = new ScreenSegment()
      segment.points = points
      segments.push(segment)
    }
  }
}

export class ChartRenderer {
  static render(ctx: CanvasRenderingContext2D, view: Viewport, items: FunctionItem[],
                settings: PlotSettings): void {
    if (view.width <= 0 || view.height <= 0) {
      return
    }
    const theme = PlotTheme.forName(settings.theme)
    ctx.save()
    ctx.clearRect(0, 0, view.width, view.height)
    ctx.fillStyle = theme.background
    ctx.fillRect(0, 0, view.width, view.height)

    const metrics = ChartRenderer.computeMetrics(view, settings)
    if (settings.showGrid) {
      ChartRenderer.drawMinorGrid(ctx, view, metrics, theme)
      ChartRenderer.drawMajorGrid(ctx, view, metrics, theme)
    }
    if (settings.showAxes) {
      ChartRenderer.drawAxes(ctx, view, theme)
    }
    if (settings.showLabels) {
      ChartRenderer.drawLabels(ctx, view, metrics, theme)
    }
    ChartRenderer.drawCurves(ctx, view, items, settings)
    ctx.restore()
  }

  private static computeMetrics(view: Viewport, settings: PlotSettings): GridMetrics {
    const density = clamp(settings.gridDensity, 0.5, 2)
    const targetPx = 68 / density
    const stepX = niceStep(targetPx / view.scaleX)
    const stepY = niceStep(targetPx / view.scaleY)
    return new GridMetrics(stepX, stepY, stepX / 5, stepY / 5)
  }

  private static drawMinorGrid(ctx: CanvasRenderingContext2D, view: Viewport,
                               metrics: GridMetrics, theme: PlotTheme): void {
    const bounds: Bounds = view.visibleBounds()
    ctx.beginPath()
    ctx.strokeStyle = theme.gridMinor
    ctx.lineWidth = 1

    if (metrics.minorStepX * view.scaleX >= 7) {
      const start = Math.ceil(bounds.minX / metrics.minorStepX) * metrics.minorStepX
      const count = Math.floor((bounds.maxX - start) / metrics.minorStepX)
      if (count >= 0 && count <= 3000) {
        for (let i = 0; i <= count; i++) {
          const x = start + i * metrics.minorStepX
          if (Math.abs(x) < metrics.minorStepX * 0.001) {
            continue
          }
          const px = view.width / 2 + (x - view.centerX) * view.scaleX
          ctx.moveTo(px, 0)
          ctx.lineTo(px, view.height)
        }
      }
    }
    if (metrics.minorStepY * view.scaleY >= 7) {
      const start = Math.ceil(bounds.minY / metrics.minorStepY) * metrics.minorStepY
      const count = Math.floor((bounds.maxY - start) / metrics.minorStepY)
      if (count >= 0 && count <= 3000) {
        for (let i = 0; i <= count; i++) {
          const y = start + i * metrics.minorStepY
          if (Math.abs(y) < metrics.minorStepY * 0.001) {
            continue
          }
          const py = view.height / 2 - (y - view.centerY) * view.scaleY
          ctx.moveTo(0, py)
          ctx.lineTo(view.width, py)
        }
      }
    }
    ctx.stroke()
  }

  private static drawMajorGrid(ctx: CanvasRenderingContext2D, view: Viewport,
                               metrics: GridMetrics, theme: PlotTheme): void {
    const bounds: Bounds = view.visibleBounds()
    ctx.beginPath()
    ctx.strokeStyle = theme.gridMajor
    ctx.lineWidth = 1

    const startX = Math.ceil(bounds.minX / metrics.stepX) * metrics.stepX
    const countX = Math.floor((bounds.maxX - startX) / metrics.stepX)
    if (countX >= 0 && countX <= 2000) {
      for (let i = 0; i <= countX; i++) {
        const x = startX + i * metrics.stepX
        const px = view.width / 2 + (x - view.centerX) * view.scaleX
        ctx.moveTo(px, 0)
        ctx.lineTo(px, view.height)
      }
    }
    const startY = Math.ceil(bounds.minY / metrics.stepY) * metrics.stepY
    const countY = Math.floor((bounds.maxY - startY) / metrics.stepY)
    if (countY >= 0 && countY <= 2000) {
      for (let i = 0; i <= countY; i++) {
        const y = startY + i * metrics.stepY
        const py = view.height / 2 - (y - view.centerY) * view.scaleY
        ctx.moveTo(0, py)
        ctx.lineTo(view.width, py)
      }
    }
    ctx.stroke()
  }

  private static drawAxes(ctx: CanvasRenderingContext2D, view: Viewport, theme: PlotTheme): void {
    const origin = view.mathToScreen(0, 0)
    ctx.beginPath()
    ctx.strokeStyle = theme.axis
    ctx.lineWidth = 1.5
    if (origin.y >= 0 && origin.y <= view.height) {
      ctx.moveTo(0, origin.y)
      ctx.lineTo(view.width, origin.y)
    }
    if (origin.x >= 0 && origin.x <= view.width) {
      ctx.moveTo(origin.x, 0)
      ctx.lineTo(origin.x, view.height)
    }
    ctx.stroke()
  }

  private static drawLabels(ctx: CanvasRenderingContext2D, view: Viewport,
                            metrics: GridMetrics, theme: PlotTheme): void {
    const bounds: Bounds = view.visibleBounds()
    const origin = view.mathToScreen(0, 0)
    const axisScreenY = origin.y
    const axisScreenX = origin.x

    ctx.save()
    ctx.font = '11px sans-serif'
    ctx.fillStyle = theme.axisLabel

    // 横轴刻度
    const labelY = clamp(axisScreenY + 4, 14, view.height - 16)
    ctx.textAlign = 'center'
    ctx.textBaseline = 'top'
    const startX = Math.ceil(bounds.minX / metrics.stepX) * metrics.stepX
    const countX = Math.floor((bounds.maxX - startX) / metrics.stepX)
    if (countX >= 0 && countX <= 2000) {
      for (let i = 0; i <= countX; i++) {
        const x = startX + i * metrics.stepX
        if (Math.abs(x) < metrics.stepX * 0.001) {
          continue
        }
        const px = view.width / 2 + (x - view.centerX) * view.scaleX
        if (px < 16 || px > view.width - 16) {
          continue
        }
        ctx.fillText(formatTick(x, metrics.stepX), px, labelY)
      }
    }

    // 纵轴刻度
    const labelX = clamp(axisScreenX - 6, 34, view.width - 8)
    ctx.textAlign = 'right'
    ctx.textBaseline = 'middle'
    const startY = Math.ceil(bounds.minY / metrics.stepY) * metrics.stepY
    const countY = Math.floor((bounds.maxY - startY) / metrics.stepY)
    if (countY >= 0 && countY <= 2000) {
      for (let i = 0; i <= countY; i++) {
        const y = startY + i * metrics.stepY
        if (Math.abs(y) < metrics.stepY * 0.001) {
          continue
        }
        const py = view.height / 2 - (y - view.centerY) * view.scaleY
        if (py < 12 || py > view.height - 8) {
          continue
        }
        ctx.fillText(formatTick(y, metrics.stepY), labelX, py)
      }
    }

    // 原点
    if (axisScreenX > 8 && axisScreenX < view.width - 8 &&
        axisScreenY > 12 && axisScreenY < view.height - 12) {
      ctx.textAlign = 'right'
      ctx.textBaseline = 'top'
      ctx.fillText('0', axisScreenX - 4, axisScreenY + 3)
    }
    ctx.restore()
  }

  private static drawCurves(ctx: CanvasRenderingContext2D, view: Viewport,
                            items: FunctionItem[], settings: PlotSettings): void {
    for (let i = 0; i < items.length; i++) {
      const item = items[i]
      if (!item.enabled) {
        continue
      }
      let segments: ScreenSegment[] = []
      try {
        segments = ChartRenderer.sampleItem(item, view, settings.angleMode)
      } catch (error) {
        // 单个表达式出错不应影响其它曲线
        continue
      }
      if (segments.length === 0) {
        continue
      }
      ctx.strokeStyle = item.color
      ctx.lineWidth = clamp(settings.lineWidth, 0.5, 12)
      ctx.lineJoin = 'round'
      ctx.lineCap = 'round'
      for (let s = 0; s < segments.length; s++) {
        const points = segments[s].points
        if (points.length < 2) {
          continue
        }
        ctx.beginPath()
        ctx.moveTo(points[0].x, points[0].y)
        for (let p = 1; p < points.length; p++) {
          ctx.lineTo(points[p].x, points[p].y)
        }
        ctx.stroke()
      }
    }
  }

  private static sampleItem(item: FunctionItem, view: Viewport, angleMode: string): ScreenSegment[] {
    if (item.type === FunctionType.POLAR) {
      const ast = ExpressionCompiler.compilePolar(item.expr)
      return CurveSampler.samplePolar(ast, view, angleMode)
    }
    if (item.type === FunctionType.PARAMETRIC) {
      const xAst = ExpressionCompiler.compileParametric(item.expr)
      const yAst = ExpressionCompiler.compileParametric(item.paramExpr)
      return CurveSampler.sampleParametric(xAst, yAst, view, angleMode)
    }
    const ast = ExpressionCompiler.compileCartesian(item.expr)
    return CurveSampler.sampleCartesian(ast, view, angleMode)
  }
}
