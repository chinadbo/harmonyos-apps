import { SpeciesItem } from '../data/Species';
import { NumUtil } from '../util/NumUtil';

@Component
export struct SpeciesCard {
  @Prop item: SpeciesItem | null = null;
  @Prop selected: boolean = false;
  @Prop selectable: boolean = false;
  @Prop onTap: () => void = () => {};

  private waterColor(wt: string): string {
    if (wt === "海水") {
      return "#0B6E8A";
    }
    if (wt === "汽水") {
      return "#2E9E6B";
    }
    return "#17A2B8";
  }

  build() {
    if (this.item != null) {
      Row() {
        Text(this.item.name.length > 2 ? this.item.name.substring(0, 2) : this.item.name)
          .width(40)
          .height(40)
          .borderRadius(20)
          .backgroundColor(this.waterColor(this.item.waterType))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor("#FFFFFF")
          .textAlign(TextAlign.Center)

        Column() {
          Row() {
            Text(this.item.name)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor("#12222B")
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.item.latin)
              .fontSize(11)
              .fontStyle(FontStyle.Italic)
              .fontColor("#7A8A99")
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ left: 6 })
              .layoutWeight(1)
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)

          Text(this.item.group + " · " + this.item.waterType + " · 成体 " +
            NumUtil.fmt(this.item.adultCm, 1) + " cm · 最小 " + this.item.minTankL + " L")
            .fontSize(11)
            .fontColor("#7A8A99")
            .margin({ top: 4 })

          Text("温度 " + NumUtil.fmt(this.item.tempMin, 1) + "–" + NumUtil.fmt(this.item.tempMax, 1) +
            "℃ · pH " + NumUtil.fmt(this.item.phMin, 1) + "–" + NumUtil.fmt(this.item.phMax, 1))
            .fontSize(11)
            .fontColor("#7A8A99")
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })

        if (this.selectable) {
          Text(this.selected ? "✓" : "")
            .width(22)
            .height(22)
            .borderRadius(11)
            .backgroundColor(this.selected ? "#0B6E8A" : "#FFFFFF")
            .border({ width: 1, color: this.selected ? "#0B6E8A" : "#E3EDF1" })
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor("#FFFFFF")
            .textAlign(TextAlign.Center)
            .margin({ left: 8 })
        }
      }
      .width("100%")
      .backgroundColor("#FFFFFF")
      .borderRadius(12)
      .border({ width: 1, color: this.selected ? "#0B6E8A" : "#E3EDF1" })
      .padding(12)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.onTap();
      })
    }
  }
}
