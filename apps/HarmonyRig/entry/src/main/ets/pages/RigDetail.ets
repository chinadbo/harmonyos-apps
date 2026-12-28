import router from "@ohos.router";
import { Rig } from "../model/Rig";
import { Part } from "../model/Part";
import { Issue } from "../model/Issue";
import { RigDao } from "../db/RigDao";
import { PartDao } from "../db/PartDao";
import { RigService } from "../service/RigService";
import { Compat } from "../util/Compat";
import { PriceUtil } from "../util/PriceUtil";
import { DateUtil } from "../util/DateUtil";
import { ScoreBar } from "../components/ScoreBar";
import { SectionCard } from "../components/SectionCard";
import { EmptyView } from "../components/EmptyView";
import { PartRow } from "../components/PartRow";

@Entry
@Component
struct RigDetail {
  @State r: Rig | null = null;
  @State parts: Part[] = [];
  @State issues: Issue[] = [];
  @State score: number = 0;
  @State loaded: boolean = false;
  @State totalPrice: number = 0;
  @State totalTdp: number = 0;
  @State psuWatt: number = 0;
  @StorageLink("rig_refresh") @Watch("onExternalRefresh") rigRefresh: number = 0;

  async aboutToAppear(): Promise<void> {
    await this.load();
  }

  onExternalRefresh(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const raw: Object = router.getParams();
      let id: number = 0;
      if (raw !== undefined && raw !== null) {
        const params: Record<string, Object> = raw as Record<string, Object>;
        id = Number(params["id"]);
      }
      if (isNaN(id) || id <= 0) {
        this.reset();
        this.loaded = true;
        return;
      }
      const rig: Rig | null = await RigDao.queryById(id);
      this.r = rig;
      if (rig === null) {
        this.reset();
        this.loaded = true;
        return;
      }
      const parts: Part[] = await PartDao.byRig(id);
      const issues: Issue[] = Compat.check(rig, parts);
      this.parts = parts;
      this.issues = issues;
      this.score = Compat.score(issues);
      this.totalPrice = PriceUtil.totalPrice(parts);
      this.totalTdp = PriceUtil.totalTdp(parts);
      let watt: number = 0;
      for (let i: number = 0; i < parts.length; i++) {
        if (parts[i].category === "电源") {
          watt = parts[i].watt;
          break;
        }
      }
      this.psuWatt = watt;
      this.loaded = true;
    } catch (e) {
      console.error("RigDetail load failed: " + JSON.stringify(e));
      this.loaded = true;
    }
  }

  private reset(): void {
    this.r = null;
    this.parts = [];
    this.issues = [];
    this.score = 0;
    this.totalPrice = 0;
    this.totalTdp = 0;
    this.psuWatt = 0;
  }

  async doRemove(): Promise<void> {
    const rig: Rig | null = this.r;
    if (rig === null) {
      return;
    }
    try {
      await RigService.removeRig(rig.id);
      AppStorage.setOrCreate("rig_refresh", DateUtil.nowTs());
      router.back();
    } catch (e) {
      console.error("RigDetail doRemove failed: " + JSON.stringify(e));
    }
  }

  @Builder
  kv(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor("#7A8A99")
        .layoutWeight(1)
      Text(value)
        .fontSize(13)
        .fontColor("#16232E")
    }
    .width("100%")
    .alignItems(VerticalAlign.Center)
    .margin({ bottom: 6 })
  }

  build() {
    Column() {
      Row() {
        Text("←")
          .fontSize(22)
          .fontColor("#16232E")
          .onClick(() => {
            router.back();
          })
        Text("配置单详情")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .margin({ left: 12 })
        Blank()
        Text("编辑")
          .fontSize(15)
          .fontColor("#0E5C8A")
          .onClick(() => {
            if (this.r !== null) {
              router.pushUrl({ url: "pages/RigEdit", params: { id: this.r!.id } });
            }
          })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (!this.loaded) {
        Column() {
          Text("加载中…")
            .fontSize(14)
            .fontColor("#7A8A99")
        }
        .width("100%")
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.r === null) {
        Column() {
          EmptyView({ icon: "🖥️", text: "配置单不存在", hint: "" })
        }
        .width("100%")
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            ScoreBar({
              score: this.score,
              verdict: this.score >= 90 ? "可下单" : (this.score >= 70 ? "有隐患" : "不建议下单"),
              errors: Compat.countErrors(this.issues),
              warns: Compat.countWarns(this.issues)
            })

            SectionCard({ title: "基本信息" }) {
              Column() {
                this.kv("用途", this.r!.purpose)
                this.kv("状态", this.r!.status)
                this.kv("创建日期", DateUtil.fmtDate(this.r!.createdAt))
                this.kv("备注", this.r!.notes.length > 0 ? this.r!.notes : "—")
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }

            SectionCard({ title: "部件清单 (" + this.parts.length + ")" }) {
              Column() {
                if (this.parts.length === 0) {
                  Text("还没有部件，点下方按钮添加")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                } else {
                  ForEach(this.parts, (p: Part) => {
                    Column() {
                      PartRow({ part: p })
                    }
                    .width("100%")
                    .onClick(() => {
                      router.pushUrl({ url: "pages/PartEdit", params: { rigId: this.r!.id, id: p.id } });
                    })
                  }, (p: Part) => p.id.toString() + "_" + p.name + "_" + p.price + "_" + p.qty + "_" + p.category)
                }
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }

            SectionCard({ title: "体检结果" }) {
              Column() {
                if (this.issues.length === 0) {
                  Text("全部通过 ✅")
                    .fontSize(14)
                    .fontColor("#2E9E6B")
                } else {
                  ForEach(this.issues, (it: Issue) => {
                    Row() {
                      Text("●")
                        .fontSize(10)
                        .fontColor(it.level === "error" ? "#E5484D" : (it.level === "warn" ? "#D98C1F" : "#17A2B8"))
                        .margin({ top: 4 })
                      Column() {
                        Text(it.title)
                          .fontSize(14)
                          .fontWeight(FontWeight.Bold)
                          .fontColor("#16232E")
                        Text(it.detail)
                          .fontSize(12)
                          .fontColor("#7A8A99")
                          .margin({ top: 2 })
                      }
                      .layoutWeight(1)
                      .margin({ left: 8 })
                      .alignItems(HorizontalAlign.Start)
                    }
                    .width("100%")
                    .alignItems(VerticalAlign.Top)
                    .margin({ bottom: 10 })
                  }, (it: Issue) => it.code + it.title)
                }
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }

            SectionCard({ title: "功耗与电源" }) {
              Column() {
                this.kv("整机估算功耗", this.totalTdp + " W")
                this.kv("推荐电源", PriceUtil.recommendPsu(this.totalTdp) + " W")
                this.kv("当前电源", this.psuWatt > 0 ? this.psuWatt + " W" : "未选择")
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }

            SectionCard({ title: "花费" }) {
              Column() {
                this.kv("部件合计", PriceUtil.fmtYuan(this.totalPrice))
                this.kv("预算", this.r!.budget > 0 ? PriceUtil.fmtYuan(this.r!.budget) : "未设置")
                this.kv("差额", this.r!.budget > 0 ? PriceUtil.fmtYuan(this.r!.budget - this.totalPrice) : "—")
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }

            Button("+ 添加部件")
              .width("100%")
              .backgroundColor("#0E5C8A")
              .fontColor("#FFFFFF")
              .margin({ top: 4 })
              .onClick(() => {
                router.pushUrl({ url: "pages/PartEdit", params: { rigId: this.r!.id, id: 0 } });
              })

            Button("删除配置单")
              .width("100%")
              .backgroundColor("#FFFFFF")
              .fontColor("#E5484D")
              .margin({ top: 10, bottom: 24 })
              .onClick(() => {
                AlertDialog.show({
                  title: "删除配置单",
                  message: "将同时删除该配置单下的全部部件",
                  primaryButton: {
                    value: "取消",
                    action: () => {
                    }
                  },
                  secondaryButton: {
                    value: "删除",
                    fontColor: "#E5484D",
                    action: () => {
                      this.doRemove();
                    }
                  }
                });
              })
          }
          .width("100%")
          .padding(16)
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .align(Alignment.Top)
        .scrollBar(BarState.Off)
      }
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
