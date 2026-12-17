import { JOB_STAGE_LABELS } from '../model/Enums';

@Component
export struct FunnelChart {
  @Prop counts: number[] = [];
  @Prop total: number = 0;
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  aboutToAppear(): void {
    this.settings = new RenderingContextSettings(true);
    this.ctx = new CanvasRenderingContext2D(this.settings);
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
    if (this.total <= 0) {
      ctx.fillStyle = '#9AA3AD';
      ctx.font = '14vp sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('暂无投递数据', w / 2, h / 2);
      return;
    }
    const rowCount: number = 8;
    const rowH: number = h / rowCount;
    const labelW: number = 56;
    const rightW: number = 60;
    const barX: number = labelW + 2;
    const barAreaW: number = Math.max(0, w - labelW - rightW - 4);
    const barH: number = Math.min(14, Math.max(6, rowH - 14));
    let maxCount: number = 1;
    for (let i = 0; i < this.counts.length; i++) {
      if (this.counts[i] > maxCount) {
        maxCount = this.counts[i];
      }
    }
    for (let i = 0; i < rowCount; i++) {
      const count: number = i < this.counts.length ? this.counts[i] : 0;
      const label: string = i < JOB_STAGE_LABELS.length ? JOB_STAGE_LABELS[i] : '';
      const cy: number = rowH * i + rowH / 2;
      ctx.textAlign = 'left';
      ctx.fillStyle = '#4B5563';
      ctx.font = '12vp sans-serif';
      ctx.fillText(label, 0, cy);
      const barY: number = cy - barH / 2;
      ctx.fillStyle = '#ECEFF3';
      ctx.fillRect(barX, barY, barAreaW, barH);
      const barW: number = barAreaW * count / maxCount;
      if (barW > 0) {
        ctx.fillStyle = count === maxCount ? '#F5A623' : '#3B6FB6';
        ctx.fillRect(barX, barY, barW, barH);
      }
      const pct: number = Math.round(count / this.total * 100);
      ctx.textAlign = 'right';
      ctx.fillStyle = '#4B5563';
      ctx.font = '11vp sans-serif';
      ctx.fillText(count + ' ' + pct + '%', w, cy);
    }
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(240)
      .onReady(() => {
        this.draw();
      })
  }
}
