import { Rig } from '../model/Rig';
import { PriceUtil } from '../util/PriceUtil';

@Component
export struct RigCard {
  @Prop rig: Rig = new Rig();
  @Prop partCount: number = 0;
  @Prop totalPrice: number = 0;
  @Prop score: number = 0;

  private purposeColor(p: string): string {
    if (p === "游戏") {
      return "#E5484D";
    }
    if (p === "办公") {
      return "#2E9E6B";
    }
    if (p === "设计") {
      return "#17A2B8";
    }
    if (p === "剪辑") {
      return "#4A3F8A";
    }
    if (p === "服务器") {
      return "#0E5C8A";
    }
    if (p === "NAS") {
      return "#D98C1F";
    }
    return "#7A8A99";
  }

  private statusColor(s: string): string {
    if (s === "已下单") {
      return "#D98C1F";
    }
    if (s === "已装机") {
      return "#2E9E6B";
    }
    return "#7A8A99";
  }

  private budgetPct(): number {
    const v: number = PriceUtil.pct(this.totalPrice, this.rig.budget);
    if (v > 100) {
      return 100;
    }
    return v;
  }

  private isOverBudget(): boolean {
    return PriceUtil.pct(this.totalPrice, this.rig.budget) > 100;
  }

  private scoreColor(): string {
    if (this.score >= 90) {
      return "#2E9E6B";
    }
    if (this.score >= 70) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private scoreVerdict(): string {
    if (this.score >= 90) {
      return "可下单";
    }
    if (this.score >= 70) {
      return "有隐患";
    }
    return "不建议下单";
  }

  build() {
    Column() {
      Row() {
        Text(this.rig.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.rig.purpose)
          .fontSize(11)
          .fontColor("#FFFFFF")
          .backgroundColor(this.purposeColor(this.rig.purpose))
          .borderRadius(8)
          .padding(4)
        Text(this.rig.status)
          .fontSize(11)
          .fontColor("#FFFFFF")
          .backgroundColor(this.statusColor(this.rig.status))
          .borderRadius(8)
          .padding(4)
          .margin({ left: 6 })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      Row() {
        Text("部件 " + this.partCount)
          .fontSize(12)
          .fontColor("#7A8A99")
        Text(" · 合计 ")
          .fontSize(12)
          .fontColor("#7A8A99")
        Text(PriceUtil.fmtYuan(this.totalPrice))
          .fontSize(12)
          .fontColor("#0E5C8A")
          .fontWeight(FontWeight.Bold)
        if (this.rig.budget > 0) {
          Text(" / 预算 " + PriceUtil.fmtYuan(this.rig.budget))
            .fontSize(11)
            .fontColor("#7A8A99")
        }
      }
      .width("100%")
      .margin({ top: 8 })
      .alignItems(VerticalAlign.Center)

      if (this.rig.budget > 0) {
        Column() {
          Row()
            .width(this.budgetPct() + "%")
            .height(6)
            .borderRadius(3)
            .backgroundColor(this.isOverBudget() ? "#E5484D" : "#2E9E6B")
        }
        .width("100%")
        .height(6)
        .borderRadius(3)
        .backgroundColor("#E6EDF3")
        .margin({ top: 8 })
      }

      Row() {
        Text("体检分 " + this.score)
          .fontSize(12)
          .fontColor("#16232E")
        Blank()
        Text(this.scoreVerdict())
          .fontSize(11)
          .fontColor(this.scoreColor())
      }
      .width("100%")
      .margin({ top: 8 })
      .alignItems(VerticalAlign.Center)
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(14)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
