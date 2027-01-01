@Component
export struct EmptyView {
  @Prop icon: string = "🐟";
  @Prop text: string = "暂无数据";
  @Prop hint: string = "";

  build() {
    Column() {
      Text(this.icon)
        .fontSize(36)
      Text(this.text)
        .fontSize(14)
        .fontColor("#7A8A99")
        .margin({ top: 8 })
      if (this.hint !== "") {
        Text(this.hint)
          .fontSize(12)
          .fontColor("#A0AEB8")
          .margin({ top: 4 })
          .textAlign(TextAlign.Center)
      }
    }
    .width("100%")
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .padding({ top: 40, bottom: 40 })
  }
}
