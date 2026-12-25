import { Site } from '../model/Site';

@Component
export struct SiteCard {
  @Prop site: Site;
  @Prop diveCount: number = 0;

  private difficultyColor(difficulty: string): string {
    if (difficulty === "入门") {
      return "#2E9E6B";
    }
    if (difficulty === "进阶") {
      return "#17A2B8";
    }
    if (difficulty === "进阶+") {
      return "#D98C1F";
    }
    if (difficulty === "技术") {
      return "#E5484D";
    }
    return "#7A8A99";
  }

  build() {
    Column() {
      Row() {
        Text(this.site.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
        Text(this.site.difficulty)
          .fontSize(11)
          .fontColor("#FFFFFF")
          .backgroundColor(this.difficultyColor(this.site.difficulty))
          .borderRadius(8)
          .padding(4)
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      Text(this.site.region + " · " + this.site.siteType)
        .fontSize(12)
        .fontColor("#7A8A99")
        .margin({ top: 6 })

      Row() {
        Text("最大 " + this.site.maxDepth + "m")
          .fontSize(12)
          .fontColor("#0E5C8A")
        Text(" · 已潜 " + this.diveCount + " 次")
          .fontSize(12)
          .fontColor("#7A8A99")
      }
      .width("100%")
      .margin({ top: 6 })

      if (this.site.bestSeason !== "") {
        Text("最佳季节 " + this.site.bestSeason)
          .fontSize(11)
          .fontColor("#7A8A99")
          .margin({ top: 6 })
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
