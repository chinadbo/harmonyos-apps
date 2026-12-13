@Component
export struct StatCard {
  @Prop label: string = ''
  @Prop value: string = ''
  @Prop accent: string = '#2E7D6F'
  @Prop unit: string = ''

  build() {
    Column() {
      Row() {
        Text(this.value)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.accent)
        if (this.unit.length > 0) {
          Text(this.unit)
            .fontSize(12)
            .fontColor('#8A8F8C')
            .margin({ left: 2 })
        }
      }
      .alignItems(VerticalAlign.Bottom)

      Text(this.label)
        .fontSize(12)
        .fontColor('#8A8F8C')
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}
