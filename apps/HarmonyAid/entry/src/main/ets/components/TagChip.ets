@Component
export struct TagChip {
  @Prop text: string = '';
  @Prop bgColor: string = '#3B6FB6';
  @Prop fgColor: string = '#FFFFFF';

  build() {
    Text(this.text)
      .fontSize(11)
      .fontColor(this.fgColor)
      .backgroundColor(this.bgColor)
      .padding({ top: 4, bottom: 4, left: 10, right: 10 })
      .borderRadius(10)
  }
}
