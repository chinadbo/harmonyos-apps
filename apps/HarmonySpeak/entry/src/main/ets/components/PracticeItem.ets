import { Practice, hasAudio, practiceCpm } from '../model/PracticeModel';
import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { FormatUtils } from '../core/FormatUtils';

/**
 * 练习记录行：日期 + 稿件名 + 时长/语速 + 备注，带有录音时显示标记。
 */
@Component
export struct PracticeItem {
  @Prop practice: Practice = {
    id: '',
    scriptId: '',
    startedAt: 0,
    durationMs: 0,
    charCount: 0,
    note: '',
    audioPath: ''
  };
  @Prop scriptTitle: string = '';

  onTap: () => void = () => {};

  private cpm(): number {
    return practiceCpm(this.practice);
  }

  build() {
    Row({ space: 12 }) {
      Column({ space: 2 }) {
        Text(FormatUtils.formatTime(this.practice.startedAt))
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(FormatUtils.relativeTime(this.practice.startedAt))
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .maxLines(1)
      }
      .width(84)
      .alignItems(HorizontalAlign.Start)

      Divider()
        .vertical(true)
        .height(38)
        .strokeWidth(1)
        .color($r('app.color.border_subtle'))

      Column({ space: 6 }) {
        Row({ space: 8 }) {
          Text(this.scriptTitle.length > 0 ? this.scriptTitle : '未知稿件')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          if (hasAudio(this.practice)) {
            Row({ space: 4 }) {
              Text('●')
                .fontSize(7)
                .fontColor($r('app.color.recording'))
              Text('录音')
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
            }
          }
        }
        .width('100%')

        Row({ space: 8 }) {
          Text(FormatUtils.formatDurationCn(this.practice.durationMs))
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Text('·')
            .fontSize(12)
            .fontColor($r('app.color.text_tertiary'))
          Text(SpeedAnalyzer.formatSpeed(this.cpm()))
            .fontSize(12)
            .fontColor($r('app.color.accent'))
          Text(SpeedAnalyzer.rate(this.cpm()).label)
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
            .padding({ left: 6, right: 6, top: 1, bottom: 1 })
            .backgroundColor($r('app.color.bg_surface'))
            .borderRadius(7)
        }

        if (this.practice.note.length > 0) {
          Text(this.practice.note)
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text('›')
        .fontSize(20)
        .fontColor($r('app.color.text_tertiary'))
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(14)
    .border({ width: 1, color: $r('app.color.border_subtle') })
    .onClick(() => {
      this.onTap();
    })
  }
}
