@Component
export struct RentBarChart {
  @Prop months: string[] = [];
  @Prop dueValues: number[] = [];
  @Prop paidValues: number[] = [];
  @State rev: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  aboutToAppear(): void {
    this.settings = new RenderingContextSettings(true);
    this.ctx = new CanvasRenderingContext2D(this.settings);
  }

  refresh(): void {
    this.rev++;
    this.draw();
  }

  private shortMonth(period: string): string {
    const idx = period.lastIndexOf('-');
    if (idx >= 0 && idx < period.length - 1) {
      return period.substring(idx + 1);
    }
    return period;
  }

  private maxValue(): number {
    let max = 0;
    for (let i = 0; i < this.months.length; i++) {
      if (i < this.dueValues.length && this.dueValues[i] > max) {
        max = this.dueValues[i];
      }
      if (i < this.paidValues.length && this.paidValues[i] > max) {
        max = this.paidValues[i];
      }
    }
    return max > 1 ? max : 1;
  }

  private draw(): void {
    const ctx = this.ctx;
    const w = ctx.width;
    const h = ctx.height;
    ctx.clearRect(0, 0, w, h);

    const count = this.months.length;
    if (count === 0) {
      ctx.fillStyle = '#7A828C';
      ctx.font = '14vp sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText('暂无账单数据', w / 2, h / 2);
      return;
    }

    const left = 44;
    const right = 12;
    const top = 32;
    const bottom = 26;
    const chartW = w - left - right;
    const chartH = h - top - bottom;

    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';
    ctx.font = '11vp sans-serif';

    // Legend
    ctx.fillStyle = '#3B6FB6';
    ctx.fillRect(14, 10, 10, 10);
    ctx.fillStyle = '#7A828C';
    ctx.fillText('应收', 28, 15);
    ctx.fillStyle = '#2E9E6B';
    ctx.fillRect(68, 10, 10, 10);
    ctx.fillStyle = '#7A828C';
    ctx.fillText('已收', 82, 15);

    const max = this.maxValue();

    // Grid lines and y-axis labels
    ctx.strokeStyle = '#E8EBF0';
    ctx.lineWidth = 1;
    ctx.textAlign = 'right';
    for (let g = 0; g <= 3; g++) {
      const y = top + (chartH / 3) * g;
      ctx.beginPath();
      ctx.moveTo(left, y);
      ctx.lineTo(left + chartW, y);
      ctx.stroke();
      const tickVal = max * (3 - g) / 3;
      ctx.fillStyle = '#9AA3AD';
      ctx.fillText(tickVal.toFixed(0), left - 6, y);
    }

    // Bars
    const slot = chartW / count;
    const barW = slot / 3;
    const gap = Math.max(2, barW * 0.15);

    for (let i = 0; i < count; i++) {
      const due = i < this.dueValues.length ? this.dueValues[i] : 0;
      const paid = i < this.paidValues.length ? this.paidValues[i] : 0;
      const center = left + slot * i + slot / 2;
      const dueH = (due / max) * chartH;
      const paidH = (paid / max) * chartH;
      const dueX = center - barW - gap / 2;
      const paidX = center + gap / 2;
      const baseY = top + chartH;

      ctx.fillStyle = '#3B6FB6';
      ctx.fillRect(dueX, baseY - dueH, barW, dueH);

      if (paid < due && due > 0) {
        const shortH = ((due - paid) / max) * chartH;
        ctx.fillStyle = '#E5484D';
        ctx.fillRect(dueX, baseY - dueH, barW, shortH);
      }

      ctx.fillStyle = '#2E9E6B';
      ctx.fillRect(paidX, baseY - paidH, barW, paidH);

      ctx.fillStyle = '#7A828C';
      ctx.textAlign = 'center';
      ctx.fillText(this.shortMonth(this.months[i]), center, h - bottom / 2);
    }
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(200)
      .onReady(() => {
        this.draw();
      })
  }
}
