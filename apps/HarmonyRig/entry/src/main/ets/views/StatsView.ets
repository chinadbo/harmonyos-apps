import { StatsService, StatsSummary, CatSpend, CountItem } from "../service/StatsService";
import { PriceUtil } from "../util/PriceUtil";
import { SectionCard } from "../components/SectionCard";
import { StatBar } from "../components/StatBar";

@Component
export struct StatsView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link @Watch("onTickChange") refreshTick: number;
  @State rigCount: number = 0;
  @State partCount: number = 0;
  @State totalSpend: number = 0;
  @State avgBudget: number = 0;
  @State avgRigSpend: number = 0;
  @State maxRigSpend: number = 0;
  @State catLabels: string[] = [];
  @State catValues: number[] = [];
  @State purposeLabels: string[] = [];
  @State purposeValues: number[] = [];
  @State statusLabels: string[] = [];
  @State statusValues: number[] = [];

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    this.load();
  }

  onTickChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const s: StatsSummary = await StatsService.summary();
      this.rigCount = s.rigCount;
      this.partCount = s.partCount;
      this.totalSpend = s.totalSpend;
      this.avgBudget = s.avgBudget;
      this.avgRigSpend = s.avgRigSpend;
      this.maxRigSpend = s.maxRigSpend;

      const cats: CatSpend[] = await StatsService.categorySpend(6);
      const cLabels: string[] = [];
      const cValues: number[] = [];
      for (let i: number = 0; i < cats.length; i++) {
        cLabels.push(cats[i].label);
        cValues.push(cats[i].value);
      }
      this.catLabels = cLabels;
      this.catValues = cValues;

      const purposes: CountItem[] = await StatsService.purposeDistribution();
      const pLabels: string[] = [];
      const pValues: number[] = [];
      for (let i: number = 0; i < purposes.length; i++) {
        pLabels.push(purposes[i].label);
        pValues.push(purposes[i].value);
      }
      this.purposeLabels = pLabels;
      this.purposeValues = pValues;

      const statuses: CountItem[] = await StatsService.statusDistribution();
      const sLabels: string[] = [];
      const sValues: number[] = [];
      for (let i: number = 0; i < statuses.length; i++) {
        sLabels.push(statuses[i].label);
        sValues.push(statuses[i].value);
      }
      this.statusLabels = sLabels;
      this.statusValues = sValues;
    } catch (e) {
      console.error("StatsView load failed: " + JSON.stringify(e));
    }
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text(this.rigCount.toString())
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor("#0E5C8A")
            Text("配置单数")
              .fontSize(11)
              .fontColor("#7A8A99")
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor("#FFFFFF")
          .borderRadius(12)
          .padding(14)
          .margin({ left: 4, right: 4 })

          Column() {
            Text(this.partCount.toString())
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor("#0E5C8A")
            Text("部件总数")
              .fontSize(11)
              .fontColor("#7A8A99")
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor("#FFFFFF")
          .borderRadius(12)
          .padding(14)
          .margin({ left: 4, right: 4 })

          Column() {
            Text(PriceUtil.fmtYuan(this.totalSpend))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor("#0E5C8A")
            Text("总花费")
              .fontSize(11)
              .fontColor("#7A8A99")
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor("#FFFFFF")
          .borderRadius(12)
          .padding(14)
          .margin({ left: 4, right: 4 })
        }
        .width("100%")
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 12 })

        SectionCard({ title: "分类花费 TOP6" }) {
          StatBar({ title: "", labels: this.catLabels, values: this.catValues })
        }

        SectionCard({ title: "用途分布" }) {
          StatBar({ title: "", labels: this.purposeLabels, values: this.purposeValues, color: "#17A2B8" })
        }

        SectionCard({ title: "状态分布" }) {
          StatBar({ title: "", labels: this.statusLabels, values: this.statusValues, color: "#2E9E6B" })
        }

        SectionCard({ title: "平均数据" }) {
          Column() {
            Text("平均预算 " + PriceUtil.fmtYuan(this.avgBudget))
              .fontSize(13)
              .fontColor("#16232E")
            Text("平均单套花费 " + PriceUtil.fmtYuan(this.avgRigSpend))
              .fontSize(13)
              .fontColor("#16232E")
              .margin({ top: 6 })
            Text("最贵单套 " + PriceUtil.fmtYuan(this.maxRigSpend))
              .fontSize(13)
              .fontColor("#16232E")
              .margin({ top: 6 })
          }
          .width("100%")
          .alignItems(HorizontalAlign.Start)
        }

        Text("数据仅存本机，不上传云端")
          .fontSize(11)
          .fontColor("#7A8A99")
          .margin({ top: 8 })
      }
      .width("100%")
      .padding({ left: 16, right: 16, top: 16, bottom: 24 })
      .alignItems(HorizontalAlign.Center)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
  }
}
