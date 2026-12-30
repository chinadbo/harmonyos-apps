import { CaseItem } from "../model/Case";
import { caseTypeIcon, statusColor } from "../data/Options";
import { NumUtil } from "../util/NumUtil";

@Component
export struct CaseCard {
  @Prop item: CaseItem = new CaseItem();
  @Prop onTap: (id: number) => void = () => {};

  private orDash(s: string): string {
    return s.length > 0 ? s : "—";
  }

  private metaLine(): string {
    return this.orDash(this.item.company) + " · " + this.orDash(this.item.type)
      + " · " + this.orDash(this.item.city);
  }

  private dateLine(): string {
    if (this.item.startDate.length === 0) {
      return "未填写";
    }
    const end = this.item.endDate.length > 0 ? this.item.endDate : "至今";
    return this.item.startDate + " → " + end;
  }

  build() {
    Column() {
      Row() {
        Text(caseTypeIcon(this.item.type))
          .fontSize(20)
        Text(this.item.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
          .margin({ left: 8 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.item.status)
          .fontSize(11)
          .fontColor(statusColor(this.item.status))
      }
      .width("100%")
      Text(this.metaLine())
        .fontSize(12)
        .fontColor("#7A8A99")
        .margin({ top: 6 })
      Text(this.dateLine())
        .fontSize(12)
        .fontColor("#7A8A99")
        .margin({ top: 4 })
      if (this.item.monthlySalary > 0) {
        Text("月均工资 " + NumUtil.yuan(this.item.monthlySalary) + " 元")
          .fontSize(12)
          .fontColor("#17A2B8")
          .margin({ top: 4 })
      }
    }
    .width("100%")
    .padding(14)
    .backgroundColor("#FFFFFF")
    .borderRadius(12)
    .margin({ bottom: 12 })
    .onClick(() => {
      this.onTap(this.item.id);
    })
  }
}
