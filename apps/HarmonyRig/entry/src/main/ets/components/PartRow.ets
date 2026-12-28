import { Part } from '../model/Part';
import { PriceUtil } from '../util/PriceUtil';

@Component
export struct PartRow {
  @Prop part: Part = new Part();

  private categoryColor(c: string): string {
    if (c === "CPU") {
      return "#E5484D";
    }
    if (c === "主板") {
      return "#0E5C8A";
    }
    if (c === "内存") {
      return "#17A2B8";
    }
    if (c === "显卡") {
      return "#4A3F8A";
    }
    if (c === "存储") {
      return "#2E9E6B";
    }
    if (c === "电源") {
      return "#D98C1F";
    }
    if (c === "机箱") {
      return "#7A8A99";
    }
    if (c === "散热") {
      return "#17A2B8";
    }
    if (c === "显示器") {
      return "#0E5C8A";
    }
    return "#7A8A99";
  }

  private brandLine(): string {
    return this.part.brand + (this.part.tdp > 0 ? " · " + this.part.tdp + "W" : "");
  }

  build() {
    Row() {
      Column() {
        Row() {
          Text(this.part.category)
            .fontSize(11)
            .fontColor("#FFFFFF")
            .backgroundColor(this.categoryColor(this.part.category))
            .borderRadius(6)
            .padding(3)
          Text(this.part.name)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor("#16232E")
            .margin({ left: 6 })
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width("100%")
        .alignItems(VerticalAlign.Center)
        Text(this.brandLine())
          .fontSize(11)
          .fontColor("#7A8A99")
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      Column() {
        Text(PriceUtil.fmtYuan(this.part.price * this.part.qty))
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor("#0E5C8A")
        Text("×" + this.part.qty)
          .fontSize(11)
          .fontColor("#7A8A99")
      }
      .alignItems(HorizontalAlign.End)
      .margin({ left: 8 })
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(12)
    .margin({ bottom: 10 })
    .alignItems(VerticalAlign.Center)
  }
}
