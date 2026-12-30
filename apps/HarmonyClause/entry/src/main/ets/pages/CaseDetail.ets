import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { BusinessError } from "@ohos.base";
import { CaseItem } from "../model/Case";
import { Claim } from "../model/Claim";
import { TimelineEvent } from "../model/TimelineEvent";
import { SeveranceReq, SeveranceResult } from "../model/CalcResult";
import { CaseDao } from "../db/CaseDao";
import { ClaimDao } from "../db/ClaimDao";
import { EvidenceDao } from "../db/EvidenceDao";
import { TimelineDao } from "../db/TimelineDao";
import { CaseService } from "../service/CaseService";
import { LaborCalc } from "../util/LaborCalc";
import { DateUtil } from "../util/DateUtil";
import { NumUtil } from "../util/NumUtil";
import { caseTypeIcon, statusColor } from "../data/Options";
import { SectionCard } from "../components/SectionCard";
import { EmptyView } from "../components/EmptyView";
import { ResultCard } from "../components/ResultCard";

@Entry
@Component
struct CaseDetail {
  @State item: CaseItem | null = null;
  @State claims: Claim[] = [];
  @State evidenceTotal: number = 0;
  @State evidenceGot: number = 0;
  @State timeline: TimelineEvent[] = [];
  @State severance: SeveranceResult | null = null;
  @State id: number = 0;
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
    this.id = this.paramNumber("id");
  }

  onPageShow(): void {
    this.load();
  }

  private async load(): Promise<void> {
    if (this.id <= 0) {
      this.id = this.paramNumber("id");
    }
    if (this.id <= 0) {
      this.loaded = true;
      return;
    }
    try {
      const item = await CaseDao.queryById(this.id);
      this.item = item;
      this.claims = await ClaimDao.byCase(this.id);
      this.evidenceTotal = await EvidenceDao.countByCase(this.id);
      this.evidenceGot = await EvidenceDao.countObtained(this.id);
      this.timeline = await TimelineDao.byCase(this.id);
      if (item !== null && item.startDate.length > 0 && item.endDate.length > 0 &&
        DateUtil.isValidDate(item.startDate) && DateUtil.isValidDate(item.endDate)) {
        const req: SeveranceReq = {
          start: item.startDate,
          end: item.endDate,
          monthlySalary: item.monthlySalary,
          avgCityWage: item.avgCityWage,
          leaveType: item.leaveType
        };
        this.severance = LaborCalc.calcSeverance(req);
      } else {
        this.severance = null;
      }
    } catch (err) {
      const e = err as BusinessError;
      console.error(`CaseDetail.load failed: code=${e.code}, message=${e.message}`);
    }
    this.loaded = true;
  }

  private cur(): CaseItem {
    if (this.item !== null) {
      return this.item;
    }
    return new CaseItem();
  }

  private titleText(): string {
    if (this.item !== null && this.item.title.length > 0) {
      return this.item.title;
    }
    return "案件详情";
  }

  private metaText(): string {
    const c = this.cur();
    const company = c.company.length > 0 ? c.company : "—";
    const city = c.city.length > 0 ? c.city : "—";
    return company + " · " + city;
  }

  private dateText(): string {
    const c = this.cur();
    if (c.startDate.length === 0 && c.endDate.length === 0) {
      return "未填写入离职日期";
    }
    const start = c.startDate.length > 0 ? c.startDate : "未填";
    const end = c.endDate.length > 0 ? c.endDate : "至今";
    return start + " → " + end;
  }

  private sevTotal(): number {
    return this.severance !== null ? this.severance.total : 0;
  }

  private sevLines(): string[] {
    return this.severance !== null ? this.severance.lines : [];
  }

  private sevWarnings(): string[] {
    return this.severance !== null ? this.severance.warnings : [];
  }

  private claimsTotal(): number {
    let sum = 0;
    for (let i = 0; i < this.claims.length; i++) {
      sum += this.claims[i].amount;
    }
    return sum;
  }

  private openEdit(): void {
    const params: Record<string, Object> = { "id": this.id };
    router.pushUrl({ url: "pages/CaseEdit", params: params }).catch(() => {
    });
  }

  private openClaim(id: number, caseId: number): void {
    const params: Record<string, Object> = { "id": id, "caseId": caseId };
    router.pushUrl({ url: "pages/ClaimEdit", params: params }).catch(() => {
    });
  }

  private openAddClaim(): void {
    const params: Record<string, Object> = { "id": 0, "caseId": this.id };
    router.pushUrl({ url: "pages/ClaimEdit", params: params }).catch(() => {
    });
  }

  private openEvidence(): void {
    const params: Record<string, Object> = { "caseId": this.id };
    router.pushUrl({ url: "pages/EvidencePage", params: params }).catch(() => {
    });
  }

  private openTimeline(): void {
    const params: Record<string, Object> = { "caseId": this.id };
    router.pushUrl({ url: "pages/TimelinePage", params: params }).catch(() => {
    });
  }

  private confirmRemove(): void {
    AlertDialog.show({
      title: "删除案件",
      message: "会同时删除该案件的诉求、举证与时间线记录，且不可恢复。",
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
  }

  private doRemove(): void {
    CaseService.removeCase(this.id).then(() => {
      promptAction.showToast({ message: "已删除" });
      router.back();
    });
  }

  private claimKey(c: Claim): string {
    return c.id.toString() + "_" + c.name + "_" + c.category + "_" + c.amount.toString() + "_" + c.note;
  }

  private timelineKey(t: TimelineEvent): string {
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
        Text(this.titleText())
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text("编辑")
          .fontSize(14)
          .fontColor("#0E5C8A")
          .width(40)
          .textAlign(TextAlign.End)
          .onClick(() => {
            this.openEdit();
          })
      }
      .width("100%")
      .height(52)
      .padding({ left: 8, right: 8 })

      Scroll() {
        Column() {
          if (this.loaded && this.item === null) {
            EmptyView({ icon: "📁", text: "案件不存在", hint: "该案件可能已被删除" })
          } else {
            Column() {
              Row() {
                Text(caseTypeIcon(this.cur().type))
                  .fontSize(24)
                Text(this.cur().title)
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor("#16232E")
                  .layoutWeight(1)
                  .margin({ left: 8 })
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(this.cur().status)
                  .fontSize(12)
                  .fontColor(statusColor(this.cur().status))
              }
              .width("100%")

              Text(this.metaText())
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ top: 8 })
              Text(this.dateText())
                .fontSize(12)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ top: 4 })
            }
            .width("100%")
            .padding(14)
            .backgroundColor("#FFFFFF")
            .borderRadius(12)
            .margin({ bottom: 12 })

            SectionCard({ title: "补偿测算（按当前案件数据）" }) {
              if (this.severance !== null) {
                ResultCard({
                  title: "经济补偿/赔偿估算",
                  amount: this.sevTotal(),
                  lines: this.sevLines(),
                  warnings: this.sevWarnings()
                })
              } else {
                EmptyView({
                  icon: "🧮",
                  text: "填好入离职日期与月均工资后可测算",
                  hint: "点右上角「编辑」补充"
                })
              }
            }

            SectionCard({ title: "诉求清单（" + NumUtil.yuan(this.claimsTotal()) + " 元）" }) {
              if (this.claims.length === 0) {
                EmptyView({ icon: "📝", text: "暂无诉求", hint: "记录你准备主张的每一项金额" })
              } else {
                ForEach(this.claims, (c: Claim) => {
                  Row() {
                    Column() {
                      Text(c.name)
                        .fontSize(14)
                        .fontColor("#16232E")
                        .width("100%")
                      Text(c.category)
                        .fontSize(12)
                        .fontColor("#7A8A99")
                        .width("100%")
                        .margin({ top: 2 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)
                    Text(NumUtil.yuan(c.amount) + " 元")
                      .fontSize(13)
                      .fontColor("#0E5C8A")
                  }
                  .width("100%")
                  .padding({ top: 10, bottom: 10 })
                  .onClick(() => {
                    this.openClaim(c.id, c.caseId);
                  })
                }, (c: Claim) => this.claimKey(c))
              }
              Text("+ 添加诉求")
                .fontSize(13)
                .fontColor("#0E5C8A")
                .width("100%")
                .textAlign(TextAlign.Center)
                .padding({ top: 10, bottom: 4 })
                .onClick(() => {
                  this.openAddClaim();
                })
            }

            SectionCard({ title: "举证清单（完成 " + this.evidenceGot + "/" + this.evidenceTotal + "）" }) {
              Progress({
                value: this.evidenceGot,
                total: Math.max(this.evidenceTotal, 1)
              })
                .color("#2E9E6B")
                .width("100%")
              Row() {
                Text("已取得 " + this.evidenceGot + " 项，共 " + this.evidenceTotal + " 项")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                  .layoutWeight(1)
                Text("查看举证清单 ›")
                  .fontSize(13)
                  .fontColor("#0E5C8A")
                  .onClick(() => {
                    this.openEvidence();
                  })
              }
              .width("100%")
              .margin({ top: 10 })
            }

            SectionCard({ title: "时间线（" + this.timeline.length + " 条）" }) {
              if (this.timeline.length === 0) {
                EmptyView({ icon: "🕒", text: "暂无时间线记录", hint: "把关键日期与沟通节点记下来" })
              } else {
                ForEach(this.timeline.slice(0, 3), (t: TimelineEvent) => {
                  Row() {
                    Text("●")
                      .fontSize(10)
                      .fontColor("#0E5C8A")
                      .margin({ top: 4 })
                    Column() {
                      Text(t.eventDate)
                        .fontSize(12)
                        .fontColor("#17A2B8")
                        .width("100%")
                      Text(t.title)
                        .fontSize(14)
                        .fontColor("#16232E")
                        .width("100%")
                        .margin({ top: 2 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)
                    .margin({ left: 10 })
                  }
                  .width("100%")
                  .padding({ top: 8, bottom: 8 })
                }, (t: TimelineEvent) => this.timelineKey(t))
              }
              Text("查看全部 ›")
                .fontSize(13)
                .fontColor("#0E5C8A")
                .width("100%")
                .textAlign(TextAlign.Center)
                .padding({ top: 10, bottom: 4 })
                .onClick(() => {
                  this.openTimeline();
                })
            }

            Button("删除本案")
              .width("100%")
              .height(46)
              .backgroundColor("#FDEBEC")
              .fontColor("#E5484D")
              .borderRadius(10)
              .margin({ top: 2, bottom: 24 })
              .onClick(() => {
                this.confirmRemove();
              })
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
