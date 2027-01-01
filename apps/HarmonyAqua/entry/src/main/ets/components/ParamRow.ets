import { ParamJudge } from '../model/JudgeResult';
import { NumUtil } from '../util/NumUtil';

@Component
export struct ParamRow {
  @Prop judge: ParamJudge = new ParamJudge();

  private levelColor(): string {
    if (this.judge.level === 1) {
      return "#D98C1F";
    }
    if (this.judge.level === 2) {
      return "#E5484D";
    }
    return "#2E9E6B";
  }

  private levelText(): string {
    if (this.judge.level === 1) {
      return "警戒";
    }
    if (this.judge.level === 2) {
      return "危险";
    }
    return "正常";
  }

  private valueText(): string {
    const digits = this.judge.key === "salinity" ? 3 : 2;
    const v = NumUtil.fmt(this.judge.value, digits);
    if (this.judge.unit === "") {
      return v;
    }
    return v + " " + this.judge.unit;
  }

  build() {
    Column() {
      Row() {
        Text(this.judge.label)
          .width(60)
          .fontSize(13)
          .fontColor("#7A8A99")
        Text(this.valueText())
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor("#12222B")
          .layoutWeight(1)
        Text(this.levelText())
          .fontSize(11)
          .fontColor(this.levelColor())
          .backgroundColor("#1A" + this.levelColor().substring(1))
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(10)
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      if (this.judge.level > 0 && this.judge.advice !== "") {
        Text(this.judge.advice)
          .fontSize(12)
          .fontColor(this.levelColor())
          .margin({ top: 4, left: 60, right: 0 })
      }
    }
    .width("100%")
    .padding({ top: 6, bottom: 6 })
    .alignItems(HorizontalAlign.Start)
  }
}
