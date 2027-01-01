import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Tank } from '../model/Tank';
import { MaintLog } from '../model/MaintLog';
import { TankDao } from '../db/TankDao';
import { MaintDao } from '../db/MaintDao';
import { Options } from '../data/Options';
import { DateUtil } from '../util/DateUtil';
import { SectionCard } from '../components/SectionCard';
import { Chip } from '../components/Chip';
import { EmptyView } from '../components/EmptyView';

@Entry
@Component
export struct MaintPage {
  @State tanks: Tank[] = [];
  @State curTankId: number = 0;
  @State allLogs: MaintLog[] = [];
  @State logs: MaintLog[] = [];
  @State kindFilter: string = "";
  @State addKind: string = "换水";
  @State minutesText: string = "";
  @State noteText: string = "";
  @State loaded: boolean = false;
  private paramTankId: number = 0;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== null && params !== undefined) {
      const raw = params["tankId"];
      if (raw !== undefined && raw !== null) {
        const v = Number(raw);
        if (!isNaN(v) && v > 0) {
          this.paramTankId = v;
        }
      }
    }
  }

  onPageShow(): void {
    this.load();
  }

  async load(): Promise<void> {
    this.tanks = await TankDao.list();
    let target = 0;
    if (this.paramTankId > 0) {
      for (let i = 0; i < this.tanks.length; i++) {
        if (this.tanks[i].id === this.paramTankId) {
          target = this.paramTankId;
          break;
        }
      }
    } else if (this.curTankId > 0) {
      for (let i = 0; i < this.tanks.length; i++) {
        if (this.tanks[i].id === this.curTankId) {
          target = this.curTankId;
          break;
        }
      }
    }
    if (target === 0 && this.tanks.length > 0) {
      target = this.tanks[0].id;
    }
    this.curTankId = target;
    await this.reloadLogs();
    this.loaded = true;
  }

  async reloadLogs(): Promise<void> {
    if (this.curTankId > 0) {
      this.allLogs = await MaintDao.listByTank(this.curTankId);
    } else {
      this.allLogs = [];
    }
    this.applyFilter();
  }

  private applyFilter(): void {
    if (this.kindFilter === "") {
      this.logs = this.allLogs;
      return;
    }
    const res: MaintLog[] = [];
    for (let i = 0; i < this.allLogs.length; i++) {
      if (this.allLogs[i].kind === this.kindFilter) {
        res.push(this.allLogs[i]);
      }
    }
    this.logs = res;
  }

  private statText(): string {
    if (this.allLogs.length === 0) {
      return "暂无维护记录";
    }
    const last = this.allLogs[0];
    return "共 " + this.allLogs.length + " 次 · 最近一次 " + last.kind + " 于 " + last.mDate;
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

  async addLog(): Promise<void> {
    if (this.curTankId <= 0) {
      promptAction.showToast({ message: "请先选择鱼缸" });
      return;
    }
    let minutes = this.toNum(this.minutesText);
    if (minutes < 0) {
      minutes = 0;
    }
    const m = new MaintLog();
    m.tankId = this.curTankId;
    m.kind = this.addKind;
    m.mDate = DateUtil.today();
    m.minutes = Math.round(minutes);
    m.note = this.noteText.trim();
    await MaintDao.insert(m);
    this.minutesText = "";
    this.noteText = "";
    AppStorage.setOrCreate("aqua_refresh", DateUtil.nowTs());
    await this.reloadLogs();
    promptAction.showToast({ message: "已记录" });
  }

  async removeLog(id: number): Promise<void> {
    await MaintDao.remove(id);
    AppStorage.setOrCreate("aqua_refresh", DateUtil.nowTs());
    await this.reloadLogs();
  }

  confirmRemoveLog(m: MaintLog): void {
    AlertDialog.show({
      title: "删除维护记录",
      message: "确定删除这条「" + m.kind + "」记录吗？",
      primaryButton: { value: "取消", action: () => {} },
      secondaryButton: {
        value: "删除",
        fontColor: "#E5484D",
        action: () => {
          this.removeLog(m.id);
        }
      }
    });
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
      Text("维护日志")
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
          if (this.loaded && this.tanks.length === 0) {
            EmptyView({ icon: "🧽", text: "还没有鱼缸", hint: "先去鱼缸页新建一个鱼缸，再记录维护" })
          } else {
            if (this.paramTankId <= 0 && this.tanks.length > 0) {
              Scroll() {
                Row() {
                  ForEach(this.tanks, (t: Tank) => {
                    Row() {
                      Chip({
                        label: t.name,
                        selected: this.curTankId === t.id,
                        onTap: () => {
                          if (this.curTankId !== t.id) {
                            this.curTankId = t.id;
                            this.reloadLogs();
                          }
                        }
                      })
                    }
                    .margin({ right: 8 })
                  }, (t: Tank) => t.id + "_" + t.name + "_" + (this.curTankId === t.id ? "1" : "0"))
                }
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .width("100%")
              .margin({ bottom: 10 })
            }

            Scroll() {
              Row() {
                Row() {
                  Chip({
                    label: "全部",
                    selected: this.kindFilter === "",
                    onTap: () => {
                      if (this.kindFilter !== "") {
                        this.kindFilter = "";
                        this.applyFilter();
                      }
                    }
                  })
                }
                .margin({ right: 8 })
                ForEach(Options.MAINT_KINDS, (k: string) => {
                  Row() {
                    Chip({
                      label: k,
                      selected: this.kindFilter === k,
                      onTap: () => {
                        if (this.kindFilter !== k) {
                          this.kindFilter = k;
                          this.applyFilter();
                        }
                      }
                    })
                  }
                  .margin({ right: 8 })
                }, (k: string) => k + "_" + (this.kindFilter === k ? "1" : "0"))
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width("100%")
            .margin({ bottom: 10 })

            Text(this.statText())
              .fontSize(13)
              .fontColor("#0B6E8A")
              .width("100%")
              .backgroundColor("#E6F3F7")
              .borderRadius(10)
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .margin({ bottom: 12 })

            SectionCard({ title: "日志列表", subtitle: this.kindFilter === "" ? "全部类型" : this.kindFilter }) {
              Column() {
                if (this.logs.length === 0) {
                  Text("该分类暂无维护记录")
                    .fontSize(12)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .padding({ top: 6, bottom: 6 })
                } else {
                  ForEach(this.logs, (m: MaintLog) => {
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

                      Text("删除")
                        .fontSize(12)
                        .fontColor("#E5484D")
                        .padding({ left: 8, top: 4, bottom: 4 })
                        .onClick(() => {
                          this.confirmRemoveLog(m);
                        })
                    }
                    .width("100%")
                    .alignItems(VerticalAlign.Center)
                    .padding({ top: 6, bottom: 6 })
                  }, (m: MaintLog) => m.id + "_" + m.kind + "_" + m.mDate + "_" + m.minutes + "_" + m.note)
                }
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "快速记录", subtitle: "日期自动记为今天" }) {
              Column() {
                Text("类型")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width("100%")
                  .margin({ bottom: 6 })
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(Options.MAINT_KINDS, (k: string) => {
                    Row() {
                      Chip({
                        label: k,
                        selected: this.addKind === k,
                        onTap: () => {
                          this.addKind = k;
                        }
                      })
                    }
                    .margin({ right: 8, bottom: 8 })
                  }, (k: string) => k + "_" + (this.addKind === k ? "1" : "0"))
                }
                .width("100%")

                Row() {
                  TextInput({ text: this.minutesText, placeholder: "耗时（分钟）" })
                    .type(InputType.Number)
                    .layoutWeight(1)
                    .height(40)
                    .fontSize(13)
                    .backgroundColor("#F2F7F9")
                    .borderRadius(8)
                    .onChange((v: string) => {
                      this.minutesText = v;
                    })
                  TextInput({ text: this.noteText, placeholder: "备注（选填）" })
                    .layoutWeight(2)
                    .height(40)
                    .fontSize(13)
                    .backgroundColor("#F2F7F9")
                    .borderRadius(8)
                    .margin({ left: 8 })
                    .onChange((v: string) => {
                      this.noteText = v;
                    })
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)
                .margin({ bottom: 10 })

                Button("+ 记录")
                  .width("100%")
                  .height(42)
                  .fontSize(14)
                  .fontColor("#FFFFFF")
                  .backgroundColor("#0B6E8A")
                  .borderRadius(10)
                  .onClick(() => {
                    this.addLog();
                  })
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }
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
