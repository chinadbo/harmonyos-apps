@Component
export struct TagChip {
  @Prop text: string = '';
  @Prop bgColor: string = '#ECEFF3';
  @Prop fgColor: string = '#FFFFFF';

  build() {
    Text(this.text)
      .fontSize(11)
      .fontColor(this.fgColor)
      .padding({ top: 4, bottom: 4, left: 10, right: 10 })
      .backgroundColor(this.bgColor)
      .borderRadius(10)
  }
}
