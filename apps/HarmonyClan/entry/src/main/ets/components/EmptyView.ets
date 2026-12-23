@Component
export struct EmptyView {
  @Prop icon: string = '';
  @Prop text: string = '';
  @Prop hint: string = '';

  build() {
    Column({ space: 6 }) {
      if (this.icon !== '') {
        Text(this.icon)
          .fontSize(44)
          .fontColor('#C5CCD3')
      }
      if (this.text !== '') {
        Text(this.text)
          .fontSize(15)
          .fontColor('#1B1F24')
      }
      if (this.hint !== '') {
        Text(this.hint)
          .fontSize(12)
          .fontColor('#7A828C')
      }
    }
    .width('100%')
    .padding(40)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}
