@Component
export struct StatCard {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop accent: string = '#3B6FB6';
  @Prop unit: string = '';

  build() {
    Column({ space: 6 }) {
      Row({ space: 3 }) {
        Text(this.value)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.accent)
        if (this.unit !== '') {
          Text(this.unit)
            .fontSize(12)
            .fontColor('#7A828C')
            .margin({ bottom: 3 })
        }
      }
      .alignItems(VerticalAlign.Bottom)

      Text(this.label)
        .fontSize(12)
        .fontColor('#7A828C')
    }
    .width('100%')
    .padding({ top: 14, bottom: 14, left: 12, right: 12 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .alignItems(HorizontalAlign.Center)
  }
}
