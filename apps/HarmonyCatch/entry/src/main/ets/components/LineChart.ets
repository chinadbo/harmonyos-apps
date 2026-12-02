import { FormatUtils } from '../utils/FormatUtils';

@Component
export struct LineChart {
  @Prop @Watch('redraw') values: number[] = [];
  @Prop @Watch('redraw') labels: string[] = [];
  @Prop chartWidth: number = 300;
  @Prop chartHeight: number = 180;
  @Prop color: string = '#2F7E86';
  @Prop fillColor: string = 'rgba(47, 126, 134, 0.14)';
  @Prop unit: string = '';
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  redraw(): void {
    if (this.ready) {
      this.draw();
    }
  }

  build() {
    Canvas(this.ctx)
      .width(this.chartWidth)
      .height(this.chartHeight)
      .onReady(() => {
        this.ready = true;
        this.draw();
      })
      .onAreaChange(() => {
        this.redraw();
      })
  }

  private draw(): void {
    const width = this.chartWidth;
    const height = this.chartHeight;
    const left = 30;
    const right = 12;
    const top = 14;
    const bottom = 22;
    const plotW = width - left - right;
    const plotH = height - top - bottom;
    const ctx = this.ctx;
    ctx.clearRect(0, 0, width, height);

    const n = this.values.length;
    if (n === 0) {
      ctx.font = '13px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillStyle = '#A9BABF';
      ctx.fillText('暂无数据', width / 2, height / 2);
      return;
    }

    let max = 0;
    for (let i = 0; i < n; i++) {
      if (this.values[i] > max) {
        max = this.values[i];
      }
    }
    if (max <= 0) {
      max = 1;
    }
    max = Math.ceil(max);

    ctx.font = '10px sans-serif';
    for (let g = 0; g <= 4; g++) {
      const y = top + plotH - g / 4 * plotH;
      ctx.beginPath();
      ctx.moveTo(left, y);
      ctx.lineTo(left + plotW, y);
      ctx.strokeStyle = 'rgba(47, 126, 134, 0.10)';
      ctx.lineWidth = 1;
      ctx.stroke();
      ctx.textAlign = 'right';
      ctx.textBaseline = 'middle';
      ctx.fillStyle = '#A9BABF';
      ctx.fillText(FormatUtils.fmtNumber(max * g / 4), left - 6, y);
    }

    ctx.beginPath();
    for (let i = 0; i < n; i++) {
      const px = this.xAt(i, n, left, plotW);
      const py = this.yAt(this.values[i], max, top, plotH);
      if (i === 0) {
        ctx.moveTo(px, py);
      } else {
        ctx.lineTo(px, py);
      }
    }
    ctx.lineTo(this.xAt(n - 1, n, left, plotW), top + plotH);
    ctx.lineTo(this.xAt(0, n, left, plotW), top + plotH);
    ctx.closePath();
    ctx.fillStyle = this.fillColor;
    ctx.fill();

    ctx.beginPath();
    for (let i = 0; i < n; i++) {
      const px = this.xAt(i, n, left, plotW);
      const py = this.yAt(this.values[i], max, top, plotH);
      if (i === 0) {
        ctx.moveTo(px, py);
      } else {
        ctx.lineTo(px, py);
      }
    }
    ctx.strokeStyle = this.color;
    ctx.lineWidth = 2.5;
    ctx.stroke();

    for (let i = 0; i < n; i++) {
      const px = this.xAt(i, n, left, plotW);
      const py = this.yAt(this.values[i], max, top, plotH);
      ctx.beginPath();
      ctx.arc(px, py, 3, 0, Math.PI * 2);
      ctx.fillStyle = this.color;
      ctx.fill();
      ctx.beginPath();
      ctx.arc(px, py, 1.4, 0, Math.PI * 2);
      ctx.fillStyle = '#FFFFFF';
      ctx.fill();
    }

    const indexes: number[] = this.labelIndexes(n);
    ctx.textAlign = 'center';
    ctx.textBaseline = 'top';
    ctx.fillStyle = '#A9BABF';
    for (let k = 0; k < indexes.length; k++) {
      const idx = indexes[k];
      if (idx < this.labels.length) {
        ctx.fillText(this.labels[idx], this.xAt(idx, n, left, plotW), height - bottom + 7);
      }
    }
  }

  private labelIndexes(n: number): number[] {
    const list: number[] = [];
    if (n <= 4) {
      for (let i = 0; i < n; i++) {
        list.push(i);
      }
      return list;
    }
    list.push(0);
    list.push(Math.round((n - 1) / 3));
    list.push(Math.round(2 * (n - 1) / 3));
    list.push(n - 1);
    return list;
  }

  private xAt(index: number, count: number, left: number, plotW: number): number {
    if (count <= 1) {
      return left + plotW / 2;
    }
    return left + index * plotW / (count - 1);
  }

  private yAt(value: number, max: number, top: number, plotH: number): number {
    const safe = Math.max(0, Math.min(max, value));
    return top + plotH - safe / max * plotH;
  }
}
