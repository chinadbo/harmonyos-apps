import { TankBrief } from '../service/AquaService';
import { Options } from '../data/Options';
import { DateUtil } from '../util/DateUtil';
import { NumUtil } from '../util/NumUtil';

@Component
export struct TankCard {
  @Prop brief: TankBrief = new TankBrief();
  @Prop onTap: () => void = () => {};

  private scoreColor(): string {
    if (this.brief.lastScore < 0) {
      return "#A0AEB8";
    }
    if (this.brief.lastScore >= 85) {
      return "#2E9E6B";
    }
    if (this.brief.lastScore >= 60) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private scoreText(): string {
    if (this.brief.lastScore < 0) {
      return "未测";
    }
    return "分数 " + this.brief.lastScore;
  }

  private setupDays(): number {
    const d = DateUtil.daysSince(this.brief.tank.setupDate);
    return d < 0 ? 0 : d;
  }

  private paramText(): string {
    if (this.brief.paramDays < 0) {
      return "最近测水：未记录测水";
    }
    return "最近测水：" + this.brief.paramDays + " 天前";
  }

  private changeText(): string {
    if (this.brief.changeDays < 0) {
      return "最近换水：未记录";
    }
    return "最近换水：" + this.brief.changeDays + " 天前";
  }

  build() {
    Row() {
      Column()
        .width(4)
        .height(76)
        .borderRadius(2)
        .backgroundColor(Options.typeColor(this.brief.tank.type))
        .margin({ right: 10 })

      Column() {
        Row() {
          Text(this.brief.tank.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor("#12222B")
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          Text(this.brief.tank.type)
            .fontSize(10)
            .fontColor(Options.typeColor(this.brief.tank.type))
            .backgroundColor("#1A" + Options.typeColor(this.brief.tank.type).substring(1))
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(8)
            .margin({ left: 6 })

          Text(this.scoreText())
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.scoreColor())
            .margin({ left: 8 })
        }
        .width("100%")
        .alignItems(VerticalAlign.Center)

        Text("容量 " + NumUtil.fmt(this.brief.tank.capacityL, 1) + " L · 开缸 " + this.setupDays() +
          " 天 · 在缸 " + this.brief.fishCount + " 条")
          .fontSize(12)
          .fontColor("#7A8A99")
          .margin({ top: 6 })

        Row() {
          Text(this.paramText())
            .fontSize(11)
            .fontColor("#7A8A99")
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.changeText())
            .fontSize(11)
            .fontColor("#7A8A99")
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width("100%")
        .margin({ top: 4 })

        if (this.brief.todoCount > 0 && this.brief.todoText !== "") {
          Row() {
            Column()
              .width(6)
              .height(6)
              .borderRadius(3)
              .backgroundColor("#D98C1F")
              .margin({ right: 6 })
            Text(this.brief.todoText)
              .fontSize(12)
              .fontColor("#D98C1F")
              .layoutWeight(1)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
          .margin({ top: 6 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width("100%")
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .padding(14)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onTap();
    })
  }
}
