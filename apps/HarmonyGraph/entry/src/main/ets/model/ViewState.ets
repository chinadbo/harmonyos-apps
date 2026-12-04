/**
 * 视图状态（数学坐标中心 + 缩放 + 画布尺寸）
 * 与 core/coordinate 中的 Viewport 相互转换。
 */

import { DEFAULT_SCALE, Viewport, formatNumber } from '../core/coordinate'

export class ViewState {
  centerX: number = 0
  centerY: number = 0
  scaleX: number = DEFAULT_SCALE
  scaleY: number = DEFAULT_SCALE
  width: number = 0
  height: number = 0

  constructor(centerX: number = 0, centerY: number = 0, scaleX: number = DEFAULT_SCALE,
              scaleY: number = DEFAULT_SCALE, width: number = 0, height: number = 0) {
    this.centerX = centerX
    this.centerY = centerY
    this.scaleX = scaleX
    this.scaleY = scaleY
    this.width = width
    this.height = height
  }

  clone(): ViewState {
    return new ViewState(this.centerX, this.centerY, this.scaleX, this.scaleY, this.width, this.height)
  }

  toViewport(): Viewport {
    const viewport = new Viewport(this.centerX, this.centerY, this.scaleX, this.scaleY,
      this.width > 0 ? this.width : 360, this.height > 0 ? this.height : 600)
    return viewport
  }

  static fromViewport(viewport: Viewport): ViewState {
    return new ViewState(viewport.centerX, viewport.centerY, viewport.scaleX, viewport.scaleY,
      viewport.width, viewport.height)
  }

  reset(): void {
    this.centerX = 0
    this.centerY = 0
    this.scaleX = DEFAULT_SCALE
    this.scaleY = DEFAULT_SCALE
  }

  zoomAtCenter(factor: number): void {
    const viewport = this.toViewport()
    viewport.zoomBy(factor)
    this.centerX = viewport.centerX
    this.centerY = viewport.centerY
    this.scaleX = viewport.scaleX
    this.scaleY = viewport.scaleY
  }

  zoomAt(factor: number, anchorX: number, anchorY: number): void {
    const viewport = this.toViewport()
    viewport.zoomAt(factor, anchorX, anchorY)
    this.centerX = viewport.centerX
    this.centerY = viewport.centerY
    this.scaleX = viewport.scaleX
    this.scaleY = viewport.scaleY
  }

  panBy(deltaX: number, deltaY: number): void {
    const viewport = this.toViewport()
    viewport.panBy(deltaX, deltaY)
    this.centerX = viewport.centerX
    this.centerY = viewport.centerY
  }

  describeRange(): string {
    const viewport = this.toViewport()
    const bounds = viewport.visibleBounds()
    return 'x ' + formatNumber(bounds.minX, 2) + ' … ' + formatNumber(bounds.maxX, 2) +
      '   y ' + formatNumber(bounds.minY, 2) + ' … ' + formatNumber(bounds.maxY, 2)
  }
}
