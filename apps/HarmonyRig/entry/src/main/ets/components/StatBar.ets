@Component
export struct StatBar {
  @Prop title: string = "";
  @Prop labels: string[] = [];
  @Prop values: number[] = [];
  @Prop color: string = "#0E5C8A";

  private maxVal(): number {
    if (this.values.length === 0) {
      return 0;
    }
    let m: number = 0;
    for (let i: number = 0; i < this.values.length; i++) {
      const v: number = this.values[i];
      if (v > m) {
        m = v;
      }
    }
    return m;
  }

  private barHeight(idx: number): number {
    if (idx < 0 || idx >= this.values.length || this.values.length === 0) {
      return 0;
    }
    let max: number = this.maxVal();
    if (max <= 0) {
      max = 1;
    }
    const h: number = Math.round(this.values[idx] / max * 120);
    if (h < 2) {
      return 2;
    }
    return h;
  }

  private valueText(idx: number): string {
    if (idx < 0 || idx >= this.values.length) {
      return "";
    }
    return this.values[idx].toString();
  }

  build() {
    Column() {
      if (this.title.length > 0) {
        Text(this.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .margin({ bottom: 8 })
      }
      if (this.maxVal() <= 0) {
        Text("暂无数据")
          .fontSize(13)
          .fontColor("#7A8A99")
          .padding(12)
      } else {
        Row() {
          ForEach(this.labels, (label: string, idx: number) => {
            Column() {
              Column()
                .width("60%")
                .height(this.barHeight(idx))
                .backgroundColor(this.color)
                .borderRadius({ topLeft: 4, topRight: 4 })
              Text(this.valueText(idx))
                .fontSize(11)
                .fontColor("#7A8A99")
              Text(label)
                .fontSize(10)
                .fontColor("#7A8A99")
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .justifyContent(FlexAlign.End)
          }, (label: string, idx: number) => idx.toString() + "_" + label + "_" + this.values[idx])
        }
        .width("100%")
        .height(170)
        .alignItems(VerticalAlign.Bottom)
      }
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(14)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
