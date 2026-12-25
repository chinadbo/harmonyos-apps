@Component
export struct StatBar {
  @Prop title: string = "";
  @Prop labels: string[] = [];
  @Prop values: number[] = [];
  @Prop color: string = "#0E5C8A";

  private maxValue(): number {
    let max: number = 0;
    for (let i = 0; i < this.values.length; i++) {
      const v: number = this.values[i];
      if (v > max) {
        max = v;
      }
    }
    return max > 0 ? max : 1;
  }

  private hasData(): boolean {
    for (let i = 0; i < this.values.length; i++) {
      if (this.values[i] > 0) {
        return true;
      }
    }
    return false;
  }

  private valueAt(index: number): number {
    if (index < 0 || index >= this.values.length) {
      return 0;
    }
    return this.values[index];
  }

  private barHeight(index: number): number {
    const v: number = this.valueAt(index);
    if (v <= 0) {
      return 0;
    }
    const h: number = (v / this.maxValue()) * 120;
    return h < 2 ? 2 : h;
  }

  private barKey(label: string, index: number): string {
    return index + "_" + label + "_" + this.valueAt(index);
  }

  build() {
    Column() {
      if (this.title !== "") {
        Text(this.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .margin({ bottom: 8 })
      }
      if (this.labels.length > 0 && this.hasData()) {
        Row() {
          ForEach(this.labels, (label: string, index: number) => {
            Column() {
              Column()
                .width("60%")
                .height(this.barHeight(index))
                .backgroundColor(this.color)
                .borderRadius({ topLeft: 4, topRight: 4 })
              Text(this.valueAt(index).toString())
                .fontSize(11)
                .fontColor("#7A8A99")
                .margin({ top: 4 })
              Text(label)
                .fontSize(10)
                .fontColor("#7A8A99")
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .textAlign(TextAlign.Center)
                .width("100%")
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .height("100%")
            .alignItems(HorizontalAlign.Center)
            .justifyContent(FlexAlign.End)
          }, (item: string, index: number) => this.barKey(item, index))
        }
        .width("100%")
        .height(160)
        .alignItems(VerticalAlign.Bottom)
      } else {
        Text("暂无数据")
          .fontSize(12)
          .fontColor("#7A8A99")
          .width("100%")
          .textAlign(TextAlign.Center)
          .padding({ top: 24, bottom: 24 })
      }
    }
    .width("100%")
    .padding(14)
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
