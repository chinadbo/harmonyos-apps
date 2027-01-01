import { CompatPair, CompatResult } from '../model/CompatResult';
import { Options } from '../data/Options';

@Component
export struct CompatCard {
  @Prop result: CompatResult = new CompatResult();

  private levelColor(l: number): string {
    if (l === 0) {
      return "#2E9E6B";
    }
    if (l === 1) {
      return "#D98C1F";
    }
    if (l === 2) {
      return "#E5484D";
    }
    return "#7A8A99";
  }

  private pairLevelText(l: number): string {
    if (l === 0) {
      return "可";
    }
    if (l === 1) {
      return "注意";
    }
    if (l === 2) {
      return "不建议";
    }
    return "未知";
  }

  private reasonPairs(): CompatPair[] {
    const list: CompatPair[] = [];
    for (let i = 0; i < this.result.pairs.length; i++) {
      if (this.result.pairs[i].reason !== "") {
        list.push(this.result.pairs[i]);
      }
    }
    return list;
  }

  build() {
    Column() {
      Row() {
        Text(this.result.title !== "" ? this.result.title : Options.levelText(this.result.level))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.levelColor(this.result.level))
          .layoutWeight(1)
        Text("建议缸容 ≥ " + this.result.minTankL + " L")
          .fontSize(12)
          .fontColor("#0B6E8A")
          .backgroundColor("#1A0B6E8A")
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(10)
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      if (this.result.reasons.length > 0) {
        Column() {
          ForEach(this.result.reasons, (r: string, idx: number) => {
            Text("· " + r)
              .fontSize(13)
              .fontColor("#12222B")
              .width("100%")
              .margin({ top: idx === 0 ? 0 : 4 })
          }, (r: string, idx: number) => idx + "_" + r)
        }
        .width("100%")
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 10 })
      }

      if (this.reasonPairs().length > 0) {
        Column() {
          ForEach(this.reasonPairs(), (p: CompatPair, idx: number) => {
            Row() {
              Text(p.a + " × " + p.b)
                .fontSize(12)
                .fontColor("#12222B")
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(this.pairLevelText(p.level))
                .fontSize(11)
                .fontColor(this.levelColor(p.level))
                .backgroundColor("#1A" + this.levelColor(p.level).substring(1))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(8)
                .margin({ left: 8 })
            }
            .width("100%")
            .alignItems(VerticalAlign.Center)
            .margin({ top: idx === 0 ? 0 : 6 })
          }, (p: CompatPair, idx: number) => idx + "_" + p.a + "_" + p.b + "_" + p.level)
        }
        .width("100%")
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 10 })
        .margin({ top: 10 })
        .border({ width: { top: 1 }, color: "#E3EDF1" })
      }
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(14)
    .alignItems(HorizontalAlign.Start)
  }
}
