@Component
export struct EmptyState {
  @Prop icon: string = '📭';
  @Prop text: string = '暂无数据';
  @Prop hint: string = '';

  build() {
    Column({ space: 8 }) {
      Text(this.icon)
        .fontSize(48)
      Text(this.text)
        .fontSize(14)
        .fontColor('#7A828C')
      if (this.hint !== '') {
        Text(this.hint)
          .fontSize(12)
          .fontColor('#9AA3AD')
      }
    }
    .width('100%')
    .padding({ top: 40, bottom: 40, left: 24, right: 24 })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}
