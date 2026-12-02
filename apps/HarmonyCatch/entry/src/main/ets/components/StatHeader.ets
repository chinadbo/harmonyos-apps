import { FormatUtils } from '../utils/FormatUtils';

@Component
export struct StatHeader {
  @Prop totalCount: number = 0;
  @Prop totalWeightG: number = 0;
  @Prop speciesCount: number = 0;
  @Prop tripCount: number = 0;
  @Prop unit: string = '公制';

  build() {
    Row() {
      this.cell(this.totalCount.toString(), '渔获尾数', '#1E3A43')
      Divider()
        .vertical(true)
        .height(30)
        .color('#EDF4F5')
      this.cell(FormatUtils.fmtWeight(this.totalWeightG, this.unit), '总重量', '#D98342')
      Divider()
        .vertical(true)
        .height(30)
        .color('#EDF4F5')
      this.cell(this.speciesCount.toString(), '鱼种数', '#3D8FBF')
      Divider()
        .vertical(true)
        .height(30)
        .color('#EDF4F5')
      this.cell(this.tripCount.toString(), '出钓次数', '#4F9D72')
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  cell(value: string, label: string, color: string) {
    Column({ space: 3 }) {
      Text(value)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(label)
        .fontSize(9)
        .fontColor('#8AA0A6')
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }
}
