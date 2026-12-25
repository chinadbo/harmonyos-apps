import { Dive } from '../model/Dive';

@Component
export struct DiveCard {
  @Prop dive: Dive;

  private typeColor(diveType: string): string {
    if (diveType === "深潜") {
      return "#0E5C8A";
    }
    if (diveType === "夜潜") {
      return "#4A3F8A";
    }
    if (diveType === "训练") {
      return "#17A2B8";
    }
    if (diveType === "休闲") {
      return "#2E9E6B";
    }
    if (diveType === "洞潜") {
      return "#7A4E2D";
    }
    return "#7A8A99";
  }

  private starString(rating: number): string {
    let n: number = Math.round(rating);
    if (n < 0) {
      n = 0;
    }
    if (n > 5) {
      n = 5;
    }
    let stars: string = "";
    for (let i = 0; i < n; i++) {
      stars = stars + "★";
    }
    for (let i = n; i < 5; i++) {
      stars = stars + "☆";
    }
    return stars;
  }

  build() {
    Column() {
      Row() {
        Text(this.dive.diveDate)
          .fontSize(13)
          .fontColor("#7A8A99")
        Blank()
        Text(this.dive.diveType)
          .fontSize(11)
          .fontColor("#FFFFFF")
          .backgroundColor(this.typeColor(this.dive.diveType))
          .borderRadius(8)
          .padding(4)
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      Row() {
        Text(this.dive.siteName !== "" ? this.dive.siteName : "未命名潜点")
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
      }
      .width("100%")
      .margin({ top: 6 })

      Row() {
        Text("最深 " + this.dive.maxDepth + "m")
          .fontSize(12)
          .fontColor("#0E5C8A")
        Text(" · " + this.dive.durationMin + " 分钟")
          .fontSize(12)
          .fontColor("#7A8A99")
        Text(" · " + this.dive.waterTemp + "℃")
          .fontSize(12)
          .fontColor("#7A8A99")
      }
      .width("100%")
      .margin({ top: 6 })

      Row() {
        Text(this.dive.entryType + " · " + this.dive.gasType)
          .fontSize(11)
          .fontColor("#7A8A99")
        Blank()
        Text(this.starString(this.dive.rating))
          .fontSize(12)
          .fontColor("#D98C1F")
      }
      .width("100%")
      .margin({ top: 6 })
      .alignItems(VerticalAlign.Center)
    }
    .width("100%")
    .padding(14)
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
