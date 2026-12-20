@Component
export struct StatCard {
  @Prop label: string = ''
  @Prop value: string = ''
  @Prop unit: string = ''
  @Prop accent: string = '#3B6FB6'

  build() {
    Column({ space: 4 }) {
      Row() {
        Text(this.value)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.accent)
        Text(this.unit)
          .fontSize(12)
          .fontColor('#7A828C')
          .margin({ left: 3 })
      }
      .alignItems(VerticalAlign.Bottom)

      Text(this.label)
        .fontSize(12)
        .fontColor('#7A828C')
    }
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .layoutWeight(1)
  }
}
