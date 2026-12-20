@Component
export struct RankRow {
  @Prop rank: number = 1
  @Prop name: string = ''
  @Prop value: string = ''
  @Prop sub: string = ''
  @Prop highlight: boolean = false

  private rankColor(): string {
    if (this.rank === 1) {
      return '#F5A623'
    }
    if (this.rank === 2) {
      return '#9AA3AD'
    }
    if (this.rank === 3) {
      return '#C98556'
    }
    return '#B8BFC7'
  }

  build() {
    Row() {
      Text(String(this.rank))
        .width(26)
        .height(26)
        .borderRadius(13)
        .textAlign(TextAlign.Center)
        .fontSize(12)
        .fontColor('#FFFFFF')
        .backgroundColor(this.rankColor())
      Text(this.name)
        .fontSize(15)
        .fontWeight(this.highlight ? FontWeight.Bold : FontWeight.Regular)
        .fontColor(this.highlight ? '#3B6FB6' : '#1B1F24')
        .layoutWeight(1)
        .margin({ left: 10 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Column() {
        Text(this.value)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
        Text(this.sub)
          .fontSize(11)
          .fontColor('#7A828C')
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }
}
