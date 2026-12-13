import { formatMoney } from '../util/MoneyUtil'

@Component
export struct BudgetRing {
  @Prop @Watch('onDataChanged') planned: number = 0
  @Prop @Watch('onDataChanged') actual: number = 0
  @Prop @Watch('onDataChanged') budget: number = 0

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

  private draw(): void {
    if (!this.ready) {
      return
    }
    const w: number = this.ctx.width
    const h: number = this.ctx.height
    this.ctx.clearRect(0, 0, w, h)

    const cx: number = w / 2
    const cy: number = h / 2
    let r: number = Math.min(w, h) / 2 - 12
    if (r < 10) {
      r = 10
    }
    const lineW: number = 16
    const over: boolean = this.actual > this.budget
    const pct: number = this.budget > 0 ? this.actual / this.budget : 0

    this.ctx.lineWidth = lineW
    this.ctx.lineCap = 'round'
    this.ctx.strokeStyle = '#E6EAE8'
    this.ctx.beginPath()
    this.ctx.arc(cx, cy, r, 0, Math.PI * 2)
    this.ctx.stroke()

    let frac: number = pct
    if (frac < 0) {
      frac = 0
    }
    if (frac > 1) {
      frac = 1
    }
    if (frac > 0) {
      this.ctx.strokeStyle = over ? '#E5484D' : '#2E7D6F'
      this.ctx.beginPath()
      this.ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * frac)
      this.ctx.stroke()
    }

    this.ctx.textAlign = 'center'
    this.ctx.textBaseline = 'middle'
    if (over) {
      this.ctx.font = 'bold 24px sans-serif'
      this.ctx.fillStyle = '#E5484D'
      this.ctx.fillText('超支', cx, cy - 6)
    } else {
      this.ctx.font = 'bold 26px sans-serif'
      this.ctx.fillStyle = '#2A2E2C'
      this.ctx.fillText(Math.round(pct * 100) + '%', cx, cy - 6)
    }

    this.ctx.font = '11px sans-serif'
    this.ctx.fillStyle = '#8A8F8C'
    this.ctx.fillText(formatMoney(this.actual) + ' / ' + formatMoney(this.budget), cx, cy + 20)
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(190)
      .onReady(() => {
        this.ready = true
        this.draw()
      })
  }
}
