@Component
export struct SectionCard {
  @Prop title: string = "";
  @BuilderParam content: () => void = this.emptyBuilder;

  @Builder
  emptyBuilder() {
  }

  build() {
    Column() {
      if (this.title.length > 0) {
        Row() {
          Text(this.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor("#16232E")
        }
        .width("100%")
        .margin({ bottom: 8 })
      }
      this.content()
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(14)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
