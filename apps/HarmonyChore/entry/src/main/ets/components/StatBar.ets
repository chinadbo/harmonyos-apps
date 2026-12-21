export interface BarItem {
  label: string;
  value: number;
  color: string;
}

@Component
export struct StatBar {
  @Prop @Watch('onDataChange') items: BarItem[] = [];
  @Prop chartHeight: number = 200;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onDataChange(propName: string): void {
    if (this.ready) {
      this.draw();
    }
  }

  private shortLabel(label: string): string {
    if (label.length > 4) {
      return label.substring(0, 3) + '…';
    }
    return label;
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

    const left: number = 28;
    const right: number = 14;
    const top: number = 26;
    const bottom: number = 32;
    const chartW: number = w - left - right;
    const chartH: number = h - top - bottom;
    const n: number = this.items.length;

    let maxVal: number = 0;
    for (let i = 0; i < n; i++) {
      if (this.items[i].value > maxVal) {
        maxVal = this.items[i].value;
      }
    }

    if (n === 0 || maxVal <= 0) {
      ctx.fillStyle = '#9AA8AB';
      ctx.font = '13px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText('暂无打卡数据', w / 2, h / 2);
      return;
    }

    // 网格线与刻度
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

    const slot: number = chartW / n;
    const barW: number = Math.min(30, slot * 0.5);

    for (let i = 0; i < n; i++) {
      const item: BarItem = this.items[i];
      const barH: number = item.value <= 0 ? 0 : (item.value / maxVal) * chartH;
      const x: number = left + slot * i + (slot - barW) / 2;
      const y: number = h - bottom - barH;

      ctx.fillStyle = '#F0F5F4';
      ctx.fillRect(x, top, barW, chartH);

      if (barH > 0) {
        ctx.fillStyle = item.color;
        ctx.fillRect(x, y, barW, barH);
      }

      ctx.fillStyle = '#1F2A2E';
      ctx.font = '12px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'bottom';
      ctx.fillText(item.value.toString(), x + barW / 2, y - 4);

      ctx.fillStyle = '#7C8B8F';
      ctx.font = '11px sans-serif';
      ctx.textBaseline = 'top';
      ctx.fillText(this.shortLabel(item.label), x + barW / 2, h - bottom + 8);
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
