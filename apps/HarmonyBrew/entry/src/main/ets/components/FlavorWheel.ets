import { SCORE_DIMENSIONS } from '../model/BrewSession';

// 深咖主题 Canvas 配色
const C_BRAND: string = '#4E342E';
const C_ACCENT: string = '#FFB300';
const C_GRID: string = '#BCAAA4';
const C_TEXT: string = '#6D5B54';

@Component
export struct FlavorWheel {
  @Prop @Watch('onDataChange') scores: number[] = [];
  @Prop @Watch('onDataChange') labels: string[] = SCORE_DIMENSIONS;
  @Prop size: number = 260;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;
  @State private width: number = 260;
  @State private height: number = 260;

  private onDataChange(): void {
    if (this.ready) {
      this.draw();
    }
  }

  build() {
    Canvas(this.ctx)
      .width(this.size)
      .height(this.size)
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

  private valueAt(index: number): number {
    if (index < this.scores.length) {
      const v: number = this.scores[index];
      if (v < 0) {
        return 0;
      }
      return v > 10 ? 10 : v;
    }
    return 0;
  }

  private point(cx: number, cy: number, radius: number, index: number, total: number): number[] {
    const angle: number = -Math.PI / 2 + (Math.PI * 2 * index) / total;
    return [cx + radius * Math.cos(angle), cy + radius * Math.sin(angle)];
  }

  private draw(): void {
    if (!this.ready || this.width <= 0 || this.height <= 0) {
      return;
    }
    const ctx: CanvasRenderingContext2D = this.ctx;
    const total: number = 5;
    const cx: number = this.width / 2;
    const cy: number = this.height / 2;
    const maxRadius: number = Math.min(this.width, this.height) * 0.34;

    ctx.clearRect(0, 0, this.width, this.height);

    // 背景网格（4 层五边形）
    const levels: number = 4;
    for (let level = 1; level <= levels; level++) {
      const radius: number = (maxRadius * level) / levels;
      ctx.beginPath();
      for (let i = 0; i < total; i++) {
        const p: number[] = this.point(cx, cy, radius, i, total);
        if (i === 0) {
          ctx.moveTo(p[0], p[1]);
        } else {
          ctx.lineTo(p[0], p[1]);
        }
      }
      ctx.closePath();
      ctx.strokeStyle = C_GRID;
      ctx.lineWidth = level === levels ? 1.6 : 0.8;
      ctx.stroke();
    }

    // 轴线
    for (let i = 0; i < total; i++) {
      const p: number[] = this.point(cx, cy, maxRadius, i, total);
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.lineTo(p[0], p[1]);
      ctx.strokeStyle = C_GRID;
      ctx.lineWidth = 0.8;
      ctx.stroke();
    }

    // 数据多边形
    ctx.beginPath();
    for (let i = 0; i < total; i++) {
      const ratio: number = this.valueAt(i) / 10;
      const p: number[] = this.point(cx, cy, maxRadius * ratio, i, total);
      if (i === 0) {
        ctx.moveTo(p[0], p[1]);
      } else {
        ctx.lineTo(p[0], p[1]);
      }
    }
    ctx.closePath();
    ctx.fillStyle = 'rgba(255, 179, 0, 0.42)';
    ctx.fill();
    ctx.strokeStyle = C_ACCENT;
    ctx.lineWidth = 2.2;
    ctx.stroke();

    // 数据点
    for (let i = 0; i < total; i++) {
      const ratio: number = this.valueAt(i) / 10;
      const p: number[] = this.point(cx, cy, maxRadius * ratio, i, total);
      ctx.beginPath();
      ctx.arc(p[0], p[1], 3.6, 0, Math.PI * 2);
      ctx.fillStyle = C_BRAND;
      ctx.fill();
    }

    // 维度标签
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.font = '12px sans-serif';
    for (let i = 0; i < total; i++) {
      const p: number[] = this.point(cx, cy, maxRadius + 20, i, total);
      const label: string = i < this.labels.length ? this.labels[i] : '';
      ctx.fillStyle = C_TEXT;
      ctx.fillText(label, p[0], p[1]);
    }
  }
}
