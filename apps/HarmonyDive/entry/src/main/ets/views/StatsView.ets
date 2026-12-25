import router from "@ohos.router";
import { DiveService, MonthCount, DepthBucket, SiteStat } from '../service/DiveService';
import { StatsService, StatsSummary } from '../service/StatsService';
import { SectionCard } from '../components/SectionCard';
import { StatBar } from '../components/StatBar';

@Component
export struct StatsView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link @Watch("onRefreshTickChange") refreshTick: number;
  @State diveCount: number = 0;
  @State totalHours: number = 0;
  @State maxDepth: number = 0;
  @State avgDepth: number = 0;
  @State avgSac: number = 0;
  @State monthLabels: string[] = [];
  @State monthValues: number[] = [];
  @State depthLabels: string[] = [];
  @State depthValues: number[] = [];
  @State siteLabels: string[] = [];
  @State siteValues: number[] = [];
  @State gearText: string = "";

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    if (this.active === 2) {
      this.load();
    }
  }

  onRefreshTickChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const summary: StatsSummary = await StatsService.summary();
      this.diveCount = summary.diveCount;
      this.totalHours = Math.round((summary.totalMinutes / 60) * 10) / 10;
      this.maxDepth = Math.round(summary.maxDepth * 10) / 10;
      this.avgDepth = Math.round(summary.avgDepth * 10) / 10;
      this.avgSac = summary.avgSac;

      const monthly: MonthCount[] = await DiveService.monthlyCount(6);
      const mLabels: string[] = [];
      const mValues: number[] = [];
      for (let i = 0; i < monthly.length; i++) {
        mLabels.push(monthly[i].label);
        mValues.push(monthly[i].value);
      }
      this.monthLabels = mLabels;
      this.monthValues = mValues;

      const depths: DepthBucket[] = await DiveService.depthDistribution();
      const dLabels: string[] = [];
      const dValues: number[] = [];
      for (let i = 0; i < depths.length; i++) {
        dLabels.push(depths[i].label);
        dValues.push(depths[i].value);
      }
      this.depthLabels = dLabels;
      this.depthValues = dValues;

      const sites: SiteStat[] = await DiveService.topSites(5);
      const sLabels: string[] = [];
      const sValues: number[] = [];
      for (let i = 0; i < sites.length; i++) {
        sLabels.push(sites[i].name);
        sValues.push(sites[i].count);
      }
      this.siteLabels = sLabels;
      this.siteValues = sValues;

      this.gearText = await StatsService.gearSummary();
    } catch (e) {
      console.error('StatsView.load failed', e);
    }
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Row() {
            Column() {
              Text('' + this.diveCount)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor("#0E5C8A")
              Text("总潜数")
                .fontSize(11)
                .fontColor("#7A8A99")
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .padding(14)
            .backgroundColor("#FFFFFF")
            .borderRadius(12)
            .alignItems(HorizontalAlign.Center)

            Column() {
              Text('' + this.totalHours)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor("#0E5C8A")
              Text("总时长 h")
                .fontSize(11)
                .fontColor("#7A8A99")
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .padding(14)
            .backgroundColor("#FFFFFF")
            .borderRadius(12)
            .alignItems(HorizontalAlign.Center)
            .margin({ left: 8, right: 8 })

            Column() {
              Text('' + this.maxDepth)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor("#0E5C8A")
              Text("最深 m")
                .fontSize(11)
                .fontColor("#7A8A99")
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .padding(14)
            .backgroundColor("#FFFFFF")
            .borderRadius(12)
            .alignItems(HorizontalAlign.Center)
          }
          .width("100%")
          .alignItems(VerticalAlign.Top)
          .margin({ bottom: 12 })

          SectionCard({ title: "近 6 月潜水次数" }) {
            StatBar({ title: "", labels: this.monthLabels, values: this.monthValues })
          }

          SectionCard({ title: "最大深度分布" }) {
            StatBar({ title: "", labels: this.depthLabels, values: this.depthValues, color: "#17A2B8" })
          }

          SectionCard({ title: "常去潜点 TOP5" }) {
            StatBar({ title: "", labels: this.siteLabels, values: this.siteValues, color: "#2E9E6B" })
          }

          SectionCard({ title: "平均数据" }) {
            Column() {
              Text("平均最大深度 " + this.avgDepth + " m")
                .fontSize(13)
                .fontColor("#16232E")
              Text("平均 SAC " + this.avgSac + " L/min")
                .fontSize(13)
                .fontColor("#16232E")
                .margin({ top: 6 })
              Text(this.gearText)
                .fontSize(13)
                .fontColor("#16232E")
                .margin({ top: 6 })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          Row() {
            Button("免减压极限表")
              .fontSize(14)
              .fontColor("#FFFFFF")
              .backgroundColor("#0E5C8A")
              .height(40)
              .layoutWeight(1)
              .onClick(() => {
                router.pushUrl({ url: "pages/NdlPage" });
              })
          }
          .width("100%")

          Text("数据仅存本机，不上传云端")
            .fontSize(11)
            .fontColor("#7A8A99")
            .width("100%")
            .textAlign(TextAlign.Center)
            .margin({ top: 10, bottom: 8 })
        }
        .width("100%")
      }
      .layoutWeight(1)
      .width("100%")
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
    .padding(16)
    .backgroundColor("#F4F7FA")
  }
}
