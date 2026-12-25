import common from "@ohos.app.ability.common";
import { DbUtil } from '../db/DbUtil';
import { LogView } from '../views/LogView';
import { SitesView } from '../views/SitesView';
import { StatsView } from '../views/StatsView';
import { GearView } from '../views/GearView';

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State refreshTick: number = 0;
  @State inited: boolean = false;
  @StorageLink("dive_refresh") @Watch("onExternalRefresh") diveRefresh: number = 0;

  async aboutToAppear(): Promise<void> {
    try {
      await DbUtil.getInstance().init(getContext(this) as common.UIAbilityContext);
    } catch (e) {
      console.error('Index.init failed', e);
    }
    AppStorage.setOrCreate("dive_refresh", 0);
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
        .height("100%")
        .justifyContent(FlexAlign.Center)
      } else {
        Tabs({ index: this.tabIndex, barPosition: BarPosition.End }) {
          TabContent() {
            LogView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("日志", "📘", 0))

          TabContent() {
            SitesView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("潜点", "🗺️", 1))

          TabContent() {
            StatsView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("统计", "📊", 2))

          TabContent() {
            GearView({ active: this.tabIndex, refreshTick: $refreshTick })
          }
          .tabBar(this.tabBuilder("装备", "🎒", 3))
        }
        .width("100%")
        .height("100%")
        .barHeight(56)
        .backgroundColor("#FFFFFF")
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
