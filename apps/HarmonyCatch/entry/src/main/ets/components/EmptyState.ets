@Component
export struct EmptyState {
  @Prop title: string = '暂无数据';
  @Prop subtitle: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {
  };

  build() {
    Column({ space: 10 }) {
      Row() {
        Text('—')
          .fontSize(26)
          .fontColor('#2F7E86')
      }
      .width(64)
      .height(64)
      .borderRadius(32)
      .backgroundColor('#E1EEF0')
      .justifyContent(FlexAlign.Center)

      Text(this.title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#263A41')

      if (this.subtitle !== '') {
        Text(this.subtitle)
          .fontSize(11)
          .fontColor('#8AA0A6')
          .textAlign(TextAlign.Center)
          .padding({ left: 24, right: 24 })
      }

      if (this.actionText !== '') {
        Button(this.actionText)
          .fontSize(13)
          .height(36)
          .fontColor(Color.White)
          .backgroundColor('#2F7E86')
          .borderRadius(18)
          .margin({ top: 6 })
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 40, bottom: 40 })
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}
