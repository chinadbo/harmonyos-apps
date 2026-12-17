@Component
export struct EmptyState {
  @Prop icon: string = '📭';
  @Prop text: string = '';
  @Prop hint: string = '';

  build() {
    Column({ space: 8 }) {
      Text(this.icon)
        .fontSize(48)
      Text(this.text)
        .fontSize(14)
        .fontColor('#7A828C')
        .textAlign(TextAlign.Center)
      if (this.hint.length > 0) {
        Text(this.hint)
          .fontSize(12)
          .fontColor('#9AA3AD')
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .padding({ top: 32, bottom: 32, left: 16, right: 16 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
