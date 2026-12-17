@Component
export struct StatCard {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop accent: string = '#3B6FB6';
  @Prop unit: string = '';

  build() {
    Column({ space: 4 }) {
      Text(this.label)
        .fontSize(12)
        .fontColor('#7A828C')
      Row({ space: 2 }) {
        Text(this.value)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.accent)
        if (this.unit.length > 0) {
          Text(this.unit)
            .fontSize(12)
            .fontColor('#9AA3AD')
            .margin({ bottom: 2 })
        }
      }
      .alignItems(VerticalAlign.Bottom)
    }
    .alignItems(HorizontalAlign.Start)
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}
