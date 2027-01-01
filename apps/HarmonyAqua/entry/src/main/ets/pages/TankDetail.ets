import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Tank } from '../model/Tank';
import { Fish } from '../model/Fish';
import { MaintLog } from '../model/MaintLog';
import { JudgeResult } from '../model/JudgeResult';
import { TankBrief, AquaService } from '../service/AquaService';
import { TankDao } from '../db/TankDao';
import { FishDao } from '../db/FishDao';
import { MaintDao } from '../db/MaintDao';
import { Options } from '../data/Options';
import { DateUtil } from '../util/DateUtil';
import { NumUtil } from '../util/NumUtil';
import { SectionCard } from '../components/SectionCard';
import { Chip } from '../components/Chip';
import { EmptyView } from '../components/EmptyView';

interface KeyValue {
  label: string;
  value: string;
}

@Entry
@Component
export struct TankDetail {
  @State tankId: number = 0;
  @State tank: Tank | null = null;
  @State fish: Fish[] = [];
  @State maint: MaintLog[] = [];
  @State brief: TankBrief = new TankBrief();
  @State judge: JudgeResult = new JudgeResult();
  @State loaded: boolean = false;
  @State fishName: string = "";
  @State fishCountText: string = "1";
  @State fishStatus: string = "在缸";

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== null && params !== undefined) {
      const raw = params["id"];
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
    await this.reloadFish();
    const allMaint = await MaintDao.listByTank(this.tankId);
    const top: MaintLog[] = [];
    for (let i = 0; i < allMaint.length && i < 5; i++) {
      top.push(allMaint[i]);
    }
    this.maint = top;
    const tanks: Tank[] = [t];
    const briefs = await AquaService.buildBriefs(tanks);
    if (briefs.length > 0) {
      this.brief = briefs[0];
    }
    this.judge = await AquaService.judgeTank(t);
    this.loaded = true;
  }

  async reloadFish(): Promise<void> {
    if (this.tankId <= 0) {
      this.fish = [];
      return;
    }
    this.fish = await FishDao.listByTank(this.tankId);
  }

  private tankName(): string {
    return this.tank !== null ? this.tank.name : "";
  }

  private overviewItems(): KeyValue[] {
    const items: KeyValue[] = [];
    const t = this.tank;
    if (t === null) {
      return items;
    }
    const days = DateUtil.daysSince(t.setupDate);
    items.push({ label: "类型", value: t.type });
    items.push({ label: "容量", value: NumUtil.fmt(t.capacityL, 1) + " L" });
    items.push({ label: "开缸天数", value: days < 0 ? "未知" : days + " 天" });
    items.push({ label: "过滤", value: t.filterType !== "" ? t.filterType : "未设置" });
    items.push({ label: "底砂", value: t.substrate !== "" ? t.substrate : "未设置" });
    items.push({ label: "CO2", value: t.co2 === 1 ? "开启" : "关闭" });
    items.push({ label: "照明", value: NumUtil.fmt(t.lightHours, 1) + " 小时/天" });
    items.push({ label: "目标温度", value: NumUtil.fmt(t.targetTemp, 1) + " ℃" });
    items.push({ label: "换水周期", value: t.changeCycle + " 天" });
    return items;
  }

  private scoreColor(): string {
    if (this.judge.score < 0) {
      return "#A0AEB8";
    }
    if (this.judge.score >= 85) {
      return "#2E9E6B";
    }
    if (this.judge.score >= 60) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private scoreText(): string {
    if (this.judge.score < 0) {
      return "未测";
    }
    return "" + this.judge.score;
  }

  private paramDaysText(): string {
    if (this.brief.paramDays < 0) {
      return "最近测水：尚未记录";
    }
    return "最近测水 " + this.brief.paramDays + " 天前";
  }

  private topRisks(): string[] {
    const list: string[] = [];
    for (let i = 0; i < this.judge.risks.length && i < 3; i++) {
      list.push(this.judge.risks[i]);
    }
    return list;
  }

  private toNum(s: string): number {
    const t = s.trim();
    if (t === "") {
      return 0;
    }
    const v = Number(t);
    if (isNaN(v)) {
      return 0;
    }
    return v;
  }

  async addFish(): Promise<void> {
    const name = this.fishName.trim();
    if (name === "") {
      promptAction.showToast({ message: "请填写品种名" });
      return;
    }
    let cnt = this.toNum(this.fishCountText);
    if (cnt < 1) {
      cnt = 1;
    }
    const f = new Fish();
    f.tankId = this.tankId;
    f.speciesId = "";
    f.speciesName = name;
    f.nickname = "";
    f.count = Math.round(cnt);
    f.addDate = DateUtil.today();
    f.status = this.fishStatus;
    f.note = "";
    await FishDao.insert(f);
    this.fishName = "";
    this.fishCountText = "1";
    AppStorage.setOrCreate("aqua_refresh", DateUtil.nowTs());
    await this.reloadFish();
  }

  async removeFish(id: number): Promise<void> {
    await FishDao.remove(id);
    AppStorage.setOrCreate("aqua_refresh", DateUtil.nowTs());
    await this.reloadFish();
  }

  confirmRemoveFish(f: Fish): void {
    AlertDialog.show({
      title: "删除鱼只",
      message: "确定删除「" + f.speciesName + "」吗？",
      primaryButton: { value: "取消", action: () => {} },
      secondaryButton: {
        value: "删除",
        fontColor: "#E5484D",
        action: () => {
          this.removeFish(f.id);
        }
      }
    });
  }

  confirmDeleteTank(): void {
    AlertDialog.show({
      title: "删除鱼缸",
      message: "会同时删除该缸的测水记录、鱼只与维护记录，无法恢复",
      primaryButton: { value: "取消", action: () => {} },
      secondaryButton: {
        value: "删除",
        fontColor: "#E5484D",
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  async doDelete(): Promise<void> {
    await AquaService.deleteTank(this.tankId);
    promptAction.showToast({ message: "已删除" });
    AppStorage.setOrCreate("aqua_refresh", DateUtil.nowTs());
    router.back();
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
      Text("鱼缸详情")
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
            EmptyView({ icon: "🐠", text: "鱼缸不存在", hint: "可能已被删除，返回首页刷新" })
          } else if (this.tank !== null) {
            SectionCard({ title: this.tankName() }) {
              Column() {
                ForEach(this.overviewItems(), (kv: KeyValue, idx: number) => {
                  Row() {
                    Text(kv.label)
                      .fontSize(13)
                      .fontColor("#7A8A99")
                      .width(76)
                    Text(kv.value)
                      .fontSize(13)
                      .fontColor("#12222B")
                      .layoutWeight(1)
                  }
                  .width("100%")
                  .alignItems(VerticalAlign.Center)
                  .padding({ top: 5, bottom: 5 })
                }, (kv: KeyValue, idx: number) => idx + "_" + kv.label + "_" + kv.value)
              }
              .width("100%")
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "水质" }) {
              Column() {
                Row() {
                  Text(this.scoreText())
                    .fontSize(36)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.scoreColor())
                  Column() {
                    Text(this.judge.summary !== "" ? this.judge.summary : "尚无测水记录")
                      .fontSize(13)
                      .fontColor("#12222B")
                      .width("100%")
                    Text(this.paramDaysText())
                      .fontSize(12)
                      .fontColor("#7A8A99")
                      .width("100%")
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 12 })
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)

                ForEach(this.topRisks(), (r: string, idx: number) => {
                  Text("· " + r)
                    .fontSize(12)
                    .fontColor("#E5484D")
                    .width("100%")
                    .margin({ top: idx === 0 ? 8 : 4 })
                }, (r: string, idx: number) => idx + "_" + r)
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }
            .margin({ bottom: 12 })

            Row() {
              Button("测水")
                .layoutWeight(1)
                .height(40)
                .fontSize(13)
                .fontColor("#FFFFFF")
                .backgroundColor("#0B6E8A")
                .borderRadius(10)
                .onClick(() => {
                  router.pushUrl({ url: "pages/ParamEdit", params: { tankId: this.tankId } });
                })
              Button("换水计算")
                .layoutWeight(1)
                .height(40)
                .fontSize(13)
                .fontColor("#FFFFFF")
                .backgroundColor("#17A2B8")
                .borderRadius(10)
                .margin({ left: 8 })
                .onClick(() => {
                  router.pushUrl({ url: "pages/CalcPage", params: { tankId: this.tankId } });
                })
              Button("维护日志")
                .layoutWeight(1)
                .height(40)
                .fontSize(13)
                .fontColor("#0B6E8A")
                .backgroundColor("#FFFFFF")
                .borderRadius(10)
                .margin({ left: 8 })
                .onClick(() => {
                  router.pushUrl({ url: "pages/MaintPage", params: { tankId: this.tankId } });
                })
              Button("编辑")
                .layoutWeight(1)
                .height(40)
                .fontSize(13)
                .fontColor("#0B6E8A")
                .backgroundColor("#FFFFFF")
                .borderRadius(10)
                .margin({ left: 8 })
                .onClick(() => {
                  router.pushUrl({ url: "pages/TankEdit", params: { id: this.tankId } });
                })
            }
            .width("100%")
            .margin({ bottom: 12 })

            SectionCard({ title: "鱼只（" + this.fish.length + " 条）" }) {
              Column() {
                if (this.fish.length === 0) {
                  Text("还没有鱼只档案，在下方添加")
                    .fontSize(12)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .padding({ top: 4, bottom: 4 })
                } else {
                  ForEach(this.fish, (f: Fish) => {
                    Row() {
                      Column()
                        .width(8)
                        .height(8)
                        .borderRadius(4)
                        .backgroundColor(Options.statusColor(f.status))
                        .margin({ right: 8 })
                      Column() {
                        Row() {
                          Text(f.speciesName)
                            .fontSize(14)
                            .fontColor("#12222B")
                            .fontWeight(FontWeight.Medium)
                          if (f.nickname !== "") {
                            Text(f.nickname)
                              .fontSize(12)
                              .fontColor("#7A8A99")
                              .margin({ left: 6 })
                          }
                        }
                        .width("100%")
                        .alignItems(VerticalAlign.Center)
                        Text(f.status + " · 入缸 " + f.addDate)
                          .fontSize(11)
                          .fontColor("#7A8A99")
                          .width("100%")
                          .margin({ top: 2 })
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Start)
                      Text("×" + f.count)
                        .fontSize(13)
                        .fontColor("#12222B")
                        .margin({ left: 8 })
                      Text("删除")
                        .fontSize(12)
                        .fontColor("#E5484D")
                        .padding({ left: 10, top: 4, bottom: 4 })
                        .onClick(() => {
                          this.confirmRemoveFish(f);
                        })
                    }
                    .width("100%")
                    .alignItems(VerticalAlign.Center)
                    .padding({ top: 7, bottom: 7 })
                  }, (f: Fish) => f.id + "_" + f.speciesName + "_" + f.nickname + "_" + f.count + "_" + f.status)
                }

                Divider()
                  .strokeWidth(1)
                  .color("#E3EDF1")
                  .margin({ top: 8, bottom: 4 })

                Text("添加鱼只")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                  .width("100%")
                  .margin({ top: 4, bottom: 6 })

                Row() {
                  TextInput({ text: this.fishName, placeholder: "品种名" })
                    .layoutWeight(3)
                    .height(38)
                    .fontSize(13)
                    .backgroundColor("#F2F7F9")
                    .borderRadius(8)
                    .onChange((v: string) => {
                      this.fishName = v;
                    })
                  TextInput({ text: this.fishCountText, placeholder: "数量" })
                    .type(InputType.Number)
                    .layoutWeight(1)
                    .height(38)
                    .fontSize(13)
                    .backgroundColor("#F2F7F9")
                    .borderRadius(8)
                    .margin({ left: 6 })
                    .onChange((v: string) => {
                      this.fishCountText = v;
                    })
                  Button("+ 添加")
                    .height(38)
                    .fontSize(12)
                    .fontColor("#FFFFFF")
                    .backgroundColor("#17A2B8")
                    .borderRadius(8)
                    .margin({ left: 6 })
                    .onClick(() => {
                      this.addFish();
                    })
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)

                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(Options.FISH_STATUSES, (st: string) => {
                    Row() {
                      Chip({
                        label: st,
                        selected: this.fishStatus === st,
                        onTap: () => {
                          this.fishStatus = st;
                        }
                      })
                    }
                    .margin({ right: 8, top: 8 })
                  }, (st: string) => st + "_" + (this.fishStatus === st ? "1" : "0"))
                }
                .width("100%")
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "最近维护" }) {
              Column() {
                if (this.maint.length === 0) {
                  Text("还没有维护记录")
                    .fontSize(12)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .padding({ top: 4, bottom: 4 })
                } else {
                  ForEach(this.maint, (m: MaintLog) => {
                    Row() {
                      Text(m.mDate)
                        .fontSize(12)
                        .fontColor("#7A8A99")
                        .width(80)
                      Text(Options.maintainIcon(m.kind))
                        .width(24)
                        .height(24)
                        .borderRadius(12)
                        .backgroundColor("#1A0B6E8A")
                        .fontColor("#0B6E8A")
                        .fontSize(12)
                        .textAlign(TextAlign.Center)
                        .margin({ right: 8 })
                      Column() {
                        Row() {
                          Text(m.kind)
                            .fontSize(13)
                            .fontColor("#12222B")
                            .fontWeight(FontWeight.Medium)
                          if (m.minutes > 0) {
                            Text(m.minutes + " 分钟")
                              .fontSize(11)
                              .fontColor("#7A8A99")
                              .margin({ left: 8 })
                          }
                        }
                        .width("100%")
                        .alignItems(VerticalAlign.Center)
                        if (m.note !== "") {
                          Text(m.note)
                            .fontSize(11)
                            .fontColor("#7A8A99")
                            .width("100%")
                            .maxLines(1)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                            .margin({ top: 2 })
                        }
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Start)
                    }
                    .width("100%")
                    .alignItems(VerticalAlign.Center)
                    .padding({ top: 6, bottom: 6 })
                  }, (m: MaintLog) => m.id + "_" + m.kind + "_" + m.mDate + "_" + m.minutes + "_" + m.note)
                }

                Text("查看全部 →")
                  .fontSize(12)
                  .fontColor("#17A2B8")
                  .width("100%")
                  .textAlign(TextAlign.End)
                  .padding({ top: 8, bottom: 2 })
                  .onClick(() => {
                    router.pushUrl({ url: "pages/MaintPage", params: { tankId: this.tankId } });
                  })
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }
            .margin({ bottom: 12 })

            Text("删除该缸")
              .fontSize(14)
              .fontColor("#E5484D")
              .width("100%")
              .textAlign(TextAlign.Center)
              .padding({ top: 13, bottom: 13 })
              .backgroundColor("#FFFFFF")
              .borderRadius(12)
              .onClick(() => {
                this.confirmDeleteTank();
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
