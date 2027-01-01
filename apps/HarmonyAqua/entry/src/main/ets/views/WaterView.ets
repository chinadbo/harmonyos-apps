import router from "@ohos.router";
import { Tank } from '../model/Tank';
import { ParamLog } from '../model/ParamLog';
import { JudgeInput, JudgeResult, ParamJudge } from '../model/JudgeResult';
import { ChartPoint } from '../model/ChartPoint';
import { TankDao } from '../db/TankDao';
import { ParamDao } from '../db/ParamDao';
import { AquaService } from '../service/AquaService';
import { ParamSeries } from '../util/ParamSeries';
import { WaterJudge } from '../util/WaterJudge';
import { DateUtil } from '../util/DateUtil';
import { NumUtil } from '../util/NumUtil';
import { SectionCard } from '../components/SectionCard';
import { Chip } from '../components/Chip';
import { ParamRow } from '../components/ParamRow';
import { TrendChart } from '../components/TrendChart';
import { EmptyView } from '../components/EmptyView';

interface MetricOpt {
  key: string;
  label: string;
}

const METRICS: MetricOpt[] = [
  { key: "ph", label: "pH" },
  { key: "ammonia", label: "氨氮" },
  { key: "nitrite", label: "亚硝酸盐" },
  { key: "nitrate", label: "硝酸盐" },
  { key: "temperature", label: "温度" },
  { key: "salinity", label: "盐度" }
];

@Component
export struct WaterView {
  @Prop active: number = 0;
  @Prop @Watch("onRefresh") refreshTick: number = 0;
  @State tanks: Tank[] = [];
  @State curTankId: number = 0;
  @State logs: ParamLog[] = [];
  @State result: JudgeResult = new JudgeResult();
  @State metric: string = "ph";
  @State points: ChartPoint[] = [];
  @State warnLine: number = 0;
  @State dangerLine: number = 0;
  @State chartTick: number = 0;
  @State loaded: boolean = false;

  aboutToAppear(): void {
    if (this.active === 1) {
      this.load();
    }
  }

  onRefresh(propName: string): void {
    if (this.active === 1) {
      this.load();
    }
  }

  async load(): Promise<void> {
    this.tanks = await TankDao.list();
    let found = false;
    for (let i = 0; i < this.tanks.length; i++) {
      if (this.tanks[i].id === this.curTankId) {
        found = true;
        break;
      }
    }
    if (!found) {
      this.curTankId = this.tanks.length > 0 ? this.tanks[0].id : 0;
    }
    if (this.tanks.length === 0) {
      this.logs = [];
      this.result = new JudgeResult();
      this.points = [];
      this.warnLine = 0;
      this.dangerLine = 0;
      this.chartTick = Date.now();
      this.loaded = true;
      return;
    }
    await this.reload();
    this.loaded = true;
  }

  private curTank(): Tank | null {
    for (let i = 0; i < this.tanks.length; i++) {
      if (this.tanks[i].id === this.curTankId) {
        return this.tanks[i];
      }
    }
    return null;
  }

  async reload(): Promise<void> {
    const cur = this.curTank();
    if (cur === null) {
      return;
    }
    this.logs = await ParamDao.listByTank(cur.id);
    this.result = await AquaService.judgeTank(cur);
    this.buildChart();
  }

  buildChart(): void {
    const cur = this.curTank();
    if (cur === null) {
      this.points = [];
      this.warnLine = 0;
      this.dangerLine = 0;
      this.chartTick = Date.now();
      return;
    }
    this.points = ParamSeries.build(this.logs, this.metric);
    this.warnLine = ParamSeries.warnLine(this.metric, cur.type);
    this.dangerLine = ParamSeries.dangerLine(this.metric, cur.type);
    this.chartTick = Date.now();
  }

  private curMetricLabel(): string {
    for (let i = 0; i < METRICS.length; i++) {
      if (METRICS[i].key === this.metric) {
        return METRICS[i].label;
      }
    }
    return "";
  }

  private scoreColor(): string {
    if (this.result.score < 0) {
      return "#A0AEB8";
    }
    if (this.result.score >= 85) {
      return "#2E9E6B";
    }
    if (this.result.score >= 60) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private scoreText(): string {
    if (this.result.score < 0) {
      return "未测";
    }
    return "" + this.result.score;
  }

  private latestSubtitle(): string {
    if (this.logs.length === 0) {
      return "尚未记录测水";
    }
    const d = DateUtil.daysSince(this.logs[0].logDate);
    if (d < 0) {
      return "最近测水：" + this.logs[0].logDate;
    }
    return "最近测水：" + d + " 天前";
  }

  private recentLogs(): ParamLog[] {
    if (this.logs.length <= 20) {
      return this.logs;
    }
    const list: ParamLog[] = [];
    for (let i = 0; i < 20; i++) {
      list.push(this.logs[i]);
    }
    return list;
  }

  private logJudgeInput(p: ParamLog): JudgeInput {
    const cur = this.curTank();
    const input = new JudgeInput();
    input.tankType = cur !== null ? cur.type : "淡水";
    input.temperature = p.temperature;
    input.ph = p.ph;
    input.ammonia = p.ammonia;
    input.nitrite = p.nitrite;
    input.nitrate = p.nitrate;
    input.gh = p.gh;
    input.kh = p.kh;
    input.salinity = p.salinity;
    return input;
  }

  private logDotColor(p: ParamLog): string {
    const judge = WaterJudge.judge(this.logJudgeInput(p));
    if (judge.score >= 85) {
      return "#2E9E6B";
    }
    if (judge.score >= 60) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private logLine(p: ParamLog): string {
    return "pH " + NumUtil.fmt(p.ph, 2) + " · 氨氮 " + NumUtil.fmt(p.ammonia, 2) +
      " · NO3 " + NumUtil.fmt(p.nitrate, 1);
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Text("水质档案")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor("#12222B")
            .width("100%")
            .margin({ bottom: 12 })

          if (this.loaded && this.tanks.length === 0) {
            EmptyView({
              icon: "💧",
              text: "还没有鱼缸",
              hint: "先去鱼缸页新建一个鱼缸，再记录测水"
            })
          } else {
            Scroll() {
              Row() {
                ForEach(this.tanks, (t: Tank) => {
                  Chip({
                    label: t.name,
                    selected: t.id === this.curTankId,
                    onTap: () => {
                      if (this.curTankId !== t.id) {
                        this.curTankId = t.id;
                        this.reload();
                      }
                    }
                  })
                }, (t: Tank) => t.id + "_" + t.name + "_" + t.type)
              }
              .padding({ right: 4 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width("100%")
            .margin({ bottom: 12 })

            SectionCard({ title: "最近一次判定", subtitle: this.latestSubtitle() }) {
              Column() {
                Text(this.scoreText())
                  .fontSize(40)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.scoreColor())
                if (this.result.summary !== "") {
                  Text(this.result.summary)
                    .fontSize(14)
                    .fontColor("#12222B")
                    .margin({ top: 4 })
                }
                ForEach(this.result.risks, (r: string, idx: number) => {
                  Text("· " + r)
                    .fontSize(12)
                    .fontColor("#E5484D")
                    .width("100%")
                    .margin({ top: idx === 0 ? 8 : 4 })
                }, (r: string, idx: number) => idx + "_" + r)
                ForEach(this.result.items, (j: ParamJudge) => {
                  ParamRow({ judge: j })
                }, (j: ParamJudge) => j.key + j.level + j.value)
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "参数趋势", subtitle: "近 30 天" }) {
              Column() {
                Scroll() {
                  Row() {
                    ForEach(METRICS, (m: MetricOpt) => {
                      Chip({
                        label: m.label,
                        selected: this.metric === m.key,
                        accent: "#17A2B8",
                        onTap: () => {
                          if (this.metric !== m.key) {
                            this.metric = m.key;
                            this.buildChart();
                          }
                        }
                      })
                    }, (m: MetricOpt) => m.key + "_" + m.label)
                  }
                }
                .scrollable(ScrollDirection.Horizontal)
                .scrollBar(BarState.Off)
                .width("100%")
                .margin({ bottom: 8 })

                TrendChart({
                  points: this.points,
                  title: this.curMetricLabel(),
                  unit: ParamSeries.unit(this.metric),
                  warnLine: this.warnLine,
                  dangerLine: this.dangerLine,
                  accent: "#17A2B8",
                  dataTick: this.chartTick
                })
              }
              .width("100%")
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "测水记录", subtitle: "最近 " + this.recentLogs().length + " 条" }) {
              Column() {
                if (this.recentLogs().length === 0) {
                  Text("还没有测水记录")
                    .fontSize(12)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .padding({ top: 8, bottom: 8 })
                } else {
                  ForEach(this.recentLogs(), (p: ParamLog) => {
                    Row() {
                      Text(p.logDate)
                        .fontSize(13)
                        .fontColor("#12222B")
                        .width(88)
                      Text(this.logLine(p))
                        .fontSize(12)
                        .fontColor("#7A8A99")
                        .layoutWeight(1)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Column()
                        .width(8)
                        .height(8)
                        .borderRadius(4)
                        .backgroundColor(this.logDotColor(p))
                        .margin({ left: 6 })
                    }
                    .width("100%")
                    .alignItems(VerticalAlign.Center)
                    .padding({ top: 8, bottom: 8 })
                    .onClick(() => {
                      router.pushUrl({ url: "pages/ParamEdit", params: { id: p.id } });
                    })
                  }, (p: ParamLog) => p.id + "_" + p.logDate + "_" + p.ph + "_" + p.ammonia + "_" + p.nitrate)
                }
              }
              .width("100%")
            }
            .margin({ bottom: 12 })

            Button("+ 记一次测水")
              .width("100%")
              .height(44)
              .fontSize(15)
              .fontColor("#FFFFFF")
              .backgroundColor("#0B6E8A")
              .borderRadius(12)
              .onClick(() => {
                router.pushUrl({ url: "pages/ParamEdit", params: { tankId: this.curTankId } });
              })
          }
        }
        .width("100%")
        .padding(14)
        .alignItems(HorizontalAlign.Start)
      }
      .width("100%")
      .height("100%")
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
  }
}
