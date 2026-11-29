import { Theme } from '../common/Theme';

/** Latest blood pressure reading with an AHA grade colour accent. */
@Component
export struct ReadingCard {
  @Prop systolic: number = 0;
  @Prop diastolic: number = 0;
  @Prop heartRate: number = 0;
  @Prop levelLabel: string = '';
  @Prop levelColor: string = '#4CAF50';
  @Prop measureText: string = '';
  @Prop advice: string = '';
  @Prop hasData: boolean = false;

  build() {
    Column({ space: 12 }) {
      Row() {
        Text('最近血压')
          .fontSize(13)
          .fontColor(Theme.textSecondary)
        Blank()
        if (this.hasData) {
          Text(this.measureText)
            .fontSize(12)
            .fontColor(Theme.textMuted)
        }
      }
      .width('100%')

      if (this.hasData) {
        Row({ space: 6 }) {
          Text(`${this.systolic}`)
            .fontSize(44)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.levelColor)
          Text('/')
            .fontSize(26)
            .fontColor(Theme.textMuted)
            .margin({ top: 6 })
          Text(`${this.diastolic}`)
            .fontSize(44)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.levelColor)
          Text('mmHg')
            .fontSize(13)
            .fontColor(Theme.textMuted)
            .margin({ top: 18 })
          Blank()
          Text(this.levelLabel)
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(this.levelColor)
            .borderRadius(12)
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Row({ space: 16 }) {
          if (this.heartRate > 0) {
            Text(`心率 ${this.heartRate} 次/分`)
              .fontSize(12)
              .fontColor(Theme.textSecondary)
          }
          Text(this.advice)
            .fontSize(12)
            .fontColor(Theme.textMuted)
            .layoutWeight(1)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
      } else {
        Column({ space: 6 }) {
          Text('还没有血压记录')
            .fontSize(16)
            .fontColor(Theme.textSecondary)
          Text('点击下方「血压」按钮记录第一条数据')
            .fontSize(12)
            .fontColor(Theme.textMuted)
        }
        .width('100%')
        .padding({ top: 12, bottom: 8 })
        .alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Theme.card)
    .borderRadius(18)
  }
}
