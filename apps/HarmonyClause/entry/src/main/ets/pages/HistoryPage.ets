import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { BusinessError } from "@ohos.base";
import { CalcRecord } from "../model/CalcRecord";
import { CalcDao } from "../db/CalcDao";
import { CaseService } from "../service/CaseService";
import { EmptyView } from "../components/EmptyView";
import { DateUtil } from "../util/DateUtil";

@Entry
@Component
struct HistoryPage {
  @State list: CalcRecord[] = [];
  @State loaded: boolean = false;
  private params: Record<string, Object> = router.getParams() as Record<string, Object>;

  async aboutToAppear(): Promise<void> {
    await this.load();
  }

  private async load(): Promise<void> {
    try {
      this.list = await CalcDao.queryAll();
    } catch (err) {
      const e = err as BusinessError;
      console.error(`HistoryPage.load failed: code=${e.code}, message=${e.message}`);
      this.list = [];
    }
    this.loaded = true;
  }

  private kindLabel(k: string): string {
    if (k === "severance") {
      return "离职补偿";
    }
    if (k === "overtime") {
      return "加班费";
    }
    if (k === "annual") {
      return "年假折算";
    }
    return k;
  }

  private kindColor(k: string): string {
    if (k === "severance") {
      return "#0E5C8A";
    }
    if (k === "overtime") {
      return "#D98C1F";
    }
    if (k === "annual") {
      return "#2E9E6B";
    }
    return "#7A8A99";
  }

  private removeOne(id: number): void {
    CalcDao.remove(id).then(() => {
      CaseService.refresh();
      promptAction.showToast({ message: "已删除" });
      this.load();
    });
  }

  private confirmClear(): void {
    AlertDialog.show({
      title: "清空计算历史",
      message: "会删除全部计算记录，且不可恢复。",
      primaryButton: {
        value: "取消",
        action: () => {
        }
      },
      secondaryButton: {
        value: "清空",
        fontColor: "#E5484D",
        action: () => {
          this.doClear();
        }
      }
    });
  }

  private doClear(): void {
    CalcDao.clearAll().then(() => {
      CaseService.refresh();
      promptAction.showToast({ message: "已清空" });
      this.load();
    });
  }

  private keyOf(r: CalcRecord): string {
    return r.id.toString() + "_" + r.kind + "_" + r.summary + "_" + r.createdAt.toString();
  }

  build() {
    Column() {
      Row() {
        Text("‹")
          .fontSize(26)
          .fontColor("#16232E")
          .width(40)
          .onClick(() => {
            router.back();
          })
        Text("计算历史")
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text("清空")
          .fontSize(14)
          .fontColor("#0E5C8A")
          .width(40)
          .textAlign(TextAlign.End)
          .onClick(() => {
            if (this.list.length > 0) {
              this.confirmClear();
            }
          })
      }
      .width("100%")
      .height(52)
      .padding({ left: 8, right: 8 })

      Scroll() {
        Column() {
          if (this.loaded && this.list.length === 0) {
            EmptyView({
              icon: "🧮",
              text: "暂无计算记录",
              hint: "在「计算」页完成一次计算后会出现在这里"
            })
          } else {
            ForEach(this.list, (r: CalcRecord) => {
              Column() {
                Row() {
                  Text(this.kindLabel(r.kind))
                    .fontSize(11)
                    .fontColor(this.kindColor(r.kind))
                    .backgroundColor("#F4F7FA")
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(8)
                  Text(r.summary)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .layoutWeight(1)
                    .margin({ left: 10 })
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text("删除")
                    .fontSize(12)
                    .fontColor("#E5484D")
                    .margin({ left: 8 })
                    .onClick(() => {
                      this.removeOne(r.id);
                    })
                }
                .width("100%")
                .alignItems(VerticalAlign.Top)

                Text(DateUtil.fmtDateTime(r.createdAt))
                  .fontSize(11)
                  .fontColor("#A5B1BD")
                  .width("100%")
                  .margin({ top: 6 })
              }
              .width("100%")
              .padding(14)
              .backgroundColor("#FFFFFF")
              .borderRadius(12)
              .margin({ bottom: 10 })
            }, (r: CalcRecord) => this.keyOf(r))
          }
        }
        .width("100%")
        .padding(16)
      }
      .width("100%")
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
