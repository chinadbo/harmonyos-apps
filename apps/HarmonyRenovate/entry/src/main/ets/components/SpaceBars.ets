import { formatMoney } from '../util/MoneyUtil'

export interface SpaceTotal {
  space: string
  planned: number
  actual: number
}

@Component
export struct SpaceBars {
  @Prop @Watch('onDataChanged') spaceTotals: Array<SpaceTotal> = []

  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  private ready: boolean = false

  aboutToAppear(): void {
    this.settings = new RenderingContextSettings(true)
    this.ctx = new CanvasRenderingContext2D(this.settings)
    this.ready = false
  }

  private onDataChanged(): void {
    this.draw()
  }

  private calcHeight(): number {
    const rows: number = this.spaceTotals ? this.spaceTotals.length : 0
    const base: number = 30 + rows * 28 + 12
    return base < 80 ? 80 : base
  }

  private draw(): void {
    if (!this.ready) {
      return
    }
    const w: number = this.ctx.width
    const h: number = this.ctx.height
    this.ctx.clearRect(0, 0, w, h)

    const pad: number = 12
    const titleH: number = 30
    const rowH: number = 28
    const nameW: number = 48
    const amountW: number = 72

    this.ctx.font = 'bold 13px sans-serif'
    this.ctx.textAlign = 'left'
    this.ctx.textBaseline = 'middle'
    this.ctx.fillStyle = '#2A2E2C'
    this.ctx.fillText('分空间支出', pad, titleH / 2 + 4)

    const list: SpaceTotal[] = this.spaceTotals
    if (!list || list.length === 0) {
      this.ctx.font = '13px sans-serif'
      this.ctx.textAlign = 'center'
      this.ctx.textBaseline = 'middle'
      this.ctx.fillStyle = '#B5BAB7'
      this.ctx.fillText('暂无分空间数据', w / 2, titleH + (h - titleH) / 2)
      return
    }

    const barLeft: number = pad + nameW
    const barRight: number = w - pad - amountW
    let barMaxW: number = barRight - barLeft
    if (barMaxW < 10) {
      barMaxW = 10
    }

    let maxVal: number = 0
    for (let i = 0; i < list.length; i++) {
      const it: SpaceTotal = list[i]
      if (it.planned > maxVal) {
        maxVal = it.planned
      }
      if (it.actual > maxVal) {
        maxVal = it.actual
      }
    }
    if (maxVal <= 0) {
      maxVal = 1
    }

    const barH: number = 10
    for (let i = 0; i < list.length; i++) {
      const it: SpaceTotal = list[i]
      const rowTop: number = titleH + i * rowH
      const cy: number = rowTop + rowH / 2

      this.ctx.font = '11px sans-serif'
      this.ctx.textAlign = 'left'
      this.ctx.textBaseline = 'middle'
      this.ctx.fillStyle = '#5A5F5C'
      this.ctx.fillText(it.space, pad, cy)

      const barY: number = cy - barH / 2
      const plannedW: number = it.planned / maxVal * barMaxW
      const actualW: number = it.actual / maxVal * barMaxW
      this.ctx.fillStyle = '#E6EAE8'
      this.ctx.fillRect(barLeft, barY, plannedW, barH)
      const over: boolean = it.actual > it.planned
      this.ctx.fillStyle = over ? '#FF8A3D' : '#2E7D6F'
      this.ctx.fillRect(barLeft, barY, actualW, barH)

      this.ctx.font = '10px sans-serif'
      this.ctx.textAlign = 'right'
      this.ctx.textBaseline = 'middle'
      this.ctx.fillStyle = over ? '#E5484D' : '#5A5F5C'
      this.ctx.fillText(formatMoney(it.actual), w - pad, cy)
    }
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(this.calcHeight())
      .onReady(() => {
        this.ready = true
        this.draw()
      })
  }
}
