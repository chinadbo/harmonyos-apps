@Component
export struct EmptyView {
  @Prop icon: string = "";
  @Prop text: string = "";
  @Prop hint: string = "";

  build() {
    Column() {
      Text(this.icon)
        .fontSize(44)
        .fontColor('#7A828C')
      Text(this.text)
        .fontSize(15)
        .fontColor('#1B1F24')
        .margin({ top: 12 })
      if (this.hint !== "") {
        Text(this.hint)
          .fontSize(12)
          .fontColor('#7A828C')
          .margin({ top: 6 })
      }
    }
    .width('100%')
    .padding(40)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
