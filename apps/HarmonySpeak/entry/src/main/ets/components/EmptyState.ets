/**
 * EmptyState —— 通用空态：引号圆标 + 标题 + 说明 + 可选按钮。
 */
@Component
export struct EmptyState {
  @Prop title: string = '空空如也';
  @Prop message: string = '';
  @Prop actionLabel: string = '';

  onAction: () => void = () => {};

  build() {
    Column({ space: 12 }) {
      Stack() {
        Text('“')
          .fontSize(46)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.accent'))
          .margin({ top: -10 })
      }
      .width(72)
      .height(72)
      .borderRadius(36)
      .backgroundColor($r('app.color.accent_dim'))
      .border({ width: 1, color: $r('app.color.border_subtle') })

      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))

      if (this.message.length > 0) {
        Text(this.message)
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .lineHeight(20)
          .padding({ left: 24, right: 24 })
      }

      if (this.actionLabel.length > 0) {
        Button(this.actionLabel)
          .type(ButtonType.Capsule)
          .height(36)
          .fontSize(13)
          .fontColor('#0F1117')
          .backgroundColor($r('app.color.accent'))
          .margin({ top: 4 })
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 40, bottom: 40, left: 20, right: 20 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
