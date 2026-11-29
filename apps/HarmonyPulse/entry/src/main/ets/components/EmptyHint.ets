import { Theme } from '../common/Theme';

@Component
export struct EmptyHint {
  @Prop title: string = '暂无数据';
  @Prop hint: string = '';

  build() {
    Column({ space: 8 }) {
      Column()
        .width(56)
        .height(56)
        .borderRadius(28)
        .backgroundColor('#EEF0F4')
        .border({ width: 2, color: Theme.border, style: BorderStyle.Dashed })
      Text(this.title)
        .fontSize(14)
        .fontColor(Theme.textSecondary)
        .margin({ top: 4 })
      if (this.hint.length > 0) {
        Text(this.hint)
          .fontSize(12)
          .fontColor(Theme.textMuted)
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .padding({ top: 32, bottom: 32, left: 16, right: 16 })
    .alignItems(HorizontalAlign.Center)
  }
}
