@Component
export struct SectionCard {
  @Prop title: string = "";
  @BuilderParam content: () => void;

  build() {
    Column() {
      Row() {
        Text(this.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
      }
      .width("100%")
      .margin({ bottom: 8 })
      this.content()
    }
    .width("100%")
    .padding(14)
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .margin({ bottom: 12 })
  }
}
