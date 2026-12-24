import common from "@ohos.app.ability.common";
import { DbUtil } from "../db/DbUtil";
import { ProjectView } from "../views/ProjectView";
import { CounterView } from "../views/CounterView";
import { ChartView } from "../views/ChartView";
import { YarnView } from "../views/YarnView";
import { StatsView } from "../views/StatsView";

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State refreshTick: number = 0;
  @StorageLink("knit_refresh") @Watch("onExternalRefresh") knitRefresh: number = 0;
  @State inited: boolean = false;

  async aboutToAppear(): Promise<void> {
    await DbUtil.getInstance().init(getContext(this) as common.UIAbilityContext);
    AppStorage.setOrCreate("knit_step", 1);
    AppStorage.setOrCreate("knit_vibrate", true);
    this.inited = true;
  }

  onExternalRefresh(): void {
    this.refreshTick++;
  }

  @Builder
  tabBuilder(title: string, icon: string, index: number) {
    Column() {
      Text(icon)
        .fontSize(20)
        .fontColor(this.tabIndex === index ? '#7A4E2D' : '#7A828C')
      Text(title)
        .fontSize(10)
        .fontColor(this.tabIndex === index ? '#7A4E2D' : '#7A828C')
        .margin({ top: 2 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      if (!this.inited) {
        Text("初始化…")
          .fontSize(15)
          .fontColor('#7A828C')
      } else {
        Tabs({ index: $$this.tabIndex, barPosition: BarPosition.End }) {
          TabContent() {
            ProjectView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("项目", "🧶", 0))

          TabContent() {
            CounterView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("计数", "🧮", 1))

          TabContent() {
            ChartView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("图解", "🗺️", 2))

          TabContent() {
            YarnView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("线材", "🧵", 3))

          TabContent() {
            StatsView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("统计", "📊", 4))
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F7F4EF')
        .barHeight(58)
        .onChange((v: number) => {
          this.tabIndex = v;
          this.refreshTick++;
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
    .justifyContent(FlexAlign.Center)
  }
}
