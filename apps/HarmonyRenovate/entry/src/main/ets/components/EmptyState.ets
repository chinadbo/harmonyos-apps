@Component
export struct EmptyState {
  @Prop icon: string = '📦'
  @Prop text: string = '暂无数据'
  @Prop hint: string = ''

  build() {
    Column() {
      Text(this.icon)
        .fontSize(48)
      Text(this.text)
        .fontSize(14)
        .fontColor('#8A8F8C')
        .margin({ top: 8 })
      if (this.hint.length > 0) {
        Text(this.hint)
          .fontSize(12)
          .fontColor('#B5BAB7')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(24)
  }
}
