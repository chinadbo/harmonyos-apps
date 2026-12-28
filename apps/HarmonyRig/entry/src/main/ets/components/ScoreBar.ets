@Component
export struct ScoreBar {
  @Prop score: number = 0;
  @Prop verdict: string = "";
  @Prop errors: number = 0;
  @Prop warns: number = 0;

  private barColor(): string {
    if (this.score >= 90) {
      return "#2E9E6B";
    }
    if (this.score >= 70) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private barWidth(): number {
    if (this.score < 0) {
      return 0;
    }
    if (this.score > 100) {
      return 100;
    }
    return this.score;
  }

  build() {
    Column() {
      Row() {
        Text(this.score.toString())
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.barColor())
        Column() {
          Text("体检分")
            .fontSize(11)
            .fontColor("#7A8A99")
          Text(this.verdict)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor("#16232E")
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      Column() {
        Row()
          .width(this.barWidth() + "%")
          .height(8)
          .borderRadius(4)
          .backgroundColor(this.barColor())
      }
      .width("100%")
      .height(8)
      .borderRadius(4)
      .backgroundColor("#E6EDF3")
      .margin({ top: 10 })

      Row() {
        Text("错误 " + this.errors)
          .fontSize(12)
          .fontColor("#E5484D")
        Text("提醒 " + this.warns)
          .fontSize(12)
          .fontColor("#D98C1F")
          .margin({ left: 12 })
      }
      .width("100%")
      .margin({ top: 10 })
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(14)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
