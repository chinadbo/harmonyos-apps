import { TestResult } from '../service/TestEngine';
import { formatDuration } from '../model/TestRecord';

@Component
export struct ResultCard {
  @Prop result: TestResult = {
    wpm: 0,
    kpm: 0,
    accuracy: 0,
    durationMs: 0,
    charTotal: 0,
    charCorrect: 0,
    typedCount: 0,
    wrongKeys: 0
  };
  @Prop title: string = '测试完成';
  onRestart: () => void = () => {};
  onHome: () => void = () => {};

  private message(): string {
    const wpm: number = this.result.wpm;
    if (wpm >= 100) {
      return '大师级速度，键盘都被你敲出火花了！';
    }
    if (wpm >= 60) {
      return '表现非常出色，继续保持盲打节奏！';
    }
    if (wpm >= 40) {
      return '稳步提升中，注意准确率优先于速度。';
    }
    return '打好基础最重要，先求准确再求快。';
  }

  private accuracyColor(): string {
    const acc: number = this.result.accuracy;
    if (acc >= 95) {
      return '#16A34A';
    }
    if (acc >= 85) {
      return '#D97706';
    }
    return '#DC2626';
  }

  @Builder
  metric(label: string, value: string, unit: string, color: string) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor('#64748B')
      Row() {
        Text(value)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(color)
        Text(unit)
          .fontSize(12)
          .fontColor('#94A3B8')
          .margin({ left: 3, top: 10 })
      }
      .alignItems(VerticalAlign.Bottom)
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12 })
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Text(this.title)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#0F172A')
      Text(this.message())
        .fontSize(13)
        .fontColor('#64748B')
        .margin({ top: 6, bottom: 10 })

      Row() {
        this.metric('WPM 速度', this.result.wpm.toFixed(1), '词/分', '#6366F1')
        Divider().vertical(true).height(40).color('#E2E8F0')
        this.metric('KPM 键速', this.result.kpm.toFixed(1), '键/分', '#0EA5E9')
      }
      .width('100%')
      .backgroundColor('#F8FAFC')
      .borderRadius(12)

      Row() {
        this.metric('准确率', this.result.accuracy.toFixed(1), '%', this.accuracyColor())
        Divider().vertical(true).height(40).color('#E2E8F0')
        this.metric('用时', formatDuration(this.result.durationMs), '', '#8B5CF6')
      }
      .width('100%')
      .backgroundColor('#F8FAFC')
      .borderRadius(12)
      .margin({ top: 8 })

      Text(`正确字符 ${this.result.charCorrect} / ${this.result.charTotal} · 错误按键 ${this.result.wrongKeys}`)
        .fontSize(12)
        .fontColor('#94A3B8')
        .margin({ top: 12, bottom: 16 })

      Row() {
        Button('再来一次')
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor('#6366F1')
          .borderRadius(24)
          .layoutWeight(1)
          .height(46)
          .onClick(() => {
            this.onRestart();
          })
        Button('返回')
          .fontSize(15)
          .fontColor('#475569')
          .backgroundColor('#F1F5F9')
          .borderRadius(24)
          .layoutWeight(1)
          .height(46)
          .margin({ left: 12 })
          .onClick(() => {
            this.onHome();
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
    .alignItems(HorizontalAlign.Center)
  }
}
