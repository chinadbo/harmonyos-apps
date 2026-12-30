@Component
export struct EmptyView {
  @Prop icon: string = "📄";
  @Prop text: string = "暂无数据";
  @Prop hint: string = "";

  build() {
    Column() {
      Text(this.icon).fontSize(48)
      Text(this.text)
        .fontSize(15)
        .fontColor("#7A8A99")
        .margin({ top: 12 })
      if (this.hint.length > 0) {
        Text(this.hint)
          .fontSize(12)
          .fontColor("#A5B1BD")
          .margin({ top: 6 })
      }
    }
    .width("100%")
    .padding({ top: 60, bottom: 60 })
  }
}
