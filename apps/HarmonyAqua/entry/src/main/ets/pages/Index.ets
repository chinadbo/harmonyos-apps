import promptAction from "@ohos.promptAction";
import common from "@ohos.app.ability.common";
import { DbUtil } from '../db/DbUtil';
import { TankView } from '../views/TankView';
import { WaterView } from '../views/WaterView';
import { SpeciesView } from '../views/SpeciesView';
import { ToolsView } from '../views/ToolsView';

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State refreshTick: number = 0;
  @State inited: boolean = false;
  @StorageLink("aqua_refresh") @Watch("onExternalRefresh") aquaRefresh: number = 0;

  async aboutToAppear(): Promise<void> {
    AppStorage.setOrCreate("aqua_refresh", 0);
    try {
      await DbUtil.getInstance().init(getContext(this) as common.UIAbilityContext);
      this.inited = true;
      this.refreshTick++;
    } catch (e) {
      promptAction.showToast({ message: "数据库初始化失败" });
    }
  }

  onExternalRefresh(propName: string): void {
    this.refreshTick++;
  }

  onPageShow(): void {
    this.refreshTick++;
  }

  private tabEmoji(idx: number): string {
    if (idx === 0) {
      return "🐟";
    }
    if (idx === 1) {
      return "💧";
    }
    if (idx === 2) {
      return "📖";
    }
    return "🛠";
  }

  @Builder
  barItem(label: string, idx: number) {
    Column() {
      Text(this.tabEmoji(idx))
        .fontSize(20)
        .fontColor(this.tabIndex === idx ? "#0B6E8A" : "#7A8A99")
      Text(label)
        .fontSize(10)
        .fontColor(this.tabIndex === idx ? "#0B6E8A" : "#7A8A99")
        .margin({ top: 2 })
    }
    .width("100%")
    .height("100%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      if (this.inited) {
        Tabs({ barPosition: BarPosition.End, index: this.tabIndex }) {
          TabContent() {
            TankView({ active: this.tabIndex, refreshTick: this.refreshTick })
          }.tabBar(this.barItem("鱼缸", 0))

          TabContent() {
            WaterView({ active: this.tabIndex, refreshTick: this.refreshTick })
          }.tabBar(this.barItem("水质", 1))

          TabContent() {
            SpeciesView({ active: this.tabIndex, refreshTick: this.refreshTick })
          }.tabBar(this.barItem("图鉴", 2))

          TabContent() {
            ToolsView({ active: this.tabIndex, refreshTick: this.refreshTick })
          }.tabBar(this.barItem("工具", 3))
        }
        .vertical(false)
        .barHeight(56)
        .backgroundColor("#FFFFFF")
        .onChange((v: number) => {
          if (v !== this.tabIndex) {
            this.tabIndex = v;
            this.refreshTick++;
          }
        })
        .width("100%")
        .height("100%")
      } else {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color("#0B6E8A")
        }
        .width("100%")
        .height("100%")
        .justifyContent(FlexAlign.Center)
      }
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F2F7F9")
  }
}
