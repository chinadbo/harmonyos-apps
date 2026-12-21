@Component
export struct EmptyView {
  @Prop icon: string = '🫧';
  @Prop title: string = '暂无内容';
  @Prop subtitle: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};

  build() {
    Column({ space: 10 }) {
      Stack({ alignContent: Alignment.Center }) {
        Text(this.icon)
          .fontSize(34)
      }
      .width(78)
      .height(78)
      .backgroundColor('#E6F1EF')
      .borderRadius(39)

      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2A2E')
        .margin({ top: 4 })

      if (this.subtitle !== '') {
        Text(this.subtitle)
          .fontSize(13)
          .fontColor('#7C8B8F')
          .textAlign(TextAlign.Center)
          .lineHeight(20)
          .padding({ left: 24, right: 24 })
      }

      if (this.actionText !== '') {
        Button(this.actionText)
          .type(ButtonType.Capsule)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#2E9B8A')
          .height(40)
          .padding({ left: 26, right: 26 })
          .margin({ top: 6 })
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 36, bottom: 36 })
    .justifyContent(FlexAlign.Center)
  }
}
