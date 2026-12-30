import { NumUtil } from "../util/NumUtil";

@Component
export struct ResultCard {
  @Prop title: string = "";
  @Prop amount: number = 0;
  @Prop lines: string[] = [];
  @Prop warnings: string[] = [];

  build() {
    Column() {
      Text(this.title)
        .fontSize(13)
        .fontColor("#7A8A99")
      Text(NumUtil.yuan(this.amount) + " 元")
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor("#0E5C8A")
        .margin({ top: 4 })
      ForEach(this.lines, (l: string) => {
        Text(l)
          .fontSize(12)
          .fontColor("#4A5A6A")
          .width("100%")
          .margin({ top: 6 })
      }, (l: string, i: number) => i.toString() + "_" + l)
      if (this.warnings.length > 0) {
        Divider()
          .color("#E6EDF3")
          .margin({ top: 8 })
        ForEach(this.warnings, (w: string) => {
          Text("⚠ " + w)
            .fontSize(12)
            .fontColor("#D98C1F")
            .width("100%")
            .margin({ top: 6 })
        }, (w: string, i: number) => "w" + i.toString() + "_" + w)
      }
    }
    .width("100%")
    .padding(14)
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
  }
}
