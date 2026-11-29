import { Theme } from '../common/Theme';

/**
 * Canvas 2D line chart (one or two series) with grid, axis labels,
 * a gradient fill under the primary series and data point markers.
 */
@Component
export struct LineChart {
  @Prop @Watch('onDataChange') series1: number[] = [];
  @Prop series2: number[] = [];
  @Prop labels: string[] = [];
  @Prop color1: string = Theme.bpColor;
  @Prop color2: string = Theme.primary;
  @Prop unit: string = '';
  @Prop name1: string = '';
  @Prop name2: string = '';
  @Prop showSecond: boolean = false;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onDataChange(): void {
    this.redraw();
  }

  private redraw(): void {
    if (!this.ready) {
      return;
    }
    this.drawChart();
  }

  private drawChart(): void {
    const ctx: CanvasRenderingContext2D = this.ctx;
    const w: number = ctx.width;
    const h: number = ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    ctx.clearRect(0, 0, w, h);

    const padLeft: number = 40;
    const padRight: number = 12;
    const padTop: number = 16;
    const padBottom: number = 26;
    const chartW: number = w - padLeft - padRight;
    const chartH: number = h - padTop - padBottom;
    if (chartW <= 0 || chartH <= 0) {
      return;
    }

    const n: number = this.series1.length;
    if (n === 0) {
      ctx.fillStyle = Theme.textMuted;
      ctx.font = '13px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('暂无数据', w / 2, h / 2);
      return;
    }

    let minV: number = this.series1[0];
    let maxV: number = this.series1[0];
    for (let i = 0; i < n; i++) {
      if (this.series1[i] < minV) {
        minV = this.series1[i];
      }
      if (this.series1[i] > maxV) {
        maxV = this.series1[i];
      }
    }
    if (this.showSecond) {
      for (let i = 0; i < this.series2.length; i++) {
        if (this.series2[i] < minV) {
          minV = this.series2[i];
        }
        if (this.series2[i] > maxV) {
          maxV = this.series2[i];
        }
      }
    }

    let span: number = maxV - minV;
    if (span < 1) {
      span = 1;
    }
    let lo: number = minV - span * 0.15;
    const hi: number = maxV + span * 0.15;
    if (lo < 0) {
      lo = 0;
    }
    const range: number = hi - lo <= 0 ? 1 : hi - lo;

    const xOf = (index: number): number => {
      return n === 1 ? padLeft + chartW / 2 : padLeft + chartW * index / (n - 1);
    };
    const yOf = (value: number): number => {
      return padTop + chartH - (value - lo) / range * chartH;
    };

    // Grid + y axis labels
    const gridCount: number = 4;
    ctx.font = '10px sans-serif';
    ctx.textAlign = 'right';
    ctx.textBaseline = 'middle';
    for (let g = 0; g <= gridCount; g++) {
      const y: number = padTop + chartH * g / gridCount;
      ctx.beginPath();
      ctx.strokeStyle = Theme.border;
      ctx.lineWidth = 1;
      ctx.moveTo(padLeft, y);
      ctx.lineTo(padLeft + chartW, y);
      ctx.stroke();
      const value: number = hi - range * g / gridCount;
      ctx.fillStyle = Theme.textMuted;
      ctx.fillText(this.formatAxis(value), padLeft - 6, y);
    }

    // X axis labels (first / last)
    ctx.textBaseline = 'alphabetic';
    ctx.fillStyle = Theme.textMuted;
    if (this.labels.length > 0) {
      ctx.textAlign = 'left';
      ctx.fillText(this.labels[0], padLeft, h - 8);
    }
    if (this.labels.length > 1) {
      ctx.textAlign = 'right';
      ctx.fillText(this.labels[this.labels.length - 1], padLeft + chartW, h - 8);
    }

    // Gradient fill under primary series
    const gradient: CanvasGradient = ctx.createLinearGradient(0, padTop, 0, padTop + chartH);
    gradient.addColorStop(0, this.hexToRgba(this.color1, 0.26));
    gradient.addColorStop(1, this.hexToRgba(this.color1, 0.02));
    ctx.beginPath();
    ctx.moveTo(xOf(0), yOf(this.series1[0]));
    for (let i = 1; i < n; i++) {
      ctx.lineTo(xOf(i), yOf(this.series1[i]));
    }
    ctx.lineTo(xOf(n - 1), padTop + chartH);
    ctx.lineTo(xOf(0), padTop + chartH);
    ctx.closePath();
    ctx.fillStyle = gradient;
    ctx.fill();

    // Series lines + points
    this.drawSeries(this.series1, this.color1, xOf, yOf);
    if (this.showSecond && this.series2.length > 0) {
      this.drawSeries(this.series2, this.color2, xOf, yOf);
    }
  }

  private drawSeries(data: number[], color: string,
    xOf: (index: number) => number, yOf: (value: number) => number): void {
    const ctx: CanvasRenderingContext2D = this.ctx;
    if (data.length === 0) {
      return;
    }
    ctx.beginPath();
    ctx.strokeStyle = color;
    ctx.lineWidth = 2.5;
    ctx.lineJoin = 'round';
    ctx.lineCap = 'round';
    for (let i = 0; i < data.length; i++) {
      if (i === 0) {
        ctx.moveTo(xOf(i), yOf(data[i]));
      } else {
        ctx.lineTo(xOf(i), yOf(data[i]));
      }
    }
    ctx.stroke();

    ctx.fillStyle = color;
    for (let i = 0; i < data.length; i++) {
      ctx.beginPath();
      ctx.arc(xOf(i), yOf(data[i]), 2.6, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  private formatAxis(value: number): string {
    if (Math.abs(value) >= 100) {
      return `${Math.round(value)}`;
    }
    return `${Math.round(value * 10) / 10}`;
  }

  private hexToRgba(hex: string, alpha: number): string {
    let r: number = 59;
    let g: number = 130;
    let b: number = 246;
    if (hex.length >= 7) {
      r = Number.parseInt(hex.substring(1, 3), 16);
      g = Number.parseInt(hex.substring(3, 5), 16);
      b = Number.parseInt(hex.substring(5, 7), 16);
    }
    return `rgba(${r}, ${g}, ${b}, ${alpha})`;
  }

  @Builder
  legendItem(name: string, color: string) {
    Row({ space: 6 }) {
      Circle({ width: 9, height: 9 })
        .fill(color)
      Text(name)
        .fontSize(11)
        .fontColor(Theme.textSecondary)
    }
  }

  build() {
    Column({ space: 8 }) {
      Canvas(this.ctx)
        .width('100%')
        .height(200)
        .onReady(() => {
          this.ready = true;
          this.redraw();
        })
      Row({ space: 16 }) {
        if (this.name1.length > 0) {
          this.legendItem(this.name1, this.color1)
        }
        if (this.showSecond && this.name2.length > 0) {
          this.legendItem(this.name2, this.color2)
        }
        Blank()
        if (this.unit.length > 0) {
          Text(this.unit)
            .fontSize(11)
            .fontColor(Theme.textMuted)
        }
      }
      .width('100%')
    }
    .width('100%')
  }
}
