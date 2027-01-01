import router from "@ohos.router";
import { Tank } from '../model/Tank';
import { ParamLog } from '../model/ParamLog';
import { JudgeInput, JudgeResult } from '../model/JudgeResult';
import { ChartPoint } from '../model/ChartPoint';
import { TankDao } from '../db/TankDao';
import { ParamDao } from '../db/ParamDao';
import { AquaService } from '../service/AquaService';
import { ParamSeries } from '../util/ParamSeries';
import { WaterJudge } from '../util/WaterJudge';
import { NumUtil } from '../util/NumUtil';
import { SectionCard } from '../components/SectionCard';
import { Chip } from '../components/Chip';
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

@Entry
@Component
export struct WaterPage {
  @State tankId: number = 0;
  @State tank: Tank | null = null;
  @State logs: ParamLog[] = [];
  @State judge: JudgeResult = new JudgeResult();
  @State scores: number[] = [];
  @State metric: string = "ph";
  @State points: ChartPoint[] = [];
  @State warnLine: number = 0;
  @State dangerLine: number = 0;
  @State chartTick: number = 0;
  @State loaded: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== null && params !== undefined) {
      const raw = params["tankId"];
      if (raw !== undefined && raw !== null) {
        const v = Number(raw);
        if (!isNaN(v) && v > 0) {
          this.tankId = v;
        }
      }
    }
  }

  onPageShow(): void {
    this.load();
  }

  async load(): Promise<void> {
    if (this.tankId <= 0) {
      this.tank = null;
      this.loaded = true;
      return;
    }
    const t = await TankDao.byId(this.tankId);
    this.tank = t;
    if (t === null) {
      this.loaded = true;
      return;
    }
    await this.reload();
    this.loaded = true;
  }

  async reload(): Promise<void> {
    if (this.tank === null) {
      return;
    }
    this.logs = await ParamDao.listByTank(this.tankId);
    this.judge = await AquaService.judgeTank(this.tank);
    const sc: number[] = [];
    for (let i = 0; i < this.logs.length; i++) {
      sc.push(WaterJudge.judge(this.judgeInputOf(this.logs[i])).score);
    }
    this.scores = sc;
    this.buildChart();
  }

  private tankType(): string {
    return this.tank !== null ? this.tank.type : "淡水";
  }

  private tankName(): string {
    return this.tank !== null ? this.tank.name : "";
  }

  private judgeInputOf(p: ParamLog): JudgeInput {
    const input = new JudgeInput();
    input.tankType = this.tankType();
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

  private buildChart(): void {
    const tp = this.tankType();
    this.points = ParamSeries.build(this.logs, this.metric);
    this.warnLine = ParamSeries.warnLine(this.metric, tp);
    this.dangerLine = ParamSeries.dangerLine(this.metric, tp);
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

  private scoreOf(idx: number): number {
    if (idx >= 0 && idx < this.scores.length) {
      return this.scores[idx];
    }
    return 0;
  }

  private dotColor(score: number): string {
    if (score >= 85) {
      return "#2E9E6B";
    }
    if (score >= 60) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private scoreColor(): string {
    if (this.judge.score < 0) {
      return "#A0AEB8";
    }
    return this.dotColor(this.judge.score);
  }

  private headScoreText(): string {
    if (this.judge.score < 0) {
      return "尚未测水";
    }
    return "最新评分 " + this.judge.score + " · " + this.judge.summary;
  }

  private logLine(p: ParamLog): string {
    return "pH " + NumUtil.fmt(p.ph, 2) + " · 氨氮 " + NumUtil.fmt(p.ammonia, 2) +
      " · NO2 " + NumUtil.fmt(p.nitrite, 2) + " · NO3 " + NumUtil.fmt(p.nitrate, 1) +
      " · 温度 " + NumUtil.fmt(p.temperature, 1);
  }

  @Builder
  navBar() {
    Row() {
      Text("← 返回")
        .fontSize(14)
        .fontColor("#0B6E8A")
        .width(64)
        .padding({ top: 6, bottom: 6 })
        .onClick(() => {
          router.back();
        })
      Text("水质档案")
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor("#12222B")
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Text("")
        .width(64)
    }
    .width("100%")
    .alignItems(VerticalAlign.Center)
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .backgroundColor("#FFFFFF")
  }

  build() {
    Column() {
      this.navBar()

      Scroll() {
        Column() {
          if (this.loaded && this.tank === null) {
            EmptyView({ icon: "💧", text: "未找到鱼缸", hint: "返回上一页重新选择" })
          } else if (this.tank !== null) {
            Column() {
              Text(this.tankName())
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor("#12222B")
                .width("100%")
              Text(this.headScoreText())
                .fontSize(12)
                .fontColor(this.scoreColor())
                .width("100%")
                .margin({ top: 4 })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
            .margin({ bottom: 12 })

            Scroll() {
              Row() {
                ForEach(METRICS, (m: MetricOpt) => {
                  Row() {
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
                  }
                  .margin({ right: 8 })
                }, (m: MetricOpt) => m.key + "_" + (this.metric === m.key ? "1" : "0"))
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width("100%")
            .margin({ bottom: 12 })

            SectionCard({ title: "趋势图" }) {
              Column() {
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

            SectionCard({ title: "全部测水记录", subtitle: "共 " + this.logs.length + " 条" }) {
              Column() {
                if (this.logs.length === 0) {
                  Text("还没有测水记录")
                    .fontSize(12)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .padding({ top: 6, bottom: 6 })
                } else {
                  ForEach(this.logs, (p: ParamLog, idx: number) => {
                    Row() {
                      Text(p.logDate)
                        .fontSize(12)
                        .fontColor("#12222B")
                        .width(82)
                      Text(this.logLine(p))
                        .fontSize(11)
                        .fontColor("#7A8A99")
                        .layoutWeight(1)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Column()
                        .width(8)
                        .height(8)
                        .borderRadius(4)
                        .backgroundColor(this.dotColor(this.scoreOf(idx)))
                        .margin({ left: 6 })
                    }
                    .width("100%")
                    .alignItems(VerticalAlign.Center)
                    .padding({ top: 8, bottom: 8 })
                    .onClick(() => {
                      router.pushUrl({ url: "pages/ParamEdit", params: { id: p.id, tankId: p.tankId } });
                    })
                  }, (p: ParamLog, idx: number) => p.id + "_" + p.logDate + "_" + p.ph + "_" + p.ammonia +
                    "_" + p.nitrite + "_" + p.nitrate + "_" + p.temperature + "_" + this.scoreOf(idx))
                }
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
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
                router.pushUrl({ url: "pages/ParamEdit", params: { tankId: this.tankId } });
              })
          }
        }
        .width("100%")
        .padding({ left: 14, right: 14, top: 14, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .width("100%")
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F2F7F9")
  }
}
