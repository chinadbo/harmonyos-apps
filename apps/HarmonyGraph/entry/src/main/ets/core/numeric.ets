/**
 * HarmonyGraph 数值分析
 *
 *   - 求根：区间内均匀采样探测变号，再用二分法精化；
 *   - 极值：三点窗口采样探测局部极值，再用黄金分割法精化；
 *   - 定积分：复合梯形法。
 */

import { AstNode } from './parser'
import { EvalEnv, Evaluator } from './evaluator'

export class SampledPoint {
  x: number = 0
  y: number = 0

  constructor(x: number = 0, y: number = 0) {
    this.x = x
    this.y = y
  }
}

export class RootResult {
  x: number = 0
  y: number = 0

  constructor(x: number = 0, y: number = 0) {
    this.x = x
    this.y = y
  }
}

export class ExtremumPoint {
  x: number = 0
  y: number = 0
  isMaximum: boolean = false

  constructor(x: number = 0, y: number = 0, isMaximum: boolean = false) {
    this.x = x
    this.y = y
    this.isMaximum = isMaximum
  }
}

const SCAN_SAMPLES: number = 400
const BISECTION_ITERATIONS: number = 80
const GOLDEN_ITERATIONS: number = 70
const ROOT_TOLERANCE: number = 1e-10

export class NumericAnalysis {
  /**
   * 单点求值。变量名固定为 x（分析页只针对直角坐标函数）。
   */
  static evaluateAt(ast: AstNode, x: number, angleMode: string): number {
    const env = new EvalEnv(angleMode)
    env.setVariable('x', x)
    return Evaluator.evaluate(ast, env)
  }

  /**
   * 在 [xMin, xMax] 上扫描并精化所有变号根。
   */
  static findRoots(ast: AstNode, xMin: number, xMax: number, angleMode: string,
                   maxRoots: number = 40): RootResult[] {
    const results: RootResult[] = []
    if (!Number.isFinite(xMin) || !Number.isFinite(xMax) || xMax <= xMin) {
      return results
    }
    const env = new EvalEnv(angleMode)
    const span = xMax - xMin
    const tolerance = Math.max(span * 1e-7, 1e-9)
    let previousX = xMin
    let previousY = NumericAnalysis.evalAt(ast, env, xMin)

    for (let i = 1; i <= SCAN_SAMPLES; i++) {
      const x = xMin + span * i / SCAN_SAMPLES
      const y = NumericAnalysis.evalAt(ast, env, x)
      if (Number.isFinite(previousY) && Number.isFinite(y)) {
        if (Math.abs(y) < ROOT_TOLERANCE) {
          NumericAnalysis.pushRoot(results, x, y, tolerance, maxRoots)
        } else if (Math.abs(previousY) < ROOT_TOLERANCE) {
          NumericAnalysis.pushRoot(results, previousX, previousY, tolerance, maxRoots)
        } else if ((previousY < 0 && y > 0) || (previousY > 0 && y < 0)) {
          const root = NumericAnalysis.bisect(ast, env, previousX, x)
          if (Number.isFinite(root)) {
            const rootY = NumericAnalysis.evalAt(ast, env, root)
            // 只接受函数值确实趋于 0 的交点，剔除 tan / 1/x 等渐近线造成的伪变号
            if (Number.isFinite(rootY) && Math.abs(rootY) < 1e-6) {
              NumericAnalysis.pushRoot(results, root, rootY, tolerance, maxRoots)
            }
          }
        }
      }
      previousX = x
      previousY = y
      if (results.length >= maxRoots) {
        break
      }
    }
    return results
  }

  /**
   * 在 [xMin, xMax] 上寻找局部极大值 / 极小值。
   */
  static findExtrema(ast: AstNode, xMin: number, xMax: number, angleMode: string,
                     maxExtrema: number = 40): ExtremumPoint[] {
    const results: ExtremumPoint[] = []
    if (!Number.isFinite(xMin) || !Number.isFinite(xMax) || xMax <= xMin) {
      return results
    }
    const env = new EvalEnv(angleMode)
    const span = xMax - xMin
    const xs: number[] = []
    const ys: number[] = []
    for (let i = 0; i <= SCAN_SAMPLES; i++) {
      const x = xMin + span * i / SCAN_SAMPLES
      xs.push(x)
      ys.push(NumericAnalysis.evalAt(ast, env, x))
    }
    const tolerance = Math.max(span * 1e-6, 1e-8)

    for (let i = 1; i < SCAN_SAMPLES; i++) {
      const y0 = ys[i - 1]
      const y1 = ys[i]
      const y2 = ys[i + 1]
      if (!Number.isFinite(y0) || !Number.isFinite(y1) || !Number.isFinite(y2)) {
        continue
      }
      let isMaximum = false
      let isMinimum = false
      if (y1 >= y0 && y1 >= y2 && (y1 > y0 || y1 > y2)) {
        isMaximum = true
      } else if (y1 <= y0 && y1 <= y2 && (y1 < y0 || y1 < y2)) {
        isMinimum = true
      }
      if (!isMaximum && !isMinimum) {
        continue
      }
      const refined = NumericAnalysis.goldenRefine(ast, env, xs[i - 1], xs[i + 1], isMaximum)
      if (!Number.isFinite(refined.x) || !Number.isFinite(refined.y) || Math.abs(refined.y) > 1000000) {
        continue
      }
      let duplicate = false
      for (let k = 0; k < results.length; k++) {
        if (Math.abs(results[k].x - refined.x) < tolerance) {
          duplicate = true
          break
        }
      }
      if (!duplicate) {
        results.push(new ExtremumPoint(refined.x, refined.y, isMaximum))
      }
      if (results.length >= maxExtrema) {
        break
      }
    }
    results.sort((a: ExtremumPoint, b: ExtremumPoint): number => a.x - b.x)
    return results
  }

  /**
   * 复合梯形积分，intervals 为等分数（默认 1000）。
   */
  static integrate(ast: AstNode, a: number, b: number, angleMode: string,
                   intervals: number = 1000): number {
    if (!Number.isFinite(a) || !Number.isFinite(b)) {
      return NaN
    }
    if (Math.abs(b - a) < 1e-12) {
      return 0
    }
    const n = Math.max(2, Math.floor(intervals))
    const env = new EvalEnv(angleMode)
    const h = (b - a) / n
    let sum = 0.5 * (NumericAnalysis.evalAt(ast, env, a) + NumericAnalysis.evalAt(ast, env, b))
    if (!Number.isFinite(sum)) {
      return NaN
    }
    for (let i = 1; i < n; i++) {
      const value = NumericAnalysis.evalAt(ast, env, a + i * h)
      if (!Number.isFinite(value)) {
        return NaN
      }
      sum += value
    }
    const result = sum * h
    return Number.isFinite(result) ? result : NaN
  }

  /**
   * 均匀采样一组点，便于后续做表格或图表。
   */
  static sample(ast: AstNode, xMin: number, xMax: number, count: number,
                angleMode: string): SampledPoint[] {
    const points: SampledPoint[] = []
    if (!Number.isFinite(xMin) || !Number.isFinite(xMax) || xMax <= xMin) {
      return points
    }
    const n = Math.max(2, Math.floor(count))
    const env = new EvalEnv(angleMode)
    for (let i = 0; i <= n; i++) {
      const x = xMin + (xMax - xMin) * i / n
      points.push(new SampledPoint(x, NumericAnalysis.evalAt(ast, env, x)))
    }
    return points
  }

  private static evalAt(ast: AstNode, env: EvalEnv, x: number): number {
    env.setVariable('x', x)
    try {
      return Evaluator.evaluate(ast, env)
    } catch (error) {
      return NaN
    }
  }

  private static bisect(ast: AstNode, env: EvalEnv, low: number, high: number): number {
    let lo = low
    let hi = high
    let flo = NumericAnalysis.evalAt(ast, env, lo)
    let fhi = NumericAnalysis.evalAt(ast, env, hi)
    if (!Number.isFinite(flo) || !Number.isFinite(fhi)) {
      return NaN
    }
    if (flo === 0) {
      return lo
    }
    if (fhi === 0) {
      return hi
    }
    if ((flo < 0) === (fhi < 0)) {
      return NaN
    }
    let mid = (lo + hi) / 2
    for (let i = 0; i < BISECTION_ITERATIONS; i++) {
      mid = (lo + hi) / 2
      const fm = NumericAnalysis.evalAt(ast, env, mid)
      if (!Number.isFinite(fm)) {
        return NaN
      }
      if (Math.abs(fm) < 1e-14 || Math.abs(hi - lo) < 1e-13) {
        return mid
      }
      if ((fm < 0) === (flo < 0)) {
        lo = mid
        flo = fm
      } else {
        hi = mid
        fhi = fm
      }
    }
    return mid
  }

  private static goldenRefine(ast: AstNode, env: EvalEnv, a: number, b: number,
                              maximize: boolean): SampledPoint {
    const ratio = (Math.sqrt(5) - 1) / 2
    let lo = a
    let hi = b
    let c = hi - ratio * (hi - lo)
    let d = lo + ratio * (hi - lo)
    let fc = NumericAnalysis.evalAt(ast, env, c)
    let fd = NumericAnalysis.evalAt(ast, env, d)

    if (!Number.isFinite(fc) || !Number.isFinite(fd)) {
      const midX = (a + b) / 2
      return new SampledPoint(midX, NumericAnalysis.evalAt(ast, env, midX))
    }

    for (let i = 0; i < GOLDEN_ITERATIONS; i++) {
      const keepLeft = maximize ? fc > fd : fc < fd
      if (keepLeft) {
        hi = d
        d = c
        fd = fc
        c = hi - ratio * (hi - lo)
        fc = NumericAnalysis.evalAt(ast, env, c)
      } else {
        lo = c
        c = d
        fc = fd
        d = lo + ratio * (hi - lo)
        fd = NumericAnalysis.evalAt(ast, env, d)
      }
      if (!Number.isFinite(fc) || !Number.isFinite(fd)) {
        break
      }
    }
    const x = (lo + hi) / 2
    return new SampledPoint(x, NumericAnalysis.evalAt(ast, env, x))
  }

  private static pushRoot(results: RootResult[], x: number, y: number, tolerance: number,
                          maxRoots: number): void {
    if (results.length >= maxRoots) {
      return
    }
    for (let i = 0; i < results.length; i++) {
      if (Math.abs(results[i].x - x) < tolerance) {
        return
      }
    }
    results.push(new RootResult(x, y))
  }
}
