export interface OfferBarItem {
  company: string;
  base: number;
  bonus: number;
  stock: number;
}

interface LegendEntry {
  label: string;
  color: string;
}

const LEGEND_ITEMS: LegendEntry[] = [
  { label: 'base', color: '#3B6FB6' },
  { label: 'bonus', color: '#2E9E6B' },
  { label: 'stock', color: '#F5A623' }
];

@Component
export struct OfferBarChart {
  @Prop items: Array<OfferBarItem> = [];
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  aboutToAppear(): void {
    this.settings = new RenderingContextSettings(true);
    this.ctx = new CanvasRenderingContext2D(this.settings);
  }

  private truncateToWidth(ctx: CanvasRenderingContext2D, text: string, maxW: number): string {
    if (ctx.measureText(text).width <= maxW) {
      return text;
    }
    let s: string = text;
    while (s.length > 1 && ctx.measureText(s + '…').width > maxW) {
      s = s.substring(0, s.length - 1);
    }
    return s + '…';
  }

  private drawLegend(ctx: CanvasRenderingContext2D, y: number): void {
    const blockW: number = 10;
    const blockGap: number = 4;
    const itemGap: number = 14;
    ctx.font = '11vp sans-serif';
    let totalW: number = 0;
    for (let i = 0; i < LEGEND_ITEMS.length; i++) {
      totalW += blockW + blockGap + ctx.measureText(LEGEND_ITEMS[i].label).width;
      if (i < LEGEND_ITEMS.length - 1) {
        totalW += itemGap;
      }
    }
    let x: number = (ctx.width - totalW) / 2;
    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';
    for (let i = 0; i < LEGEND_ITEMS.length; i++) {
      ctx.fillStyle = LEGEND_ITEMS[i].color;
      ctx.fillRect(x, y - blockW / 2, blockW, blockW);
      x += blockW + blockGap;
      ctx.fillStyle = '#4B5563';
      ctx.fillText(LEGEND_ITEMS[i].label, x, y);
      x += ctx.measureText(LEGEND_ITEMS[i].label).width + itemGap;
    }
  }

  private draw(): void {
    const ctx: CanvasRenderingContext2D = this.ctx;
    const w: number = ctx.width;
    const h: number = ctx.height;
    ctx.clearRect(0, 0, w, h);
    if (w <= 0 || h <= 0) {
      return;
    }
    ctx.textBaseline = 'middle';
    if (this.items.length === 0) {
      ctx.fillStyle = '#9AA3AD';
      ctx.font = '14vp sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('暂无 Offer 数据', w / 2, h / 2);
      return;
    }
    const legendH: number = 24;
    const topPad: number = 4;
    const labelW: number = 72;
    const rightW: number = 58;
    const barX: number = labelW + 4;
    const barAreaW: number = Math.max(10, w - barX - rightW - 4);
    const chartH: number = Math.max(20, h - legendH - topPad);
    const count: number = this.items.length;
    const rowH: number = chartH / count;
    const barH: number = Math.min(14, Math.max(5, rowH - 10));
    let maxTotal: number = 1;
    for (let i = 0; i < count; i++) {
      const it: OfferBarItem = this.items[i];
      const t: number = it.base + it.bonus + it.stock;
      if (t > maxTotal) {
        maxTotal = t;
      }
    }
    for (let i = 0; i < count; i++) {
      const it: OfferBarItem = this.items[i];
      const total: number = it.base + it.bonus + it.stock;
      const cy: number = topPad + rowH * i + rowH / 2;
      const barY: number = cy - barH / 2;
      ctx.font = '12vp sans-serif';
      ctx.textAlign = 'left';
      ctx.fillStyle = '#2F3542';
      const name: string = this.truncateToWidth(ctx, it.company, labelW);
      ctx.fillText(name, 0, cy);
      const segmentW: number = barAreaW * total / maxTotal;
      let sx: number = barX;
      const baseW: number = total > 0 ? segmentW * it.base / total : 0;
      const bonusW: number = total > 0 ? segmentW * it.bonus / total : 0;
      const stockW: number = total > 0 ? segmentW * it.stock / total : 0;
      if (baseW > 0) {
        ctx.fillStyle = '#3B6FB6';
        ctx.fillRect(sx, barY, baseW, barH);
        sx += baseW;
      }
      if (bonusW > 0) {
        ctx.fillStyle = '#2E9E6B';
        ctx.fillRect(sx, barY, bonusW, barH);
        sx += bonusW;
      }
      if (stockW > 0) {
        ctx.fillStyle = '#F5A623';
        ctx.fillRect(sx, barY, stockW, barH);
      }
      ctx.font = '11vp sans-serif';
      ctx.textAlign = 'right';
      ctx.fillStyle = '#4B5563';
      ctx.fillText(total.toFixed(1) + ' 万', w, cy);
    }
    this.drawLegend(ctx, h - legendH / 2);
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(220)
      .onReady(() => {
        this.draw();
      })
  }
}
