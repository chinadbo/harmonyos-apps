/**
 * 网格 + 坐标轴 + 曲线 Canvas 组件
 *
 * 输入全部通过 @Prop 单向传入，任一属性变化都会触发重绘；
 * 手势交互由外层页面负责，这里只负责把 ViewState 渲染出来。
 */

import { Viewport } from '../core/coordinate'
import { ChartRenderer, PlotSettings } from '../core/plotter'
import { FunctionItem } from '../model/FunctionItem'
import { ViewState } from '../model/ViewState'

@Component
export struct GridCanvas {
  @Prop @Watch('onDirty') curves: FunctionItem[] = []
  @Prop @Watch('onDirty') view: ViewState = new ViewState()
  @Prop @Watch('onDirty') angleMode: string = 'rad'
  @Prop @Watch('onDirty') gridDensity: number = 1
  @Prop @Watch('onDirty') lineWidth: number = 2
  @Prop @Watch('onDirty') showGrid: boolean = true
  @Prop @Watch('onDirty') showAxes: boolean = true
  @Prop @Watch('onDirty') showLabels: boolean = true
  @Prop @Watch('onDirty') theme: string = 'dark'

  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  private ready: boolean = false
  private measuredWidth: number = 0
  private measuredHeight: number = 0

  onDirty(changedPropertyName: string): void {
    this.redraw()
  }

  private redraw(): void {
    if (!this.ready) {
      return
    }
    let width = this.measuredWidth
    let height = this.measuredHeight
    if (width <= 1 && this.view.width > 1) {
      width = this.view.width
    }
    if (height <= 1 && this.view.height > 1) {
      height = this.view.height
    }
    if (width <= 1) {
      width = this.context.width
    }
    if (height <= 1) {
      height = this.context.height
    }
    if (width <= 0 || height <= 0) {
      return
    }
    const viewport = new Viewport(this.view.centerX, this.view.centerY, this.view.scaleX,
      this.view.scaleY, width, height)
    const plotSettings = new PlotSettings(this.angleMode, this.gridDensity, this.lineWidth,
      this.showGrid, this.showAxes, this.showLabels, this.theme)
    ChartRenderer.render(this.context, viewport, this.curves, plotSettings)
  }

  build() {
    Canvas(this.context)
      .width('100%')
      .height('100%')
      .onReady(() => {
        this.ready = true
        this.redraw()
      })
      .onAreaChange((oldArea: Area, newArea: Area) => {
        const width = Number.parseFloat(newArea.width.toString())
        const height = Number.parseFloat(newArea.height.toString())
        if (!Number.isFinite(width) || !Number.isFinite(height)) {
          return
        }
        if (Math.abs(width - this.measuredWidth) < 0.5 && Math.abs(height - this.measuredHeight) < 0.5) {
          return
        }
        this.measuredWidth = width
        this.measuredHeight = height
        this.redraw()
      })
  }
}
