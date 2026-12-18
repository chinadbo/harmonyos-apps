@Component
export struct DrillChart {
  @Prop @Watch('onRedraw') counts: number[] = [];
  @Prop labels: string[] = [];
  @State rev: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  aboutToAppear(): void {
    this.settings = new RenderingContextSettings(true);
    this.ctx = new CanvasRenderingContext2D(this.settings);
  }

  onRedraw(): void {
    this.rev++;
    this.draw();
  }

  private draw(): void {
    const w: number = this.ctx.width;
    const h: number = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);

    const n: number = this.counts.length;
    let total: number = 0;
    let max: number = 0;
    for (let i: number = 0; i < n; i++) {
      const c: number = this.counts[i];
      total += c;
      if (c > max) {
        max = c;
      }
    }

    if (n === 0 || total === 0) {
      this.ctx.fillStyle = '#9AA3AD';
      this.ctx.font = '13px sans-serif';
      this.ctx.textAlign = 'center';
      this.ctx.textBaseline = 'middle';
      this.ctx.fillText('暂无演练记录', w / 2, h / 2);
      return;
    }

    const labelZone: number = 26;
    const chartH: number = h - labelZone;
    const maxBarH: number = chartH - 16;
    const slot: number = w / 7;
    const barW: number = slot * 0.6;

    for (let i: number = 0; i < 7; i++) {
      const v: number = i < n ? this.counts[i] : 0;
      const ratio: number = max > 0 ? v / max : 0;
      const bh: number = ratio * maxBarH;
      const x: number = i * slot + (slot - barW) / 2;
      const topY: number = chartH - bh;

      this.ctx.fillStyle = (v > 0 && v === max) ? '#F5A623' : '#3B6FB6';
      this.ctx.fillRect(x, topY, barW, bh);

      if (v > 0) {
        this.ctx.fillStyle = '#7A828C';
        this.ctx.font = '11px sans-serif';
        this.ctx.textAlign = 'center';
        this.ctx.textBaseline = 'bottom';
        this.ctx.fillText('' + v, x + barW / 2, topY - 3);
      }

      const label: string = i < this.labels.length ? this.labels[i] : '';
      this.ctx.fillStyle = '#9AA3AD';
      this.ctx.font = '11px sans-serif';
      this.ctx.textAlign = 'center';
      this.ctx.textBaseline = 'top';
      this.ctx.fillText(label, x + barW / 2, chartH + 7);
    }
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(180)
      .onReady(() => {
        this.draw();
      })
  }
}
