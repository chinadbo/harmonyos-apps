import { SpeedAnalyzer, SpeedRating } from '../core/SpeedAnalyzer';

/**
 * SpeedGauge —— Canvas 环形语速指示
 * 270° 圆弧映射 0–360 字/分；圆环内的文案用 Text 叠放，保证字体清晰。
 */
const MAX_CPM: number = 360;
const RING_BG: string = '#2B3247';
const RING_INNER: string = '#232838';
const BAND_COLOR: string = 'rgba(255, 180, 84, 0.18)';
const COLOR_IDLE: string = '#4A5163';
const COLOR_SLOW: string = '#FFC24B';
const COLOR_COMFORT: string = '#52D68A';
const COLOR_FAST: string = '#FFC24B';
const COLOR_RUSHED: string = '#FF6B6B';

@Component
export struct SpeedGauge {
  @Prop @Watch('redraw') cpm: number = 0;
  @Prop size: number = 176;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  private rating(): SpeedRating {
    return SpeedAnalyzer.rate(this.cpm);
  }

  private ratingColor(): string {
    if (this.cpm <= 0) {
      return COLOR_IDLE;
    }
    const level: number = this.rating().level;
    if (level === 2) {
      return COLOR_COMFORT;
    }
    if (level === 4) {
      return COLOR_RUSHED;
    }
    if (level === 0) {
      return COLOR_SLOW;
    }
    return COLOR_FAST;
  }

  redraw(): void {
    this.draw();
  }

  private draw(): void {
    const ctx: CanvasRenderingContext2D = this.context;
    const size: number = this.size;
    if (ctx.width <= 0 || ctx.height <= 0) {
      return;
    }
    ctx.clearRect(0, 0, size, size);

    const cx: number = size / 2;
    const cy: number = size / 2;
    const radius: number = size / 2 - Math.max(14, size * 0.09);
    const start: number = Math.PI * 0.75;
    const sweep: number = Math.PI * 1.5;
    const lineWidth: number = Math.max(9, size * 0.075);

    ctx.lineCap = 'round';

    // 内圈装饰
    ctx.lineWidth = 1;
    ctx.strokeStyle = RING_INNER;
    ctx.beginPath();
    ctx.arc(cx, cy, radius - lineWidth - 6, 0, Math.PI * 2);
    ctx.stroke();

    // 底环
    ctx.lineWidth = lineWidth;
    ctx.strokeStyle = RING_BG;
    ctx.beginPath();
    ctx.arc(cx, cy, radius, start, start + sweep);
    ctx.stroke();

    // 舒适区提示（180–260 字/分）
    ctx.strokeStyle = BAND_COLOR;
    ctx.beginPath();
    ctx.arc(cx, cy, radius, start + sweep * (180 / MAX_CPM), start + sweep * (260 / MAX_CPM));
    ctx.stroke();

    // 当前语速进度
    const ratio: number = Math.min(1, Math.max(0, this.cpm / MAX_CPM));
    if (ratio > 0) {
      ctx.strokeStyle = this.ratingColor();
      ctx.beginPath();
      ctx.arc(cx, cy, radius, start, start + sweep * ratio);
      ctx.stroke();
    }

    // 刻度：0 / 180 / 260 / 360
    const ticks: number[] = [0, 180, 260, 360];
    ctx.lineWidth = 2;
    for (let i = 0; i < ticks.length; i++) {
      const angle: number = start + sweep * (ticks[i] / MAX_CPM);
      const inner: number = radius - lineWidth / 2 - 4;
      const outer: number = radius + lineWidth / 2 + 4;
      ctx.strokeStyle = ticks[i] >= 180 && ticks[i] <= 260 ? '#FFB454' : RING_BG;
      ctx.beginPath();
      ctx.moveTo(cx + Math.cos(angle) * inner, cy + Math.sin(angle) * inner);
      ctx.lineTo(cx + Math.cos(angle) * outer, cy + Math.sin(angle) * outer);
      ctx.stroke();
    }
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Canvas(this.context)
        .width(this.size)
        .height(this.size)
        .onReady(() => {
          this.draw();
        })

      Column({ space: 2 }) {
        Text(this.cpm > 0 ? `${this.cpm}` : '--')
          .fontSize(38)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('字/分')
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
        Text(this.cpm > 0 ? this.rating().label : '暂无数据')
          .fontSize(12)
          .fontColor(this.ratingColor())
          .padding({ left: 10, right: 10, top: 3, bottom: 3 })
          .backgroundColor($r('app.color.bg_surface'))
          .borderRadius(10)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width(this.size)
    .height(this.size)
  }
}
