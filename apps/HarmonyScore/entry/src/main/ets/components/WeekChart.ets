@Component
export struct WeekChart {
  @Prop @Watch('onRedraw') counts: number[] = []
  @Prop labels: string[] = []
  @State rev: number = 0
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)

  onRedraw(): void {
    this.rev++
    this.draw()
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(180)
      .onReady(() => {
        this.draw()
      })
  }

  private draw(): void {
    const ctx = this.ctx
    ctx.clearRect(0, 0, ctx.width, ctx.height)
    if (ctx.width <= 0 || ctx.height <= 0) {
      return
    }
    const width: number = ctx.width
    const height: number = ctx.height

    let max: number = 0
    for (let i = 0; i < this.counts.length; i++) {
      const c: number = this.counts[i]
      if (c > max) {
        max = c
      }
    }

    if (this.counts.length === 0 || max === 0) {
      ctx.fillStyle = '#9AA3AD'
      ctx.font = '14vp'
      ctx.textAlign = 'center'
      ctx.fillText('暂无对局记录', width / 2, height / 2)
      return
    }

    const chartH: number = height - 26
    const slotW: number = width / 7
    const barW: number = slotW * 0.6

    for (let i = 0; i < 7; i++) {
      const count: number = i < this.counts.length ? this.counts[i] : 0
      let barH: number = max > 0 ? (count / max) * chartH : 0
      if (barH < 2) {
        barH = 2
      }
      const x: number = i * slotW + slotW * 0.2
      const y: number = chartH - barH

      ctx.fillStyle = count === max ? '#F5A623' : '#3B6FB6'
      ctx.fillRect(x, y, barW, barH)

      ctx.fillStyle = '#7A828C'
      ctx.font = '11vp'
      ctx.textAlign = 'center'
      const numY: number = y < 14 ? y + 13 : y - 4
      ctx.fillText(String(count), x + barW / 2, numY)

      if (i < this.labels.length && this.labels[i] !== '') {
        ctx.fillStyle = '#9AA3AD'
        ctx.font = '11vp'
        ctx.textAlign = 'center'
        ctx.fillText(this.labels[i], i * slotW + slotW / 2, height - 6)
      }
    }
  }
}
