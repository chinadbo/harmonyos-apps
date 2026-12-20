@Component
export struct TagChip {
  @Prop text: string = ''
  @Prop bgColor: string = '#3B6FB6'
  @Prop fgColor: string = '#FFFFFF'

  build() {
    Text(this.text)
      .fontSize(11)
      .fontColor(this.fgColor)
      .backgroundColor(this.bgColor)
      .borderRadius(10)
      .padding({ top: 3, bottom: 3, left: 8, right: 8 })
  }
}
