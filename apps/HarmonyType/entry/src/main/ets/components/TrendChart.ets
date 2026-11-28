@Component
export struct TrendChart {
  @Prop @Watch('onDataChange') wpmData: number[] = [];
  @Prop @Watch('onDataChange') accData: number[] = [];
  @State private ready: boolean = false;
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  onDataChange(): void {
    if (this.ready) {
      this.draw();
    }
  }

  private maxOf(values: number[], floor: number): number {
    let max: number = floor;
    for (let i = 0; i < values.length; i++) {
      if (values[i] > max) {
        max = values[i];
      }
    }
    return max;
  }

  private draw(): void {
    const w: number = this.ctx.width;
    const h: number = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);
    this.ctx.fillStyle = '#FFFFFF';
    this.ctx.fillRect(0, 0, w, h);

    const left: number = 34;
    const right: number = 12;
    const top: number = 14;
    const bottom: number = 16;
    const chartW: number = w - left - right;
    const chartH: number = h - top - bottom;

    this.ctx.strokeStyle = '#E2E8F0';
    this.ctx.lineWidth = 1;
    for (let i = 0; i <= 4; i++) {
      const y: number = top + (chartH * i) / 4;
      this.ctx.beginPath();
      this.ctx.moveTo(left, y);
      this.ctx.lineTo(w - right, y);
      this.ctx.stroke();
    }

    if (this.wpmData.length === 0 && this.accData.length === 0) {
      this.ctx.fillStyle = '#94A3B8';
      this.ctx.font = '14px sans-serif';
      this.ctx.textAlign = 'center';
      this.ctx.fillText('暂无趋势数据', w / 2, h / 2);
      return;
    }

    this.drawSeries(this.wpmData, '#6366F1', true, left, top, chartW, chartH);
    this.drawSeries(this.accData, '#10B981', false, left, top, chartW, chartH);
  }

  private drawSeries(values: number[], color: string, normalize: boolean,
    left: number, top: number, chartW: number, chartH: number): void {
    if (values.length === 0) {
      return;
    }
    const max: number = normalize ? this.maxOf(values, 1) : 100;
    this.ctx.strokeStyle = color;
    this.ctx.fillStyle = color;
    this.ctx.lineWidth = 2;
    this.ctx.beginPath();
    for (let i = 0; i < values.length; i++) {
      const x: number = values.length > 1 ? left + (chartW * i) / (values.length - 1) : left + chartW / 2;
      const ratio: number = Math.min(1, values[i] / max);
      const y: number = top + chartH - ratio * chartH;
      if (i === 0) {
        this.ctx.moveTo(x, y);
      } else {
        this.ctx.lineTo(x, y);
      }
    }
    this.ctx.stroke();
    for (let i = 0; i < values.length; i++) {
      const x: number = values.length > 1 ? left + (chartW * i) / (values.length - 1) : left + chartW / 2;
      const ratio: number = Math.min(1, values[i] / max);
      const y: number = top + chartH - ratio * chartH;
      this.ctx.beginPath();
      this.ctx.arc(x, y, 3, 0, Math.PI * 2);
      this.ctx.fill();
    }
    this.ctx.font = '10px sans-serif';
    this.ctx.textAlign = 'left';
    this.ctx.fillText(`${Math.round(max)}`, 4, top + 10);
  }

  build() {
    Column() {
      Canvas(this.ctx)
        .width('100%')
        .height(180)
        .onReady(() => {
          this.ready = true;
          this.draw();
        })

      Row() {
        Row()
          .width(10)
          .height(10)
          .borderRadius(5)
          .backgroundColor('#6366F1')
        Text('WPM 速度')
          .fontSize(11)
          .fontColor('#64748B')
          .margin({ left: 4 })
        Row()
          .width(10)
          .height(10)
          .borderRadius(5)
          .backgroundColor('#10B981')
          .margin({ left: 14 })
        Text('准确率')
          .fontSize(11)
          .fontColor('#64748B')
          .margin({ left: 4 })
        Blank()
        Text(`共 ${this.wpmData.length} 次记录`)
          .fontSize(11)
          .fontColor('#94A3B8')
      }
      .width('100%')
      .padding({ top: 4 })
    }
    .width('100%')
  }
}
