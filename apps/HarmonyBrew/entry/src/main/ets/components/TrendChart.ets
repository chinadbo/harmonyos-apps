const C_BRAND: string = '#4E342E';
const C_ACCENT: string = '#FFB300';
const C_GRID: string = '#BCAAA4';
const C_TEXT: string = '#6D5B54';
const C_AREA: string = 'rgba(255, 179, 0, 0.16)';

@Component
export struct TrendChart {
  @Prop @Watch('onDataChange') scores: number[] = [];
  @Prop @Watch('onDataChange') labels: string[] = [];
  @Prop chartHeight: number = 190;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;
  @State private width: number = 320;
  @State private height: number = 190;

  private onDataChange(): void {
    if (this.ready) {
      this.draw();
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
      .onAreaChange((_oldValue, newValue) => {
        this.width = Number(newValue.width);
        this.height = Number(newValue.height);
        if (this.ready) {
          this.draw();
        }
      })
  }

  private clampScore(v: number): number {
    if (v < 0) {
      return 0;
    }
    if (v > 10) {
      return 10;
    }
    return v;
  }

  private draw(): void {
    if (!this.ready || this.width <= 0 || this.height <= 0) {
      return;
    }
    const ctx: CanvasRenderingContext2D = this.ctx;
    ctx.clearRect(0, 0, this.width, this.height);

    if (this.scores.length === 0) {
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.font = '14px sans-serif';
      ctx.fillStyle = C_TEXT;
      ctx.fillText('暂无评分数据', this.width / 2, this.height / 2);
      return;
    }

    const padLeft: number = 30;
    const padRight: number = 14;
    const padTop: number = 14;
    const padBottom: number = 26;
    const plotW: number = this.width - padLeft - padRight;
    const plotH: number = this.height - padTop - padBottom;

    const yOf = (score: number): number => {
      return padTop + plotH * (1 - this.clampScore(score) / 10);
    };
    const xOf = (index: number, count: number): number => {
      if (count <= 1) {
        return padLeft + plotW / 2;
      }
      return padLeft + (plotW * index) / (count - 1);
    };

    // 水平网格 + y 轴刻度
    ctx.font = '10px sans-serif';
    ctx.textAlign = 'right';
    ctx.textBaseline = 'middle';
    const gridValues: number[] = [0, 2, 4, 6, 8, 10];
    gridValues.forEach((gv: number) => {
      const y: number = yOf(gv);
      ctx.beginPath();
      ctx.moveTo(padLeft, y);
      ctx.lineTo(this.width - padRight, y);
      ctx.strokeStyle = C_GRID;
      ctx.lineWidth = 0.6;
      ctx.stroke();
      ctx.fillStyle = C_TEXT;
      ctx.fillText('' + gv, padLeft - 6, y);
    });

    const count: number = this.scores.length;

    // 面积填充
    ctx.beginPath();
    ctx.moveTo(xOf(0, count), yOf(this.scores[0]));
    for (let i = 1; i < count; i++) {
      ctx.lineTo(xOf(i, count), yOf(this.scores[i]));
    }
    ctx.lineTo(xOf(count - 1, count), padTop + plotH);
    ctx.lineTo(xOf(0, count), padTop + plotH);
    ctx.closePath();
    ctx.fillStyle = C_AREA;
    ctx.fill();

    // 折线
    ctx.beginPath();
    for (let i = 0; i < count; i++) {
      const x: number = xOf(i, count);
      const y: number = yOf(this.scores[i]);
      if (i === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }
    }
    ctx.strokeStyle = C_ACCENT;
    ctx.lineWidth = 2.2;
    ctx.stroke();

    // 数据点
    for (let i = 0; i < count; i++) {
      const x: number = xOf(i, count);
      const y: number = yOf(this.scores[i]);
      ctx.beginPath();
      ctx.arc(x, y, 3.2, 0, Math.PI * 2);
      ctx.fillStyle = C_BRAND;
      ctx.fill();
    }

    // x 轴标签（首、中、尾）
    ctx.textAlign = 'center';
    ctx.textBaseline = 'top';
    ctx.font = '10px sans-serif';
    ctx.fillStyle = C_TEXT;
    const labelIndexes: number[] = [];
    if (count === 1) {
      labelIndexes.push(0);
    } else {
      labelIndexes.push(0);
      if (count > 2) {
        labelIndexes.push(Math.floor((count - 1) / 2));
      }
      labelIndexes.push(count - 1);
    }
    labelIndexes.forEach((idx: number) => {
      const label: string = idx < this.labels.length ? this.labels[idx] : '';
      ctx.fillText(label, xOf(idx, count), padTop + plotH + 6);
    });
  }
}
