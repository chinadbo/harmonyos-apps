import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Tank } from '../model/Tank';
import { Options } from '../data/Options';
import { TankDao } from '../db/TankDao';
import { AquaService } from '../service/AquaService';
import { DateUtil } from '../util/DateUtil';
import { NumUtil } from '../util/NumUtil';
import { SectionCard } from '../components/SectionCard';
import { Chip } from '../components/Chip';

@Entry
@Component
export struct TankEdit {
  @State tankId: number = 0;
  @State nameText: string = "";
  @State tankType: string = "淡水";
  @State capacityText: string = "";
  @State setupDate: string = DateUtil.today();
  @State filterType: string = Options.FILTER_TYPES[0];
  @State substrate: string = Options.SUBSTRATES[0];
  @State co2On: boolean = false;
  @State lightText: string = "8";
  @State tempText: string = "25";
  @State cycleText: string = "7";
  @State notes: string = "";

  async aboutToAppear(): Promise<void> {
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
    if (this.tankId > 0) {
      const t = await TankDao.byId(this.tankId);
      if (t !== null) {
        this.nameText = t.name;
        this.tankType = t.type !== "" ? t.type : "淡水";
        this.capacityText = t.capacityL > 0 ? NumUtil.fmt(t.capacityL, 1) : "";
        this.setupDate = t.setupDate !== "" ? t.setupDate : DateUtil.today();
        this.filterType = t.filterType;
        this.substrate = t.substrate;
        this.co2On = t.co2 === 1;
        this.lightText = NumUtil.fmt(t.lightHours, 1);
        this.tempText = NumUtil.fmt(t.targetTemp > 0 ? t.targetTemp : 25, 1);
        this.cycleText = t.changeCycle > 0 ? "" + t.changeCycle : "7";
        this.notes = t.notes;
      }
    }
  }

  private parseNum(s: string): number {
    const t = s.trim();
    if (t === "") {
      return NaN;
    }
    return Number(t);
  }

  async save(): Promise<void> {
    const name = this.nameText.trim();
    if (name === "") {
      promptAction.showToast({ message: "请填写缸名" });
      return;
    }
    const capacity = this.parseNum(this.capacityText);
    if (isNaN(capacity) || capacity <= 0) {
      promptAction.showToast({ message: "容量需为大于 0 的数字" });
      return;
    }
    const sd = this.setupDate.trim();
    if (!DateUtil.isValidDate(sd)) {
      promptAction.showToast({ message: "开缸日期格式应为 yyyy-MM-dd" });
      return;
    }
    const light = this.parseNum(this.lightText);
    if (isNaN(light) || light < 0) {
      promptAction.showToast({ message: "照明时长需为有效数字" });
      return;
    }
    const temp = this.parseNum(this.tempText);
    if (isNaN(temp) || temp < 20 || temp > 32) {
      promptAction.showToast({ message: "目标温度需在 20–32℃ 之间" });
      return;
    }
    const cycle = this.parseNum(this.cycleText);
    if (isNaN(cycle) || cycle < 1 || cycle > 90) {
      promptAction.showToast({ message: "换水周期需在 1–90 天之间" });
      return;
    }

    const t = new Tank();
    t.id = this.tankId;
    t.name = name;
    t.type = this.tankType;
    t.capacityL = capacity;
    t.setupDate = sd;
    t.filterType = this.filterType;
    t.substrate = this.substrate;
    t.co2 = this.tankType === "草缸" && this.co2On ? 1 : 0;
    t.lightHours = light;
    t.targetTemp = temp;
    t.changeCycle = Math.round(cycle);
    t.notes = this.notes.trim();
    await AquaService.saveTank(t);
    promptAction.showToast({ message: "已保存" });
    AppStorage.setOrCreate("aqua_refresh", DateUtil.nowTs());
    router.back();
  }

  build() {
    Column() {
      Row() {
        Text("← 返回")
          .fontSize(14)
          .fontColor("#0B6E8A")
          .width(64)
          .padding({ top: 6, bottom: 6 })
          .onClick(() => {
            router.back();
          })
        Text(this.tankId > 0 ? "编辑鱼缸" : "新建鱼缸")
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor("#12222B")
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text("保存")
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor("#0B6E8A")
          .width(64)
          .textAlign(TextAlign.End)
          .padding({ top: 6, bottom: 6 })
          .onClick(() => {
            this.save();
          })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .backgroundColor("#FFFFFF")

      Scroll() {
        Column() {
          SectionCard({ title: "基本信息" }) {
            Column() {
              Text("缸名")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.nameText, placeholder: "如：客厅草缸" })
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.nameText = v;
                })
                .margin({ bottom: 12 })

              Text("类型")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(Options.TANK_TYPES, (opt: string) => {
                  Row() {
                    Chip({
                      label: opt,
                      selected: this.tankType === opt,
                      onTap: () => {
                        this.tankType = opt;
                        if (opt !== "草缸") {
                          this.co2On = false;
                        }
                      }
                    })
                  }
                  .margin({ right: 8, bottom: 8 })
                }, (opt: string) => opt + "_" + (this.tankType === opt ? "1" : "0"))
              }
              .width("100%")

              Text("容量（L）")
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

              Text("开缸日期（yyyy-MM-dd）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.setupDate, placeholder: "2026-01-01" })
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.setupDate = v;
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .margin({ bottom: 12 })

          SectionCard({ title: "设备与水体" }) {
            Column() {
              Text("过滤方式")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(Options.FILTER_TYPES, (opt: string) => {
                  Row() {
                    Chip({
                      label: opt,
                      selected: this.filterType === opt,
                      onTap: () => {
                        this.filterType = opt;
                      }
                    })
                  }
                  .margin({ right: 8, bottom: 8 })
                }, (opt: string) => opt + "_" + (this.filterType === opt ? "1" : "0"))
              }
              .width("100%")

              Text("底砂")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(Options.SUBSTRATES, (opt: string) => {
                  Row() {
                    Chip({
                      label: opt,
                      selected: this.substrate === opt,
                      onTap: () => {
                        this.substrate = opt;
                      }
                    })
                  }
                  .margin({ right: 8, bottom: 8 })
                }, (opt: string) => opt + "_" + (this.substrate === opt ? "1" : "0"))
              }
              .width("100%")

              if (this.tankType === "草缸") {
                Row() {
                  Column() {
                    Text("CO2")
                      .fontSize(14)
                      .fontColor("#12222B")
                    Text("草缸建议配合 CO2 使用")
                      .fontSize(11)
                      .fontColor("#7A8A99")
                      .margin({ top: 2 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  Toggle({ type: ToggleType.Switch, isOn: this.co2On })
                    .selectedColor("#0B6E8A")
                    .onChange((isOn: boolean) => {
                      this.co2On = isOn;
                    })
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)
                .margin({ bottom: 12 })
              }

              Text("照明时长（小时/天）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.lightText, placeholder: "8" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.lightText = v;
                })
                .margin({ bottom: 12 })

              Text("目标温度（℃）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.tempText, placeholder: "25" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.tempText = v;
                })
                .margin({ bottom: 12 })

              Text("换水周期（天）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.cycleText, placeholder: "7" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.cycleText = v;
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .margin({ bottom: 12 })

          SectionCard({ title: "备注" }) {
            Column() {
              TextArea({ text: this.notes, placeholder: "选填，如：造景、设备、生物情况" })
                .height(90)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.notes = v;
                })
            }
            .width("100%")
          }
          .margin({ bottom: 12 })

          Button(this.tankId > 0 ? "保存修改" : "创建鱼缸")
            .width("100%")
            .height(44)
            .fontSize(15)
            .fontColor("#FFFFFF")
            .backgroundColor("#0B6E8A")
            .borderRadius(12)
            .onClick(() => {
              this.save();
            })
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
