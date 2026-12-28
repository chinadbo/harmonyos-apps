import common from "@ohos.app.ability.common";
import { DbUtil } from "../db/DbUtil";
import { RigsView } from "../views/RigsView";
import { StatsView } from "../views/StatsView";
import { CalcView } from "../views/CalcView";

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State refreshTick: number = 0;
  @State inited: boolean = false;
  @StorageLink("rig_refresh") @Watch("onExternalRefresh") rigRefresh: number = 0;

  async aboutToAppear(): Promise<void> {
    try {
      await DbUtil.getInstance().init(getContext(this) as common.UIAbilityContext);
      AppStorage.setOrCreate("rig_refresh", 0);
      this.inited = true;
    } catch (e) {
      console.error("Index init failed: " + JSON.stringify(e));
    }
  }

  onExternalRefresh(propName: string): void {
    this.refreshTick++;
  }

  @Builder
  tabBuilder(title: string, icon: string, index: number) {
    Column() {
      Text(icon)
        .fontSize(20)
        .opacity(this.tabIndex === index ? 1 : 0.45)
      Text(title)
        .fontSize(10)
        .fontColor(this.tabIndex === index ? "#0E5C8A" : "#7A8A99")
    }
    .width("100%")
    .height(48)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      if (!this.inited) {
        Column() {
          Text("初始化…")
            .fontSize(14)
            .fontColor("#7A8A99")
        }
        .width("100%")
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        Tabs({ index: this.tabIndex, barPosition: BarPosition.End }) {
          TabContent() {
            RigsView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("配置单", "🖥️", 0))

          TabContent() {
            StatsView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("统计", "📊", 1))

          TabContent() {
            CalcView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("计算", "⚡", 2))
        }
        .width("100%")
        .layoutWeight(1)
        .backgroundColor("#F4F7FA")
        .onChange((v: number) => {
          this.tabIndex = v;
          this.refreshTick++;
        })
      }
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
