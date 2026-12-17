@Component
export struct TagChip {
  @Prop text: string = '';
  @Prop bgColor: string = '#EEF2F7';
  @Prop fgColor: string = '#7A828C';

  build() {
    Text(this.text)
      .fontSize(12)
      .fontColor(this.fgColor)
      .backgroundColor(this.bgColor)
      .padding({ top: 3, bottom: 3, left: 8, right: 8 })
      .borderRadius(10)
      .maxLines(1)
  }
}
