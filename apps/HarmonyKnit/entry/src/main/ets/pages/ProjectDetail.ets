import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Project } from "../model/Project";
import { CounterLog } from "../model/CounterLog";
import { Yarn } from "../model/Yarn";
import { ProjectDao } from "../db/ProjectDao";
import { YarnDao } from "../db/YarnDao";
import { CounterDao } from "../db/CounterDao";
import { GaugeService } from "../service/GaugeService";
import { nowTs } from "../util/DateUtil";
import { ProgressRing } from "../components/ProgressRing";
import { SectionCard } from "../components/SectionCard";
import { EmptyView } from "../components/EmptyView";

@Entry
@Component
struct ProjectDetail {
  @State p: Project | null = null;
  @State logs: CounterLog[] = [];
  @State yarnName: string = "";
  @State percent: number = 0;
  private projectId: number = 0;

  async aboutToAppear(): Promise<void> {
    const params: Record<string, Object> | undefined = router.getParams() as Record<string, Object>;
    if (params) {
      const raw: Object | undefined = params["id"];
      if (raw) {
        this.projectId = raw as number;
      }
    }
    await this.load();
  }

  onPageShow(): void {
    if (this.p !== null) {
      this.load();
    }
  }

  async load(): Promise<void> {
    if (this.projectId <= 0) {
      this.p = null;
      return;
    }
    const found: Project | null = await ProjectDao.queryById(this.projectId);
    if (found === null) {
      this.p = null;
      return;
    }
    this.p = found;
    this.percent = GaugeService.progressPercent(found.currentRows, found.targetRows);
    this.yarnName = "";
    if (found.yarnId > 0) {
      const y: Yarn | null = await YarnDao.queryById(found.yarnId);
      if (y !== null) {
        this.yarnName = y.brand + " " + y.colorName;
      }
    }
    this.logs = await CounterDao.lastLogs(found.id, 20);
  }

  statusColor(status: string): string {
    if (status === "进行中") {
      return "#2E9E6B";
    }
    if (status === "已完成") {
      return "#7A4E2D";
    }
    if (status === "计划") {
      return "#7A828C";
    }
    if (status === "搁置") {
      return "#D98C1F";
    }
    return "#7A828C";
  }

  gaugeText(p: Project): string {
    if (p.gaugeStitches <= 0 && p.gaugeRows <= 0) {
      return "—";
    }
    return p.gaugeStitches + " 针 / " + p.gaugeRows + " 行 · 10cm";
  }

  gaugeSummaryText(p: Project): string {
    const w: number = GaugeService.widthCm(p.castOn, p.gaugeStitches);
    const remainRows: number = p.targetRows > 0 ? Math.max(0, p.targetRows - p.currentRows) : 0;
    const len: number = GaugeService.remainingLengthCm(remainRows, p.gaugeRows);
    const widthText: string = w > 0 ? "宽约 " + w + " cm" : "宽 —";
    const lenText: string = p.targetRows > 0 ? "剩余约 " + len + " cm" : "剩余行未设";
    return widthText + " · " + lenText;
  }

  confirmDelete(p: Project): void {
    AlertDialog.show({
      title: "删除项目",
      message: "确定删除「" + p.name + "」及其计数历史？",
      primaryButton: {
        value: "取消",
        action: () => {
        }
      },
      secondaryButton: {
        value: "删除",
        fontColor: "#C0392B",
        action: () => {
          this.doDelete(p);
        }
      }
    });
  }

  async doDelete(p: Project): Promise<void> {
    await ProjectDao.remove(p.id);
    AppStorage.setOrCreate("knit_refresh", nowTs());
    promptAction.showToast({ message: "已删除" });
    router.back();
  }

  @Builder
  paramRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor('#7A828C')
        .width(90)
      Text(value)
        .fontSize(13)
        .fontColor('#1B1F24')
        .layoutWeight(1)
    }
    .width('100%')
    .margin({ top: 8 })
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  detailBody(p: Project) {
    Scroll() {
      Column() {
        Column() {
          Text(p.name)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
          Row() {
            Text(p.craftType)
              .fontSize(11)
              .fontColor('#FFFFFF')
              .backgroundColor('#7A4E2D')
              .borderRadius(8)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .margin({ right: 8 })
            Text(p.status)
              .fontSize(11)
              .fontColor('#FFFFFF')
              .backgroundColor(this.statusColor(p.status))
              .borderRadius(8)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          }
          .width('100%')
          .margin({ top: 8 })

          ProgressRing({
            percent: this.percent,
            valueText: p.currentRows.toString(),
            label: "第 " + p.currentRows + " 行"
          })
            .margin({ top: 8 })
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .padding(14)
        .margin({ bottom: 12 })
        .alignItems(HorizontalAlign.Center)

        SectionCard({ title: "参数" }) {
          Column() {
            this.paramRow("针号", p.needleSize !== "" ? p.needleSize : "—")
            this.paramRow("密度 gauge", this.gaugeText(p))
            this.paramRow("起针数", p.castOn > 0 ? p.castOn.toString() : "—")
            this.paramRow("目标行数", p.targetRows > 0 ? p.targetRows.toString() : "未设")
            this.paramRow("花样段长", p.sectionGoal > 0 ? p.sectionGoal + " 行/段" : "不分段")
            this.paramRow("线材", this.yarnName !== "" ? this.yarnName : "未关联")
            this.paramRow("密度估算", this.gaugeSummaryText(p))
          }
          .width('100%')
        }

        SectionCard({ title: "计数历史" }) {
          Column() {
            if (this.logs.length === 0) {
              Text("暂无记录")
                .fontSize(13)
                .fontColor('#7A828C')
                .width('100%')
                .margin({ top: 8 })
            } else {
              ForEach(this.logs, (item: CounterLog) => {
                Row() {
                  Text(item.day + " " + item.delta)
                    .fontSize(13)
                    .fontColor('#1B1F24')
                    .layoutWeight(1)
                  Text("→ " + item.rowsAfter)
                    .fontSize(13)
                    .fontColor('#7A828C')
                }
                .width('100%')
                .padding({ top: 8, bottom: 8 })
                .border({ width: { bottom: 1 }, color: '#ECEFF3' })
              }, (item: CounterLog) => item.id.toString())
            }
          }
          .width('100%')
        }

        Row() {
          Button("编辑")
            .fontSize(14)
            .fontColor('#7A4E2D')
            .backgroundColor('#FFFFFF')
            .height(42)
            .layoutWeight(1)
            .margin({ right: 10 })
            .onClick(() => {
              router.pushUrl({ url: "pages/ProjectEdit", params: { id: p.id } });
            })
          Button("编辑图解")
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#7A4E2D')
            .height(42)
            .layoutWeight(1)
            .onClick(() => {
              router.pushUrl({ url: "pages/ChartEdit", params: { id: p.id } });
            })
        }
        .width('100%')
        .margin({ top: 2 })

        Button("删除项目")
          .fontSize(14)
          .fontColor('#C0392B')
          .backgroundColor('#FFFFFF')
          .height(42)
          .width('100%')
          .margin({ top: 10, bottom: 16 })
          .onClick(() => {
            this.confirmDelete(p);
          })
      }
      .width('100%')
    }
    .layoutWeight(1)
    .width('100%')
    .scrollBar(BarState.Off)
  }

  build() {
    Column() {
      Row() {
        Text("←")
          .fontSize(22)
          .fontColor('#1B1F24')
          .padding({ right: 12, top: 4, bottom: 4 })
          .onClick(() => {
            router.back();
          })
        Text(this.p === null ? "项目详情" : this.p.name)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .height(48)

      if (this.p === null) {
        EmptyView({ icon: "🧵", text: "项目不存在", hint: "可能已被删除" })
      } else {
        this.detailBody(this.p as Project)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
    .padding({ left: 16, right: 16, top: 8 })
  }
}
