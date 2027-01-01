@Component
export struct SectionCard {
  @Prop title: string = "";
  @Prop subtitle: string = "";
  @BuilderParam content: () => void = this.defContent;

  @Builder
  defContent() {
  }

  build() {
    Column() {
      if (this.title !== "" || this.subtitle !== "") {
        Column() {
          if (this.title !== "") {
            Text(this.title)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor("#12222B")
          }
          if (this.subtitle !== "") {
            Text(this.subtitle)
              .fontSize(12)
              .fontColor("#7A8A99")
              .margin({ top: 2 })
          }
        }
        .width("100%")
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 10 })

        Divider()
          .strokeWidth(1)
          .color("#E3EDF1")
          .margin({ bottom: 10 })
      }

      this.content()
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(14)
    .alignItems(HorizontalAlign.Start)
  }
}
