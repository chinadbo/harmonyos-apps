import router from "@ohos.router";
import { BusinessError } from "@ohos.base";
import { CaseItem } from "../model/Case";
import { CaseDao } from "../db/CaseDao";
import { CaseCard } from "../components/CaseCard";
import { EmptyView } from "../components/EmptyView";

@Component
export struct CasesView {
  @Prop active: number = 0;
  @Prop @Watch("onRefresh") refreshTick: number = 0;
  @State cases: CaseItem[] = [];
  @State loaded: boolean = false;

  onRefresh(propName: string): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.cases = await CaseDao.queryAll();
    } catch (err) {
      const e = err as BusinessError;
      console.error(`CasesView.load failed: code=${e.code}, message=${e.message}`);
      this.cases = [];
    }
    this.loaded = true;
  }

  private countOngoing(): number {
    let n = 0;
    for (let i = 0; i < this.cases.length; i++) {
      if (this.cases[i].status !== "已结案") {
        n++;
      }
    }
    return n;
  }

  private openDetail(id: number): void {
    const params: Record<string, Object> = { "id": id };
    router.pushUrl({ url: "pages/CaseDetail", params: params }).catch(() => {
    });
  }

  private openCreate(): void {
    const params: Record<string, Object> = { "id": 0 };
    router.pushUrl({ url: "pages/CaseEdit", params: params }).catch(() => {
    });
  }

  private keyOf(c: CaseItem): string {
    return c.id.toString() + "_" + c.title + "_" + c.status + "_" + c.startDate + "_" +
      c.endDate + "_" + c.monthlySalary.toString();
  }

  build() {
    Column() {
      Row() {
        Column() {
          Text(this.cases.length.toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor("#0E5C8A")
          Text("案件总数")
            .fontSize(11)
            .fontColor("#7A8A99")
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor("#FFFFFF")
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text(this.countOngoing().toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor("#17A2B8")
          Text("进行中")
            .fontSize(11)
            .fontColor("#7A8A99")
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor("#FFFFFF")
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width("100%")
      .padding({ left: 16, right: 16, top: 12, bottom: 4 })

      Stack({ alignContent: Alignment.BottomEnd }) {
        if (this.loaded && this.cases.length === 0) {
          Column() {
            EmptyView({ icon: "📁", text: "还没有案件", hint: "点右下角 + 新建第一个案件" })
          }
          .width("100%")
          .height("100%")
          .justifyContent(FlexAlign.Center)
        } else {
          List() {
            ForEach(this.cases, (c: CaseItem) => {
              ListItem() {
                CaseCard({
                  item: c,
                  onTap: (id: number) => {
                    this.openDetail(id);
                  }
                })
              }
            }, (c: CaseItem) => this.keyOf(c))
          }
          .width("100%")
          .height("100%")
          .layoutWeight(1)
          .padding({ left: 16, right: 16, top: 8 })
          .scrollBar(BarState.Off)
        }

        Button("+")
          .width(56)
          .height(56)
          .fontSize(28)
          .backgroundColor("#0E5C8A")
          .fontColor("#FFFFFF")
          .borderRadius(28)
          .margin({ right: 18, bottom: 18 })
          .onClick(() => {
            this.openCreate();
          })
      }
      .width("100%")
      .layoutWeight(1)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
