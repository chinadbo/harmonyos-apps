export interface TrendPointItem {
  label: string;
  value: number;
}

@Component
export struct TrendLine {
  @Prop @Watch('onDataChange') points: TrendPointItem[] = [];
  @Prop chartHeight: number = 180;
  @Prop lineColor: string = '#2E9B8A';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onDataChange(propName: string): void {
    if (this.ready) {
      this.draw();
    }
  }

  private draw(): void {
    if (!this.ready) {
      return;
    }
    const ctx: CanvasRenderingContext2D = this.ctx;
    const w: number = ctx.width;
    const h: number = ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    ctx.clearRect(0, 0, w, h);

    const left: number = 26;
    const right: number = 14;
    const top: number = 16;
    const bottom: number = 26;
    const chartW: number = w - left - right;
    const chartH: number = h - top - bottom;
    const n: number = this.points.length;

    if (n === 0) {
      ctx.fillStyle = '#9AA8AB';
      ctx.font = '13px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText('暂无趋势数据', w / 2, h / 2);
      return;
    }

    let maxVal: number = 1;
    for (let i = 0; i < n; i++) {
      if (this.points[i].value > maxVal) {
        maxVal = this.points[i].value;
      }
    }

    // 横向网格线与刻度
    ctx.lineWidth = 1;
    for (let g = 0; g <= 3; g++) {
      const gy: number = top + chartH * g / 3;
      ctx.beginPath();
      ctx.strokeStyle = '#E6EEEC';
      ctx.moveTo(left, gy);
      ctx.lineTo(w - right, gy);
      ctx.stroke();

      ctx.fillStyle = '#A5B2B5';
      ctx.font = '10px sans-serif';
      ctx.textAlign = 'right';
      ctx.textBaseline = 'middle';
      const tick: number = Math.round(maxVal * (3 - g) / 3);
      ctx.fillText(tick.toString(), left - 5, gy);
    }

    const xs: number[] = [];
    const ys: number[] = [];
    const stepX: number = n > 1 ? chartW / (n - 1) : 0;
    const baseY: number = h - bottom;
    for (let i = 0; i < n; i++) {
      const x: number = n > 1 ? left + stepX * i : left + chartW / 2;
      const y: number = baseY - (this.points[i].value / maxVal) * chartH;
      xs.push(x);
      ys.push(y);
    }

    // 折线下方淡色填充
    ctx.beginPath();
    ctx.moveTo(xs[0], baseY);
    for (let i = 0; i < n; i++) {
      ctx.lineTo(xs[i], ys[i]);
    }
    ctx.lineTo(xs[n - 1], baseY);
    ctx.closePath();
    ctx.fillStyle = 'rgba(46, 155, 138, 0.10)';
    ctx.fill();

    // 折线
    ctx.beginPath();
    ctx.strokeStyle = this.lineColor;
    ctx.lineWidth = 2;
    ctx.moveTo(xs[0], ys[0]);
    for (let i = 1; i < n; i++) {
      ctx.lineTo(xs[i], ys[i]);
    }
    ctx.stroke();

    // 数据点
    for (let i = 0; i < n; i++) {
      ctx.beginPath();
      ctx.fillStyle = this.lineColor;
      ctx.arc(xs[i], ys[i], i === n - 1 ? 3.5 : 2.2, 0, Math.PI * 2);
      ctx.fill();
    }

    // X 轴日期标签（抽稀显示）
    const labelEvery: number = Math.max(1, Math.ceil(n / 6));
    ctx.fillStyle = '#7C8B8F';
    ctx.font = '10px sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'top';
    for (let i = 0; i < n; i++) {
      if (i % labelEvery === 0 || i === n - 1) {
        ctx.fillText(this.points[i].label, xs[i], h - bottom + 7);
      }
    }
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(this.chartHeight)
      .onReady(() => {
        this.ready = true;
        this.draw();
      })
  }
}
