import { FormatUtils } from '../core/FormatUtils';

/**
 * 目标时长进度条：当前练习时长 vs 用户设定目标。
 * 到达目标后进度条转为成功色并显示“已达成”。
 */
@Component
export struct TargetProgress {
  @Prop currentMs: number = 0;
  @Prop targetMs: number = 0;
  @Prop labelText: string = '目标时长';

  private percent(): number {
    if (this.targetMs <= 0) {
      return 0;
    }
    return Math.min(100, Math.max(0, (this.currentMs / this.targetMs) * 100));
  }

  private reached(): boolean {
    return this.targetMs > 0 && this.currentMs >= this.targetMs;
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Text(this.labelText)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
        Blank()
        Text(this.reached() ? '已达成' : `${Math.floor(this.percent())}%`)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.reached()
            ? $r('app.color.success')
            : $r('app.color.accent'))
      }
      .width('100%')

      Stack({ alignContent: Alignment.Start }) {
        Row() {
        }
        .width('100%')
        .height(8)
        .backgroundColor($r('app.color.bg_surface'))
        .borderRadius(4)

        Row() {
        }
        .width(`${this.percent()}%`)
        .height(8)
        .backgroundColor(this.reached()
          ? $r('app.color.success')
          : $r('app.color.accent'))
        .borderRadius(4)
      }
      .width('100%')
      .height(8)

      Row() {
        Text(FormatUtils.formatDuration(this.currentMs))
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
        Blank()
        Text(this.reached()
          ? `超出 ${FormatUtils.formatDuration(this.currentMs - this.targetMs)}`
          : `目标 ${FormatUtils.formatDuration(this.targetMs)}`)
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')
    }
    .width('100%')
  }
}
