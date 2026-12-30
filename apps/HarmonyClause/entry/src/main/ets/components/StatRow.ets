@Component
export struct StatRow {
  @Prop label: string = "";
  @Prop value: string = "";
  @Prop tone: string = "#16232E";

  build() {
    Row() {
      Text(this.label)
        .fontSize(13)
        .fontColor("#7A8A99")
        .layoutWeight(1)
      Text(this.value)
        .fontSize(13)
        .fontColor(this.tone)
        .fontWeight(FontWeight.Medium)
    }
    .width("100%")
    .margin({ bottom: 6 })
  }
}
