import { Theme } from '../common/Theme';

@Component
export struct StatTile {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop unit: string = '';
  @Prop accent: string = Theme.primary;

  build() {
    Column({ space: 4 }) {
      Text(this.label)
        .fontSize(12)
        .fontColor(Theme.textSecondary)
      Row({ space: 3 }) {
        Text(this.value)
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.accent)
        if (this.unit.length > 0) {
          Text(this.unit)
            .fontSize(10)
            .fontColor(Theme.textMuted)
            .margin({ top: 6 })
        }
      }
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .backgroundColor(Theme.card)
    .borderRadius(12)
  }
}
