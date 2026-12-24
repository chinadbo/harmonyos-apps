import { Project } from "../model/Project";
import { GaugeService } from "../service/GaugeService";

@Component
export struct ProjectCard {
  @Prop project: Project = new Project();
  @Prop yarnName: string = "";

  statusColor(status: string): string {
    if (status === "进行中") {
      return "#2E9E6B";
    }
    if (status === "已完成") {
      return "#7A4E2D";
    }
    if (status === "计划") {
      return "#7A828C";
    }
    if (status === "搁置") {
      return "#D98C1F";
    }
    return "#7A828C";
  }

  percent(): number {
    return GaugeService.progressPercent(this.project.currentRows, this.project.targetRows);
  }

  build() {
    Column() {
      Row() {
        Text(this.project.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.project.status)
          .fontSize(11)
          .fontColor('#FFFFFF')
          .backgroundColor(this.statusColor(this.project.status))
          .borderRadius(8)
          .padding(4)
      }
      .width('100%')

      Row() {
        Text(this.project.craftType + " · " + this.project.needleSize)
          .fontSize(12)
          .fontColor('#7A828C')
      }
      .width('100%')
      .margin({ top: 6 })

      Progress({ value: this.percent(), total: 100, type: ProgressType.Linear })
        .color('#7A4E2D')
        .backgroundColor('#ECEFF3')
        .style({ strokeWidth: 6 })
        .width('100%')
        .margin({ top: 8 })

      Row() {
        Text('行数 ' + this.project.currentRows + (this.project.targetRows > 0 ? ' / ' + this.project.targetRows : ''))
          .fontSize(12)
          .fontColor('#7A828C')
          .layoutWeight(1)
        Text(this.percent() + '%')
          .fontSize(12)
          .fontColor('#7A4E2D')
      }
      .width('100%')
      .margin({ top: 6 })

      if (this.yarnName !== '') {
        Text('线材：' + this.yarnName)
          .fontSize(11)
          .fontColor('#7A828C')
          .width('100%')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .padding(14)
    .margin({ bottom: 12 })
  }
}
