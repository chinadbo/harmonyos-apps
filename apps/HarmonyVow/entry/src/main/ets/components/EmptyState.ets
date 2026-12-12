@Component
export struct EmptyState {
  @Prop icon: string = '📋';
  @Prop title: string = '暂无数据';
  @Prop desc: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};

  build() {
    Column({ space: 10 }) {
      Text(this.icon).fontSize(44)
      Text(this.title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#55555C')
      if (this.desc !== '') {
        Text(this.desc)
          .fontSize(12)
          .fontColor('#9A9AA2')
          .textAlign(TextAlign.Center)
          .lineHeight(18)
      }
      if (this.actionText !== '') {
        Button(this.actionText)
          .type(ButtonType.Capsule)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B8A')
          .height(38)
          .padding({ left: 22, right: 22 })
          .margin({ top: 6 })
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 36, bottom: 36 })
    .alignItems(HorizontalAlign.Center)
  }
}
