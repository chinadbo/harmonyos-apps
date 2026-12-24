import { Yarn } from "../model/Yarn";

function fmtYarnG(v: number): string {
  return (Math.round(v * 10) / 10).toString();
}

@Component
export struct YarnSwatch {
  @Prop yarn: Yarn = new Yarn();

  build() {
    Row() {
      Row()
        .width(44)
        .height(44)
        .borderRadius(8)
        .backgroundColor(this.yarn.swatchColor)
        .margin({ right: 12 })

      Column() {
        Text(this.yarn.brand + " " + this.yarn.colorName)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        Text(this.yarn.colorCode + " · " + this.yarn.material)
          .fontSize(12)
          .fontColor('#7A828C')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 2 })
        Text("剩余 " + fmtYarnG(this.yarn.remainingG) + "g / " + fmtYarnG(this.yarn.weightG) + "g")
          .fontSize(12)
          .fontColor('#2E9E6B')
          .width('100%')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(this.yarn.needleSuggest)
        .fontSize(11)
        .fontColor('#7A828C')
        .margin({ left: 8 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .padding(12)
    .margin({ bottom: 10 })
  }
}
