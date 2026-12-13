import { Stage } from '../model/Stage'
import { StageStatus } from '../model/Enums'
import { daysBetween, todayStr, addDays, formatMonthDay } from '../util/DateUtil'

@Component
export struct GanttChart {
  @Prop @Watch('onDataChanged') stages: Stage[] = []
  @Prop @Watch('onDataChanged') projectStart: string = ''
  @Prop @Watch('onDataChanged') projectEnd: string = ''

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

  private clamp01(v: number): number {
    if (v < 0) {
      return 0
    }
    if (v > 1) {
      return 1
    }
    return v
  }

  private calcHeight(): number {
    const rows: number = this.stages ? this.stages.length : 0
    const base: number = 10 + rows * 26 + 24
    return base < 90 ? 90 : base
  }

  private draw(): void {
    if (!this.ready) {
      return
    }
    const w: number = this.ctx.width
    const h: number = this.ctx.height
    this.ctx.clearRect(0, 0, w, h)

    const pad: number = 12
    const nameW: number = 62
    const rowH: number = 26
    const topPad: number = 10
    const stages: Stage[] = this.stages

    if (!stages || stages.length === 0) {
      this.ctx.font = '13px sans-serif'
      this.ctx.textAlign = 'center'
      this.ctx.textBaseline = 'middle'
      this.ctx.fillStyle = '#B5BAB7'
      this.ctx.fillText('暂无阶段数据', w / 2, h / 2)
      return
    }

    const chartLeft: number = pad + nameW
    const chartW: number = w - pad - nameW
    let totalDays: number = daysBetween(this.projectStart, this.projectEnd)
    if (totalDays <= 0) {
      totalDays = 1
    }

    for (let i = 0; i < stages.length; i++) {
      const s: Stage = stages[i]
      const rowTop: number = topPad + i * rowH

      this.ctx.font = '10px sans-serif'
      this.ctx.textAlign = 'left'
      this.ctx.textBaseline = 'middle'
      this.ctx.fillStyle = '#5A5F5C'
      let nm: string = s.name
      if (nm.length > 6) {
        nm = nm.substring(0, 6) + '…'
      }
      this.ctx.fillText(nm, pad, rowTop + rowH / 2)

      const startRatio: number = this.clamp01(daysBetween(this.projectStart, s.planStart) / totalDays)
      const barX: number = chartLeft + startRatio * chartW
      let barW: number = daysBetween(s.planStart, s.planEnd) / totalDays * chartW
      if (barX + barW > chartLeft + chartW) {
        barW = chartLeft + chartW - barX
      }
      if (barW < 3) {
        barW = 3
      }
      const barH: number = 10
      const barY: number = rowTop + (rowH - barH) / 2

      if (s.status === StageStatus.ACCEPTED) {
        this.ctx.fillStyle = '#2E7D6F'
        this.ctx.fillRect(barX, barY, barW, barH)
      } else if (s.status === StageStatus.IN_PROGRESS) {
        this.ctx.fillStyle = '#FF8A3D'
        this.ctx.fillRect(barX, barY, barW, barH)
        this.ctx.strokeStyle = '#E06A16'
        this.ctx.lineWidth = 1
        this.ctx.strokeRect(barX, barY, barW, barH)
      } else {
        this.ctx.fillStyle = '#D9DEDC'
        this.ctx.fillRect(barX, barY, barW, barH)
      }
    }

    const todayRatio: number = daysBetween(this.projectStart, todayStr()) / totalDays
    if (todayRatio >= 0 && todayRatio <= 1) {
      const todayX: number = chartLeft + todayRatio * chartW
      this.ctx.strokeStyle = '#E5484D'
      this.ctx.lineWidth = 1
      this.ctx.setLineDash([4, 4])
      this.ctx.beginPath()
      this.ctx.moveTo(todayX, topPad)
      this.ctx.lineTo(todayX, topPad + stages.length * rowH)
      this.ctx.stroke()
      this.ctx.setLineDash([])
    }

    const axisY: number = topPad + stages.length * rowH
    const tickXs: number[] = [chartLeft, chartLeft + chartW / 2, chartLeft + chartW]
    this.ctx.strokeStyle = '#D9DEDC'
    this.ctx.lineWidth = 1
    for (let t = 0; t < tickXs.length; t++) {
      this.ctx.beginPath()
      this.ctx.moveTo(tickXs[t], axisY)
      this.ctx.lineTo(tickXs[t], axisY + 3)
      this.ctx.stroke()
    }

    const midDate: string = addDays(this.projectStart, Math.floor(totalDays / 2))
    const tickTexts: string[] = [formatMonthDay(this.projectStart), formatMonthDay(midDate),
      formatMonthDay(this.projectEnd)]
    this.ctx.font = '10px sans-serif'
    this.ctx.textBaseline = 'bottom'
    this.ctx.fillStyle = '#8A8F8C'
    this.ctx.textAlign = 'left'
    this.ctx.fillText(tickTexts[0], chartLeft, h - 4)
    this.ctx.textAlign = 'center'
    this.ctx.fillText(tickTexts[1], chartLeft + chartW / 2, h - 4)
    this.ctx.textAlign = 'right'
    this.ctx.fillText(tickTexts[2], chartLeft + chartW, h - 4)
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
