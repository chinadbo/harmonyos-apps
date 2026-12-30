import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { BusinessError } from "@ohos.base";
import { TimelineEvent } from "../model/TimelineEvent";
import { TimelineDao } from "../db/TimelineDao";
import { CaseService } from "../service/CaseService";
import { CalcField } from "../components/CalcField";
import { SectionCard } from "../components/SectionCard";
import { EmptyView } from "../components/EmptyView";
import { DateUtil } from "../util/DateUtil";

@Entry
@Component
struct TimelinePage {
  @State events: TimelineEvent[] = [];
  @State caseId: number = 0;
  @State showAdd: boolean = false;
  @State newDate: string = DateUtil.today();
  @State newTitle: string = "";
  @State newDetail: string = "";
  @State loaded: boolean = false;
  private params: Record<string, Object> = router.getParams() as Record<string, Object>;

  private paramNumber(key: string): number {
    const p: Record<string, Object> | null | undefined = this.params;
    if (p === undefined || p === null) {
      return 0;
    }
    const v: Object | undefined = p[key];
    if (v === undefined || v === null) {
      return 0;
    }
    const n = Number(v);
    return isNaN(n) ? 0 : n;
  }

  async aboutToAppear(): Promise<void> {
    this.caseId = this.paramNumber("caseId");
    await this.load();
  }

  private async load(): Promise<void> {
    try {
      this.events = await TimelineDao.byCase(this.caseId);
    } catch (err) {
      const e = err as BusinessError;
      console.error(`TimelinePage.load failed: code=${e.code}, message=${e.message}`);
      this.events = [];
    }
    this.loaded = true;
  }

  private async addEvent(): Promise<void> {
    const d = this.newDate.trim();
    const t = this.newTitle.trim();
    if (t.length === 0) {
      promptAction.showToast({ message: "请填写事件标题" });
      return;
    }
    if (!DateUtil.isValidDate(d)) {
      promptAction.showToast({ message: "日期格式应为 YYYY-MM-DD" });
      return;
    }
    const ev = new TimelineEvent();
    ev.id = 0;
    ev.caseId = this.caseId;
    ev.eventDate = d;
    ev.title = t;
    ev.detail = this.newDetail.trim();
    ev.createdAt = DateUtil.nowTs();
    try {
      const newId = await TimelineDao.insert(ev);
      if (newId > 0) {
        await CaseService.refresh();
        this.newTitle = "";
        this.newDetail = "";
        this.newDate = DateUtil.today();
        this.showAdd = false;
        await this.load();
        promptAction.showToast({ message: "已添加" });
      } else {
        promptAction.showToast({ message: "保存失败，请重试" });
      }
    } catch (err) {
      const e = err as BusinessError;
      console.error(`TimelinePage.addEvent failed: code=${e.code}, message=${e.message}`);
      promptAction.showToast({ message: "保存失败，请重试" });
    }
  }

  private confirmRemove(item: TimelineEvent): void {
    AlertDialog.show({
      title: "删除事件",
      message: "确定删除「" + item.title + "」吗？",
      primaryButton: {
        value: "取消",
        action: () => {
        }
      },
      secondaryButton: {
        value: "删除",
        fontColor: "#E5484D",
        action: () => {
          this.doRemove(item.id);
        }
      }
    });
  }

  private doRemove(id: number): void {
    TimelineDao.remove(id).then(() => {
      CaseService.refresh();
      this.load();
    });
  }

  private keyOf(t: TimelineEvent): string {
    return t.id.toString() + "_" + t.eventDate + "_" + t.title + "_" + t.detail;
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
        Text("时间线")
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text(" ")
          .width(40)
      }
      .width("100%")
      .height(52)
      .padding({ left: 8, right: 8 })

      Scroll() {
        Column() {
          Button(this.showAdd ? "收起表单" : "添加事件")
            .width("100%")
            .height(44)
            .backgroundColor(this.showAdd ? "#7A8A99" : "#0E5C8A")
            .fontColor("#FFFFFF")
            .borderRadius(10)
            .fontSize(14)
            .margin({ bottom: 12 })
            .onClick(() => {
              this.showAdd = !this.showAdd;
            })

          if (this.showAdd) {
            SectionCard({ title: "新增事件" }) {
              CalcField({
                label: "日期",
                value: this.newDate,
                hint: "YYYY-MM-DD",
                numeric: false,
                onChange: (v: string) => {
                  this.newDate = v;
                }
              })
              CalcField({
                label: "标题",
                value: this.newTitle,
                hint: "如：收到解除通知",
                numeric: false,
                onChange: (v: string) => {
                  this.newTitle = v;
                }
              })
              TextArea({ text: this.newDetail, placeholder: "补充经过、在场人、关键原话" })
                .height(90)
                .fontSize(14)
                .backgroundColor("#F7FAFC")
                .borderRadius(8)
                .margin({ bottom: 12 })
                .onChange((v: string) => {
                  this.newDetail = v;
                })
              Button("确定")
                .width("100%")
                .height(42)
                .backgroundColor("#0E5C8A")
                .fontColor("#FFFFFF")
                .borderRadius(10)
                .fontSize(14)
                .onClick(() => {
                  this.addEvent();
                })
            }
          }

          if (this.loaded && this.events.length === 0) {
            EmptyView({
              icon: "🕒",
              text: "还没有时间线事件",
              hint: "记录入职、调岗、解除、沟通等关键节点"
            })
          } else {
            ForEach(this.events, (ev: TimelineEvent) => {
              Column() {
                Row() {
                  Text("●")
                    .fontSize(10)
                    .fontColor("#0E5C8A")
                    .margin({ top: 4 })
                  Column() {
                    Text(ev.eventDate)
                      .fontSize(12)
                      .fontColor("#17A2B8")
                      .width("100%")
                    Text(ev.title)
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor("#16232E")
                      .width("100%")
                      .margin({ top: 2 })
                    if (ev.detail.length > 0) {
                      Text(ev.detail)
                        .fontSize(12)
                        .fontColor("#7A8A99")
                        .width("100%")
                        .margin({ top: 4 })
                    }
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 10 })
                  Text("删除")
                    .fontSize(12)
                    .fontColor("#E5484D")
                    .margin({ left: 8 })
                    .onClick(() => {
                      this.confirmRemove(ev);
                    })
                }
                .width("100%")
                .alignItems(VerticalAlign.Top)
              }
              .width("100%")
              .padding(14)
              .backgroundColor("#FFFFFF")
              .borderRadius(12)
              .margin({ bottom: 10 })
            }, (ev: TimelineEvent) => this.keyOf(ev))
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
