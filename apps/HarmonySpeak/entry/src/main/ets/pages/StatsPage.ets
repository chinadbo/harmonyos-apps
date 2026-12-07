import router from '@ohos.router';
import { AppStore } from '../store/AppStore';
import { Practice, practiceCpm } from '../model/PracticeModel';
import { FormatUtils } from '../core/FormatUtils';
import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { SpeedGauge } from '../components/SpeedGauge';

const CHART_DAYS: number = 30;

@Entry
@Component
struct StatsPage {
  @StorageProp('practices') @Watch('onPracticesChanged') practices: Practice[] = [];

  @State totalMs: number = 0;
  @State totalCount: number = 0;
  @State avgCpm: number = 0;
  @State avgMs: number = 0;
  @State activeDays: number = 0;
  @State todayMs: number = 0;
  @State weekCount: number = 0;
  @State dailyMinutes: number[] = [];
  @State dayLabels: string[] = [];

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  aboutToAppear(): void {
    this.init();
  }

  private async init(): Promise<void> {
    await AppStore.getInstance().init(getContext(this));
    this.rebuild();
  }

  private onPracticesChanged(): void {
    this.rebuild();
  }

  private rebuild(): void {
    const keys: string[] = FormatUtils.recentDayKeys(CHART_DAYS);
    const sums: number[] = [];
    const labels: string[] = [];
    for (let i = 0; i < keys.length; i++) {
      sums.push(0);
      labels.push(keys[i].substring(5));
    }

    const todayKey: string = keys[keys.length - 1];
    const weekStart: number = FormatUtils.startOfWeek();
    let total: number = 0;
    let count: number = 0;
    let today: number = 0;
    let week: number = 0;
    let cpmSum: number = 0;
    let cpmCount: number = 0;

    for (let i = 0; i < this.practices.length; i++) {
      const p: Practice = this.practices[i];
      const key: string = FormatUtils.dayKey(p.startedAt);
      const index: number = keys.indexOf(key);
      if (index < 0) {
        // 只统计最近 30 天
        continue;
      }
      sums[index] += p.durationMs;
      total += p.durationMs;
      count++;
      if (p.startedAt >= weekStart) {
        week++;
      }
      const cpm: number = practiceCpm(p);
      if (cpm > 0) {
        cpmSum += cpm;
        cpmCount++;
      }
    }

    let active: number = 0;
    const minutes: number[] = [];
    for (let i = 0; i < sums.length; i++) {
      if (sums[i] > 0) {
        active++;
      }
      minutes.push(Math.round((sums[i] / 60000) * 10) / 10);
    }
    const todayIndex: number = keys.indexOf(todayKey);
    today = todayIndex >= 0 ? sums[todayIndex] : 0;

    this.totalMs = total;
    this.totalCount = count;
    this.todayMs = today;
    this.weekCount = week;
    this.activeDays = active;
    this.avgMs = count > 0 ? Math.round(total / count) : 0;
    this.avgCpm = cpmCount > 0 ? Math.round(cpmSum / cpmCount) : 0;
    this.dailyMinutes = minutes;
    this.dayLabels = labels;
    this.draw();
  }

  // ------------------------- Canvas 折线 -------------------------

  private draw(): void {
    const ctx: CanvasRenderingContext2D = this.context;
    if (ctx.width <= 0 || ctx.height <= 0) {
      return;
    }
    const w: number = ctx.width;
    const h: number = ctx.height;
    ctx.clearRect(0, 0, w, h);

    const padL: number = 34;
    const padR: number = 10;
    const padT: number = 14;
    const padB: number = 22;
    const chartW: number = w - padL - padR;
    const chartH: number = h - padT - padB;
    const values: number[] = this.dailyMinutes;

    if (values.length === 0) {
      return;
    }

    let max: number = 0;
    for (let i = 0; i < values.length; i++) {
      if (values[i] > max) {
        max = values[i];
      }
    }
    if (max <= 0) {
      ctx.fillStyle = '#6B7387';
      ctx.font = '12px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('近 30 天还没有练习记录', w / 2, h / 2);
      ctx.textAlign = 'start';
      return;
    }
    max = Math.ceil(max);
    if (max < 5) {
      max = 5;
    }

    // 网格与纵轴
    ctx.lineWidth = 1;
    ctx.font = '10px sans-serif';
    ctx.fillStyle = '#6B7387';
    ctx.textAlign = 'right';
    for (let g = 0; g <= 3; g++) {
      const y: number = padT + chartH - (chartH * g) / 3;
      ctx.strokeStyle = '#232838';
      ctx.beginPath();
      ctx.moveTo(padL, y);
      ctx.lineTo(w - padR, y);
      ctx.stroke();
      ctx.fillText(`${Math.round((max * g) / 3)}`, padL - 6, y + 3);
    }
    ctx.textAlign = 'start';

    const n: number = values.length;
    const stepX: number = n > 1 ? chartW / (n - 1) : chartW;
    const pointX = (index: number): number => padL + stepX * index;
    const pointY = (value: number): number => padT + chartH - (chartH * value) / max;

    // 面积
    ctx.beginPath();
    ctx.moveTo(pointX(0), padT + chartH);
    for (let i = 0; i < n; i++) {
      ctx.lineTo(pointX(i), pointY(values[i]));
    }
    ctx.lineTo(pointX(n - 1), padT + chartH);
    ctx.closePath();
    ctx.fillStyle = 'rgba(255, 180, 84, 0.12)';
    ctx.fill();

    // 折线
    ctx.strokeStyle = '#FFB454';
    ctx.lineWidth = 2;
    ctx.lineJoin = 'round';
    ctx.beginPath();
    ctx.moveTo(pointX(0), pointY(values[0]));
    for (let i = 1; i < n; i++) {
      ctx.lineTo(pointX(i), pointY(values[i]));
    }
    ctx.stroke();

    // 数据点
    for (let i = 0; i < n; i++) {
      if (values[i] > 0) {
        ctx.beginPath();
        ctx.arc(pointX(i), pointY(values[i]), 3, 0, Math.PI * 2);
        ctx.fillStyle = '#FFB454';
        ctx.fill();
        ctx.strokeStyle = '#0F1117';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
    }

    // 横轴标签（每 5 天一个）
    ctx.fillStyle = '#6B7387';
    ctx.font = '9px sans-serif';
    ctx.textAlign = 'center';
    for (let i = 0; i < n; i += 5) {
      if (i < this.dayLabels.length) {
        ctx.fillText(this.dayLabels[i], pointX(i), h - 6);
      }
    }
    if ((n - 1) % 5 !== 0 && this.dayLabels.length > 0) {
      ctx.fillText(this.dayLabels[n - 1], pointX(n - 1), h - 6);
    }
    ctx.textAlign = 'start';
  }

  // ------------------------- UI -------------------------

  @Builder
  statCard(label: string, value: string, hint: string) {
    Column({ space: 5 }) {
      Text(value)
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
      Text(label)
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
      Text(hint)
        .fontSize(9)
        .fontColor($r('app.color.text_tertiary'))
    }
    .layoutWeight(1)
    .padding(14)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(14)
    .border({ width: 1, color: $r('app.color.border_subtle') })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(28)
          .fontColor($r('app.color.text_primary'))
          .width(32)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back();
          })

        Column({ space: 2 }) {
          Text('练习统计')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text(`近 ${CHART_DAYS} 天 · 本周 ${this.weekCount} 次`)
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 14, right: 16, top: 14, bottom: 10 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: 14 }) {
          Row({ space: 10 }) {
            this.statCard('累计时长', FormatUtils.formatDurationCn(this.totalMs), '近 30 天')
            this.statCard('练习次数', `${this.totalCount} 次`, `活跃 ${this.activeDays} 天`)
          }
          .width('100%')

          Row({ space: 10 }) {
            this.statCard('平均单次', FormatUtils.formatDurationCn(this.avgMs), '每次练习')
            this.statCard('今日练习', FormatUtils.formatDurationCn(this.todayMs), '今天累计')
          }
          .width('100%')

          Column({ space: 12 }) {
            Row() {
              Text('平均语速')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Blank()
              Text('舒适区 180–260 字/分')
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')

            SpeedGauge({ cpm: this.avgCpm, size: 170 })

            Text(this.avgCpm > 0
              ? SpeedAnalyzer.rate(this.avgCpm).hint
              : '完成练习后，这里会显示平均语速与评级')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .textAlign(TextAlign.Center)
              .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(16)
          .border({ width: 1, color: $r('app.color.border_subtle') })
          .alignItems(HorizontalAlign.Center)

          Column({ space: 10 }) {
            Row() {
              Text('每日练习时长')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Blank()
              Text('分钟')
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')

            Canvas(this.context)
              .width('100%')
              .height(190)
              .onReady(() => {
                this.draw();
              })

            if (this.activeDays === 0) {
              Text('开启一次提词录音，趋势线就会从今天开始生长')
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
                .textAlign(TextAlign.Center)
                .width('100%')
            } else {
              Text(`活跃 ${this.activeDays} 天，平均每次 ${FormatUtils.formatDurationCn(this.avgMs)}`)
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
                .width('100%')
                .textAlign(TextAlign.Center)
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(16)
          .border({ width: 1, color: $r('app.color.border_subtle') })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 8, bottom: 28 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
