@Component
export struct EmptyView {
  @Prop icon: string = "";
  @Prop text: string = "";
  @Prop hint: string = "";

  build() {
    Column() {
      Text(this.icon)
        .fontSize(44)
      Text(this.text)
        .fontSize(15)
        .fontColor("#16232E")
        .margin({ top: 8 })
      Text(this.hint)
        .fontSize(12)
        .fontColor("#7A8A99")
        .margin({ top: 4 })
    }
    .width("100%")
    .padding(40)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}
