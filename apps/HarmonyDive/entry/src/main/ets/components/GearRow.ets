import { Gear } from '../model/Gear';

@Component
export struct GearRow {
  @Prop gear: Gear;
  @Prop daysLeft: number = 9999;

  private statusText(): string {
    if (this.daysLeft >= 9999) {
      return "无需保养";
    }
    if (this.daysLeft >= 0) {
      return "剩 " + this.daysLeft + " 天";
    }
    return "已超期 " + (0 - this.daysLeft) + " 天";
  }

  private statusColor(): string {
    if (this.daysLeft >= 9999) {
      return "#7A8A99";
    }
    if (this.daysLeft >= 30) {
      return "#2E9E6B";
    }
    if (this.daysLeft >= 0) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  build() {
    Row() {
      Column() {
        Row() {
          Text(this.gear.name)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor("#16232E")
          Text(this.gear.category)
            .fontSize(11)
            .fontColor("#7A8A99")
            .backgroundColor("#F4F7FA")
            .borderRadius(6)
            .padding(3)
            .margin({ left: 6 })
        }
        .alignItems(VerticalAlign.Center)
        Text(this.gear.brand + " · 购入 " + this.gear.purchaseDate)
          .fontSize(11)
          .fontColor("#7A8A99")
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column() {
        Text(this.statusText())
          .fontSize(12)
          .fontColor(this.statusColor())
        Text(this.gear.serviceInterval > 0 ? "每 " + this.gear.serviceInterval + " 个月" : "")
          .fontSize(11)
          .fontColor("#7A8A99")
      }
      .alignItems(HorizontalAlign.End)
    }
    .width("100%")
    .padding(12)
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .margin({ bottom: 10 })
    .alignItems(VerticalAlign.Top)
  }
}
