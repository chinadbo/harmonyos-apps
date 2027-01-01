import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Tank } from '../model/Tank';
import { ChangeResult } from '../model/ChangeResult';
import { TankDao } from '../db/TankDao';
import { WaterCalc } from '../util/WaterCalc';
import { NumUtil } from '../util/NumUtil';
import { SectionCard } from '../components/SectionCard';
import { Chip } from '../components/Chip';

interface KeyValue {
  label: string;
  value: string;
}

const PCT_OPTIONS: number[] = [10, 20, 30, 50];

@Entry
@Component
export struct CalcPage {
  @State tanks: Tank[] = [];
  @State curTankId: number = 0;
  @State tankType: string = "淡水";
  @State capacityText: string = "";
  @State pct: number = 20;
  @State customPct: boolean = false;
  @State customPctText: string = "";
  @State newTempText: string = "";
  @State targetTemp: number = 25;
  @State result: ChangeResult = new ChangeResult();
  @State hasResult: boolean = false;
  @State saltPreview: number = 0;
  @State dilCurText: string = "";
  @State dilTargetText: string = "";
  @State dilResult: number = 0;
  @State dilReady: boolean = false;
  @State tcVolText: string = "";
  @State tcTankText: string = "";
  @State tcNewText: string = "";
  @State tcTargetText: string = "";
  @State tcResult: number = 0;
  @State tcReady: boolean = false;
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
    }
    if (target === 0 && this.curTankId > 0) {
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
    if (target > 0) {
      this.selectTank(target);
    } else {
      this.curTankId = 0;
    }
    this.loaded = true;
    this.updateDil();
    this.updateTempCalc();
  }

  private selectTank(id: number): void {
    for (let i = 0; i < this.tanks.length; i++) {
      const t = this.tanks[i];
      if (t.id === id) {
        this.curTankId = t.id;
        this.tankType = t.type !== "" ? t.type : "淡水";
        this.capacityText = NumUtil.fmt(t.capacityL, 1);
        this.targetTemp = t.targetTemp > 0 ? t.targetTemp : 25;
        this.newTempText = NumUtil.fmt(this.targetTemp, 1);
        this.tcVolText = NumUtil.fmt(t.capacityL, 1);
        this.tcTankText = NumUtil.fmt(this.targetTemp, 1);
        this.hasResult = false;
        return;
      }
    }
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

  private calcChange(): void {
    const cap = this.toNum(this.capacityText);
    const pct = this.customPct ? this.toNum(this.customPctText) : this.pct;
    let newTemp = this.toNum(this.newTempText);
    if (this.newTempText.trim() === "") {
      newTemp = this.targetTemp;
    }
    this.result = WaterCalc.waterChange(cap, pct, this.targetTemp, newTemp, this.tankType);
    this.saltPreview = WaterCalc.sgToPpt(1.025);
    this.hasResult = true;
    if (this.result.warnings.length > 0 && cap <= 0) {
      promptAction.showToast({ message: "请先选择鱼缸或填写缸容" });
    }
  }

  private resultItems(): KeyValue[] {
    const items: KeyValue[] = [];
    if (this.tankType === "海水") {
      items.push({ label: "配盐量", value: this.result.saltG + " g" });
      items.push({
        label: "盐度换算",
        value: "比重 1.025 → " + NumUtil.fmt(this.saltPreview, 1) + " ‰"
      });
    } else {
      items.push({ label: "配盐量", value: "无需配盐" });
    }
    items.push({ label: "换水比例", value: NumUtil.fmt(this.result.pct, 1) + " %" });
    items.push({ label: "目标水温", value: NumUtil.fmt(this.result.targetTemp, 1) + " ℃" });
    return items;
  }

  private updateDil(): void {
    const cur = this.toNum(this.dilCurText);
    const tar = this.toNum(this.dilTargetText);
    this.dilReady = cur > 0 && tar > 0;
    this.dilResult = WaterCalc.dilutionPct(cur, tar);
  }

  private dilText(): string {
    if (!this.dilReady) {
      return "输入当前值与目标值后显示结果";
    }
    if (this.dilResult <= 0) {
      return "当前值已达标，无需换水";
    }
    return "需换水 " + NumUtil.fmt(this.dilResult, 1) + " %";
  }

  private updateTempCalc(): void {
    const vol = this.toNum(this.tcVolText);
    const tTank = this.toNum(this.tcTankText);
    const tNew = this.toNum(this.tcNewText);
    const tTarget = this.toNum(this.tcTargetText);
    this.tcReady = vol > 0 && tTank > 0 && tNew > 0 && tTarget > 0;
    this.tcResult = WaterCalc.needVolumeForTemp(vol, tTank, tNew, tTarget);
  }

  private tcText(): string {
    if (!this.tcReady) {
      return "填写完整参数后显示结果";
    }
    if (this.tcResult <= 0) {
      return "当前参数无法达到目标（检查新水温度方向）";
    }
    return "需换 " + NumUtil.fmt(this.tcResult, 1) + " L";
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
      Text("换水计算")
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
          SectionCard({ title: "换水计算" }) {
            Column() {
              Text("选择鱼缸")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              if (this.loaded && this.tanks.length === 0) {
                Text("还没有鱼缸，可直接填写缸容手动计算")
                  .fontSize(12)
                  .fontColor("#A0AEB8")
                  .width("100%")
                  .margin({ bottom: 10 })
              } else {
                Scroll() {
                  Row() {
                    ForEach(this.tanks, (t: Tank) => {
                      Row() {
                        Chip({
                          label: t.name,
                          selected: this.curTankId === t.id,
                          onTap: () => {
                            if (this.curTankId !== t.id) {
                              this.selectTank(t.id);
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

              Text("类型 " + this.tankType + " · 目标水温 " + NumUtil.fmt(this.targetTemp, 1) + " ℃ · 容量（L）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.capacityText, placeholder: "如：60" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.capacityText = v;
                })
                .margin({ bottom: 12 })

              Text("换水比例")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(PCT_OPTIONS, (n: number) => {
                  Row() {
                    Chip({
                      label: n + "%",
                      selected: !this.customPct && this.pct === n,
                      onTap: () => {
                        this.customPct = false;
                        this.pct = n;
                      }
                    })
                  }
                  .margin({ right: 8, bottom: 8 })
                }, (n: number) => n + "_" + (!this.customPct && this.pct === n ? "1" : "0"))
                Row() {
                  Chip({
                    label: "自定义",
                    selected: this.customPct,
                    onTap: () => {
                      this.customPct = true;
                    }
                  })
                }
                .margin({ right: 8, bottom: 8 })
              }
              .width("100%")

              if (this.customPct) {
                TextInput({ text: this.customPctText, placeholder: "自定义比例（%）" })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor("#F2F7F9")
                  .borderRadius(8)
                  .onChange((v: string) => {
                    this.customPctText = v;
                  })
                  .margin({ bottom: 12 })
              }

              Text("新水温度（℃）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.newTempText, placeholder: "如：25" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.newTempText = v;
                })
                .margin({ bottom: 12 })

              Button("计算")
                .width("100%")
                .height(44)
                .fontSize(15)
                .fontColor("#FFFFFF")
                .backgroundColor("#0B6E8A")
                .borderRadius(12)
                .onClick(() => {
                  this.calcChange();
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .margin({ bottom: 12 })

          if (this.hasResult) {
            SectionCard({ title: "计算结果" }) {
              Column() {
                Text("换水量")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width("100%")
                Text(NumUtil.fmt(this.result.waterL, 2) + " L")
                  .fontSize(34)
                  .fontWeight(FontWeight.Bold)
                  .fontColor("#0B6E8A")
                  .width("100%")
                  .margin({ top: 2, bottom: 8 })

                ForEach(this.resultItems(), (kv: KeyValue) => {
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
                }, (kv: KeyValue) => kv.label + "_" + kv.value)

                if (this.result.warnings.length > 0) {
                  Column() {
                    ForEach(this.result.warnings, (w: string, idx: number) => {
                      Text("· " + w)
                        .fontSize(12)
                        .fontColor("#D98C1F")
                        .width("100%")
                        .margin({ top: idx === 0 ? 0 : 4 })
                    }, (w: string, idx: number) => idx + "_" + w)
                  }
                  .width("100%")
                  .alignItems(HorizontalAlign.Start)
                  .margin({ top: 8 })
                }
              }
              .width("100%")
              .alignItems(HorizontalAlign.Start)
            }
            .margin({ bottom: 12 })
          }

          SectionCard({ title: "参数稀释", subtitle: "把某项指标从当前值降到目标值需要换掉的比例" }) {
            Column() {
              Row() {
                TextInput({ text: this.dilCurText, placeholder: "当前值" })
                  .type(InputType.Number)
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(13)
                  .backgroundColor("#F2F7F9")
                  .borderRadius(8)
                  .onChange((v: string) => {
                    this.dilCurText = v;
                    this.updateDil();
                  })
                TextInput({ text: this.dilTargetText, placeholder: "目标值" })
                  .type(InputType.Number)
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(13)
                  .backgroundColor("#F2F7F9")
                  .borderRadius(8)
                  .margin({ left: 8 })
                  .onChange((v: string) => {
                    this.dilTargetText = v;
                    this.updateDil();
                  })
              }
              .width("100%")
              .alignItems(VerticalAlign.Center)

              Text(this.dilText())
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.dilReady && this.dilResult > 0 ? "#0B6E8A" : "#2E9E6B")
                .width("100%")
                .margin({ top: 10 })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .margin({ bottom: 12 })

          SectionCard({ title: "温度换算", subtitle: "需要换掉多少升水才能从 A℃ 到 B℃" }) {
            Column() {
              Text("缸容（L）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.tcVolText, placeholder: "如：60" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.tcVolText = v;
                  this.updateTempCalc();
                })
                .margin({ bottom: 10 })

              Row() {
                Column() {
                  Text("当前温度（℃）")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .margin({ bottom: 6 })
                  TextInput({ text: this.tcTankText, placeholder: "如：30" })
                    .type(InputType.Number)
                    .height(42)
                    .fontSize(14)
                    .backgroundColor("#F2F7F9")
                    .borderRadius(8)
                    .onChange((v: string) => {
                      this.tcTankText = v;
                      this.updateTempCalc();
                    })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Column() {
                  Text("目标温度（℃）")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .margin({ bottom: 6 })
                  TextInput({ text: this.tcTargetText, placeholder: "如：25" })
                    .type(InputType.Number)
                    .height(42)
                    .fontSize(14)
                    .backgroundColor("#F2F7F9")
                    .borderRadius(8)
                    .onChange((v: string) => {
                      this.tcTargetText = v;
                      this.updateTempCalc();
                    })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 8 })
              }
              .width("100%")
              .margin({ bottom: 10 })

              Text("新水温度（℃）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.tcNewText, placeholder: "如：18" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.tcNewText = v;
                  this.updateTempCalc();
                })
                .margin({ bottom: 10 })

              Text(this.tcText())
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.tcReady && this.tcResult > 0 ? "#0B6E8A" : "#7A8A99")
                .width("100%")
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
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
