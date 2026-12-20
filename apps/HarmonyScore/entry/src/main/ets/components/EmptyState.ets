@Component
export struct EmptyState {
  @Prop icon: string = '🎲'
  @Prop text: string = '暂无数据'
  @Prop hint: string = ''

  build() {
    Column() {
      Text(this.icon)
        .fontSize(48)
      Text(this.text)
        .fontSize(14)
        .fontColor('#7A828C')
        .margin({ top: 8 })
      if (this.hint !== '') {
        Text(this.hint)
          .fontSize(12)
          .fontColor('#9AA3AD')
          .margin({ top: 4 })
      }
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .padding(28)
    .width('100%')
  }
}
