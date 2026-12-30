import common from "@ohos.app.ability.common";
import { DbUtil } from "../db/DbUtil";
import { DateUtil } from "../util/DateUtil";
import { CasesView } from "../views/CasesView";
import { CalcView } from "../views/CalcView";
import { ToolsView } from "../views/ToolsView";

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State refreshTick: number = 0;
  @State inited: boolean = false;
  @State initError: string = "";
  @StorageLink("clause_refresh") @Watch("onExternalRefresh") clauseRefresh: number = 0;

  onExternalRefresh(propName: string): void {
    this.refreshTick++;
  }

  async aboutToAppear(): Promise<void> {
    AppStorage.setOrCreate("clause_refresh", DateUtil.nowTs());
    try {
      await DbUtil.getInstance().init(getContext(this) as common.UIAbilityContext);
      this.inited = true;
    } catch (err) {
      this.initError = "初始化失败，请重启应用";
    }
  }

  @Builder
  buildBar(index: number, icon: string, label: string) {
    Column() {
      Text(icon)
        .fontSize(20)
        .fontColor(this.tabIndex === index ? "#0E5C8A" : "#A5B1BD")
      Text(label)
        .fontSize(11)
        .fontColor(this.tabIndex === index ? "#0E5C8A" : "#A5B1BD")
        .margin({ top: 2 })
    }
    .width("100%")
    .height("100%")
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      if (!this.inited) {
        Column() {
          Text(this.initError.length > 0 ? this.initError : "加载中…")
            .fontSize(14)
            .fontColor("#7A8A99")
        }
        .width("100%")
        .height("100%")
        .justifyContent(FlexAlign.Center)
        .backgroundColor("#F4F7FA")
      } else {
        Tabs({ barPosition: BarPosition.End, index: this.tabIndex }) {
          TabContent() {
            CasesView({ active: this.tabIndex, refreshTick: this.refreshTick })
          }
          .tabBar(this.buildBar(0, "📁", "案件"))

          TabContent() {
            CalcView({ active: this.tabIndex, refreshTick: this.refreshTick })
          }
          .tabBar(this.buildBar(1, "🧮", "计算"))

          TabContent() {
            ToolsView({ active: this.tabIndex, refreshTick: this.refreshTick })
          }
          .tabBar(this.buildBar(2, "🧰", "工具"))
        }
        .barHeight(58)
        .onChange((v: number) => {
          this.tabIndex = v;
          this.refreshTick++;
        })
        .width("100%")
        .height("100%")
        .backgroundColor("#FFFFFF")
      }
    }
    .width("100%")
    .height("100%")
  }
}
