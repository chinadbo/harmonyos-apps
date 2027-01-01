import router from "@ohos.router";
import { TankStats, AquaService } from '../service/AquaService';
import { SpeciesRepo } from '../data/Species';
import { SectionCard } from '../components/SectionCard';

@Component
export struct ToolsView {
  @Prop active: number = 0;
  @Prop @Watch("onRefresh") refreshTick: number = 0;
  @State stats: TankStats = new TankStats();
  @State loaded: boolean = false;

  aboutToAppear(): void {
    if (this.active === 3) {
      this.load();
    }
  }

  onRefresh(propName: string): void {
    if (this.active === 3) {
      this.load();
    }
  }

  async load(): Promise<void> {
    this.stats = await AquaService.tankStats();
    this.loaded = true;
  }

  @Builder
  statRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor("#7A8A99")
        .layoutWeight(1)
      Text(value)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor("#12222B")
    }
    .width("100%")
    .alignItems(VerticalAlign.Center)
    .padding({ top: 7, bottom: 7 })
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Text("工具")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor("#12222B")
            .width("100%")
            .margin({ bottom: 12 })

          Row() {
            Text("💧")
              .fontSize(26)
              .margin({ right: 12 })
            Column() {
              Text("换水计算器")
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor("#12222B")
              Text("按缸容算换水量、海水配盐量、温差提醒")
                .fontSize(12)
                .fontColor("#7A8A99")
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            Text("→")
              .fontSize(18)
              .fontColor("#17A2B8")
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
          .backgroundColor("#FFFFFF")
          .borderRadius(12)
          .padding(14)
          .margin({ bottom: 12 })
          .onClick(() => {
            router.pushUrl({ url: "pages/CalcPage" });
          })

          Row() {
            Text("🧽")
              .fontSize(26)
              .margin({ right: 12 })
            Column() {
              Text("维护日志")
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor("#12222B")
              Text("换水/洗滤棉/清底沙/修剪水草记录")
                .fontSize(12)
                .fontColor("#7A8A99")
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            Text("→")
              .fontSize(18)
              .fontColor("#17A2B8")
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
          .backgroundColor("#FFFFFF")
          .borderRadius(12)
          .padding(14)
          .margin({ bottom: 12 })
          .onClick(() => {
            router.pushUrl({ url: "pages/MaintPage" });
          })

          SectionCard({ title: "数据概览" }) {
            Column() {
              this.statRow("鱼缸", "" + this.stats.tankCount)
              this.statRow("测水记录", "" + this.stats.paramCount)
              this.statRow("鱼只", "" + this.stats.fishCount)
              this.statRow("维护记录", "" + this.stats.maintCount)
              this.statRow("内置物种", SpeciesRepo.count() + " 条")
            }
            .width("100%")
          }
          .margin({ bottom: 12 })

          SectionCard({ title: "关于" }) {
            Column() {
              Text("HarmonyAqua · 水族箱养护管家")
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor("#12222B")
                .width("100%")
              Text("版本 1.0.0")
                .fontSize(12)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ top: 6 })
              Text("全部数据仅存本机，不联网、无账号")
                .fontSize(12)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ top: 6 })
              Text("水质判定与混养建议仅供参考，不构成专业意见")
                .fontSize(12)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 6 })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .margin({ bottom: 12 })
        }
        .width("100%")
        .padding(14)
        .alignItems(HorizontalAlign.Start)
      }
      .width("100%")
      .height("100%")
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
  }
}
