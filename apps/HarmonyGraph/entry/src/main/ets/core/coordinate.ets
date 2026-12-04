/**
 * HarmonyGraph 坐标变换与刻度工具
 *
 * 数学坐标 <-> 屏幕像素（vp）：
 *   screenX = width / 2 + (mathX - centerX) * scaleX
 *   screenY = height / 2 - (mathY - centerY) * scaleY
 *
 * scaleX / scaleY 表示「每个数学单位对应多少 vp」。
 */

export class Vec2 {
  x: number = 0
  y: number = 0

  constructor(x: number = 0, y: number = 0) {
    this.x = x
    this.y = y
  }
}

export class Bounds {
  minX: number = 0
  maxX: number = 0
  minY: number = 0
  maxY: number = 0

  constructor(minX: number = 0, maxX: number = 0, minY: number = 0, maxY: number = 0) {
    this.minX = minX
    this.maxX = maxX
    this.minY = minY
    this.maxY = maxY
  }
}

export const MIN_SCALE: number = 3
export const MAX_SCALE: number = 4000
export const DEFAULT_SCALE: number = 40

export function clamp(value: number, min: number, max: number): number {
  if (value < min) {
    return min
  }
  if (value > max) {
    return max
  }
  return value
}

export class Viewport {
  centerX: number
  centerY: number
  scaleX: number
  scaleY: number
  width: number
  height: number

  constructor(centerX: number = 0, centerY: number = 0, scaleX: number = DEFAULT_SCALE,
              scaleY: number = DEFAULT_SCALE, width: number = 360, height: number = 600) {
    this.centerX = centerX
    this.centerY = centerY
    this.scaleX = scaleX
    this.scaleY = scaleY
    this.width = width
    this.height = height
  }

  clone(): Viewport {
    return new Viewport(this.centerX, this.centerY, this.scaleX, this.scaleY, this.width, this.height)
  }

  setSize(width: number, height: number): void {
    this.width = width
    this.height = height
  }

  screenToMath(px: number, py: number): Vec2 {
    const x = this.centerX + (px - this.width / 2) / this.scaleX
    const y = this.centerY + (this.height / 2 - py) / this.scaleY
    return new Vec2(x, y)
  }

  mathToScreen(x: number, y: number): Vec2 {
    const px = this.width / 2 + (x - this.centerX) * this.scaleX
    const py = this.height / 2 - (y - this.centerY) * this.scaleY
    return new Vec2(px, py)
  }

  panBy(deltaX: number, deltaY: number): void {
    this.centerX -= deltaX / this.scaleX
    this.centerY += deltaY / this.scaleY
  }

  /**
   * 以屏幕锚点为中心缩放，保证锚点下方的数学坐标不动。
   */
  zoomAt(factor: number, anchorX: number, anchorY: number): void {
    if (!Number.isFinite(factor) || factor <= 0) {
      return
    }
    const anchor = this.screenToMath(anchorX, anchorY)
    const nextScaleX = clamp(this.scaleX * factor, MIN_SCALE, MAX_SCALE)
    const nextScaleY = clamp(this.scaleY * factor, MIN_SCALE, MAX_SCALE)
    this.scaleX = nextScaleX
    this.scaleY = nextScaleY
    this.centerX = anchor.x - (anchorX - this.width / 2) / this.scaleX
    this.centerY = anchor.y + (anchorY - this.height / 2) / this.scaleY
  }

  zoomBy(factor: number): void {
    this.zoomAt(factor, this.width / 2, this.height / 2)
  }

  reset(): void {
    this.centerX = 0
    this.centerY = 0
    this.scaleX = DEFAULT_SCALE
    this.scaleY = DEFAULT_SCALE
  }

  visibleBounds(): Bounds {
    const halfWidth = this.width / (2 * this.scaleX)
    const halfHeight = this.height / (2 * this.scaleY)
    return new Bounds(
      this.centerX - halfWidth,
      this.centerX + halfWidth,
      this.centerY - halfHeight,
      this.centerY + halfHeight
    )
  }

  pixelsPerUnitX(): number {
    return this.scaleX
  }

  pixelsPerUnitY(): number {
    return this.scaleY
  }
}

/**
 * 将原始步长收敛到 1 / 2 / 5 × 10^n 形式的「好看刻度」。
 */
export function niceStep(rawStep: number): number {
  if (!Number.isFinite(rawStep) || rawStep <= 0) {
    return 1
  }
  const exponent = Math.floor(Math.log(rawStep) / Math.LN10)
  const power = Math.pow(10, exponent)
  const fraction = rawStep / power
  let niceFraction = 1
  if (fraction <= 1) {
    niceFraction = 1
  } else if (fraction <= 2) {
    niceFraction = 2
  } else if (fraction <= 5) {
    niceFraction = 5
  } else {
    niceFraction = 10
  }
  return niceFraction * power
}

function trimTrailingZeros(text: string): string {
  let result = text
  if (result.indexOf('.') >= 0) {
    while (result.endsWith('0')) {
      result = result.substring(0, result.length - 1)
    }
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1)
    }
  }
  if (result === '-0') {
    result = '0'
  }
  return result
}

export function formatNumber(value: number, precision: number = 6): string {
  if (Number.isNaN(value)) {
    return 'NaN'
  }
  if (!Number.isFinite(value)) {
    return value > 0 ? '+∞' : '-∞'
  }
  if (value === 0) {
    return '0'
  }
  const abs = Math.abs(value)
  if (abs >= 10000000 || abs < 0.0001) {
    const parts = value.toExponential(3).split('e')
    const mantissa = trimTrailingZeros(parts[0])
    if (parts.length > 1) {
      return mantissa + 'e' + parts[1]
    }
    return mantissa
  }
  const safePrecision = clamp(Math.floor(precision), 0, 12)
  return trimTrailingZeros(value.toFixed(safePrecision))
}

export function formatTick(value: number, step: number): string {
  let precision = 0
  if (step > 0 && step < 1) {
    precision = Math.min(6, Math.ceil(-Math.log(step) / Math.LN10))
  }
  return formatNumber(value, precision)
}

export function formatRange(min: number, max: number): string {
  return formatNumber(min, 2) + ' … ' + formatNumber(max, 2)
}
