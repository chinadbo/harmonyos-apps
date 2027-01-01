import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { ParamLog } from '../model/ParamLog';
import { Tank } from '../model/Tank';
import { JudgeInput, JudgeResult, ParamJudge } from '../model/JudgeResult';
import { TankDao } from '../db/TankDao';
import { ParamDao } from '../db/ParamDao';
import { WaterJudge } from '../util/WaterJudge';
import { DateUtil } from '../util/DateUtil';
import { NumUtil } from '../util/NumUtil';
import { SectionCard } from '../components/SectionCard';
import { ParamRow } from '../components/ParamRow';

@Entry
@Component
export struct ParamEdit {
  @State paramId: number = 0;
  @State tankId: number = 0;
  @State tankType: string = "淡水";
  @State logDate: string = DateUtil.today();
  @State tempText: string = "";
  @State phText: string = "";
  @State ammoniaText: string = "";
  @State nitriteText: string = "";
  @State nitrateText: string = "";
  @State ghText: string = "";
  @State khText: string = "";
  @State salinityText: string = "";
  @State notes: string = "";
  @State preview: JudgeResult = new JudgeResult();
  private filled: boolean = false;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as Record<string, Object>;
    if (params !== null && params !== undefined) {
      const rawId = params["id"];
      if (rawId !== undefined && rawId !== null) {
        const v = Number(rawId);
        if (!isNaN(v) && v > 0) {
          this.paramId = v;
        }
      }
      const rawTank = params["tankId"];
      if (rawTank !== undefined && rawTank !== null) {
        const tv = Number(rawTank);
        if (!isNaN(tv) && tv > 0) {
          this.tankId = tv;
        }
      }
    }
    if (this.paramId > 0 && this.tankId <= 0) {
      await this.findTankByParam();
    }
    if (this.tankId > 0) {
      const tank = await TankDao.byId(this.tankId);
      if (tank !== null) {
        this.tankType = tank.type !== "" ? tank.type : "淡水";
      }
    }
    if (this.paramId > 0 && !this.filled) {
      await this.loadParam();
    }
    this.updatePreview();
  }

  private async findTankByParam(): Promise<void> {
    const tanks: Tank[] = await TankDao.list();
    for (let i = 0; i < tanks.length; i++) {
      const logs = await ParamDao.listByTank(tanks[i].id);
      for (let j = 0; j < logs.length; j++) {
        if (logs[j].id === this.paramId) {
          this.tankId = tanks[i].id;
          this.fillFrom(logs[j]);
          return;
        }
      }
    }
  }

  private async loadParam(): Promise<void> {
    if (this.tankId <= 0) {
      return;
    }
    const logs = await ParamDao.listByTank(this.tankId);
    for (let i = 0; i < logs.length; i++) {
      if (logs[i].id === this.paramId) {
        this.fillFrom(logs[i]);
        return;
      }
    }
  }

  private numText(v: number, digits: number): string {
    if (!(v > 0)) {
      return "";
    }
    return NumUtil.fmt(v, digits);
  }

  private fillFrom(p: ParamLog): void {
    this.filled = true;
    this.logDate = p.logDate !== "" ? p.logDate : DateUtil.today();
    this.tempText = this.numText(p.temperature, 2);
    this.phText = this.numText(p.ph, 2);
    this.ammoniaText = this.numText(p.ammonia, 4);
    this.nitriteText = this.numText(p.nitrite, 4);
    this.nitrateText = this.numText(p.nitrate, 2);
    this.ghText = this.numText(p.gh, 2);
    this.khText = this.numText(p.kh, 2);
    this.salinityText = this.numText(p.salinity, 3);
    this.notes = p.note;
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

  private hintOf(key: string, tankType: string): string {
    const t = tankType === "草缸" || tankType === "海水" || tankType === "虾缸" ? tankType : "淡水";
    if (key === "temperature") {
      if (t === "草缸") {
        return "草缸参考 22–26℃";
      }
      if (t === "海水") {
        return "海水参考 24–27℃";
      }
      if (t === "虾缸") {
        return "虾缸参考 20–25℃";
      }
      return "淡水参考 22–28℃";
    }
    if (key === "ph") {
      if (t === "草缸") {
        return "草缸参考 6.0–7.2";
      }
      if (t === "海水") {
        return "海水参考 7.9–8.4";
      }
      if (t === "虾缸") {
        return "虾缸参考 6.2–7.2";
      }
      return "淡水参考 6.5–8.0";
    }
    if (key === "ammonia" || key === "nitrite") {
      return "安全 ≤0.02 mg/L，>0.2 为危险";
    }
    if (key === "nitrate") {
      if (t === "草缸") {
        return "草缸参考 5–20 mg/L";
      }
      if (t === "海水") {
        return "海水参考 ≤5 mg/L";
      }
      if (t === "虾缸") {
        return "虾缸参考 ≤10 mg/L";
      }
      return "淡水参考 ≤20 mg/L";
    }
    if (key === "gh") {
      if (t === "草缸") {
        return "草缸参考 4–8 dGH";
      }
      if (t === "海水") {
        return "海水参考 8–12 dGH";
      }
      if (t === "虾缸") {
        return "虾缸参考 3–6 dGH";
      }
      return "淡水参考 4–12 dGH";
    }
    if (key === "kh") {
      if (t === "草缸") {
        return "草缸参考 2–6 dKH";
      }
      if (t === "海水") {
        return "海水参考 7–12 dKH";
      }
      if (t === "虾缸") {
        return "虾缸参考 1–3 dKH";
      }
      return "淡水参考 3–8 dKH";
    }
    if (key === "salinity") {
      return "海水参考 1.023–1.026 SG";
    }
    return "";
  }

  private updatePreview(): void {
    const input = new JudgeInput();
    input.tankType = this.tankType;
    input.temperature = this.toNum(this.tempText);
    input.ph = this.toNum(this.phText);
    input.ammonia = this.toNum(this.ammoniaText);
    input.nitrite = this.toNum(this.nitriteText);
    input.nitrate = this.toNum(this.nitrateText);
    input.gh = this.toNum(this.ghText);
    input.kh = this.toNum(this.khText);
    input.salinity = this.tankType === "海水" ? this.toNum(this.salinityText) : 0;
    this.preview = WaterJudge.judge(input);
  }

  private previewScoreText(): string {
    if (this.preview.items.length === 0) {
      return "-";
    }
    return "" + this.preview.score;
  }

  private previewScoreColor(): string {
    if (this.preview.items.length === 0) {
      return "#A0AEB8";
    }
    if (this.preview.score >= 85) {
      return "#2E9E6B";
    }
    if (this.preview.score >= 60) {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  private previewSummary(): string {
    if (this.preview.items.length === 0) {
      return "填写任意指标后实时给出判定";
    }
    return this.preview.summary;
  }

  async save(): Promise<void> {
    const d = this.logDate.trim();
    if (!DateUtil.isValidDate(d)) {
      promptAction.showToast({ message: "日期格式应为 yyyy-MM-dd" });
      return;
    }
    if (this.tankId <= 0) {
      promptAction.showToast({ message: "缺少鱼缸参数" });
      return;
    }
    const p = new ParamLog();
    p.id = this.paramId;
    p.tankId = this.tankId;
    p.logDate = d;
    p.temperature = this.toNum(this.tempText);
    p.ph = this.toNum(this.phText);
    p.ammonia = this.toNum(this.ammoniaText);
    p.nitrite = this.toNum(this.nitriteText);
    p.nitrate = this.toNum(this.nitrateText);
    p.gh = this.toNum(this.ghText);
    p.kh = this.toNum(this.khText);
    p.salinity = this.tankType === "海水" ? this.toNum(this.salinityText) : 0;
    p.note = this.notes.trim();
    if (this.paramId > 0) {
      await ParamDao.update(p);
    } else {
      await ParamDao.insert(p);
    }
    promptAction.showToast({ message: "已保存" });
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
      Text(this.paramId > 0 ? "编辑测水" : "记录测水")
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
  }

  build() {
    Column() {
      this.navBar()

      Scroll() {
        Column() {
          SectionCard({ title: "测水数据", subtitle: "未填写的项目按 0 保存（视为未测）" }) {
            Column() {
              Text("日期（yyyy-MM-dd）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextInput({ text: this.logDate, placeholder: "2026-01-01" })
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.logDate = v;
                })
                .margin({ bottom: 12 })

              Text("温度（℃）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
              Text(this.hintOf("temperature", this.tankType))
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 2, bottom: 6 })
              TextInput({ text: this.tempText, placeholder: "如：25" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.tempText = v;
                  this.updatePreview();
                })
                .margin({ bottom: 12 })

              Text("pH")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
              Text(this.hintOf("ph", this.tankType))
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 2, bottom: 6 })
              TextInput({ text: this.phText, placeholder: "如：7.0" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.phText = v;
                  this.updatePreview();
                })
                .margin({ bottom: 12 })

              Text("氨氮（mg/L）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
              Text(this.hintOf("ammonia", this.tankType))
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 2, bottom: 6 })
              TextInput({ text: this.ammoniaText, placeholder: "未测留空" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.ammoniaText = v;
                  this.updatePreview();
                })
                .margin({ bottom: 12 })

              Text("亚硝酸盐 NO2（mg/L）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
              Text(this.hintOf("nitrite", this.tankType))
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 2, bottom: 6 })
              TextInput({ text: this.nitriteText, placeholder: "未测留空" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.nitriteText = v;
                  this.updatePreview();
                })
                .margin({ bottom: 12 })

              Text("硝酸盐 NO3（mg/L）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
              Text(this.hintOf("nitrate", this.tankType))
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 2, bottom: 6 })
              TextInput({ text: this.nitrateText, placeholder: "未测留空" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.nitrateText = v;
                  this.updatePreview();
                })
                .margin({ bottom: 12 })

              Text("GH（dGH）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
              Text(this.hintOf("gh", this.tankType))
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 2, bottom: 6 })
              TextInput({ text: this.ghText, placeholder: "未测留空" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.ghText = v;
                  this.updatePreview();
                })
                .margin({ bottom: 12 })

              Text("KH（dKH）")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
              Text(this.hintOf("kh", this.tankType))
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 2, bottom: 6 })
              TextInput({ text: this.khText, placeholder: "未测留空" })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.khText = v;
                  this.updatePreview();
                })
                .margin({ bottom: 12 })

              if (this.tankType === "海水") {
                Text("盐度（比重 SG）")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width("100%")
                Text(this.hintOf("salinity", this.tankType))
                  .fontSize(11)
                  .fontColor("#A0AEB8")
                  .width("100%")
                  .margin({ top: 2, bottom: 6 })
                TextInput({ text: this.salinityText, placeholder: "如：1.025" })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor("#F2F7F9")
                  .borderRadius(8)
                  .onChange((v: string) => {
                    this.salinityText = v;
                    this.updatePreview();
                  })
                  .margin({ bottom: 12 })
              }

              Text("备注")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextArea({ text: this.notes, placeholder: "选填，如：换水后、下药后" })
                .height(80)
                .fontSize(14)
                .backgroundColor("#F2F7F9")
                .borderRadius(8)
                .onChange((v: string) => {
                  this.notes = v;
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .margin({ bottom: 12 })

          SectionCard({ title: "实时判定", subtitle: this.tankType + "缸参考区间" }) {
            Column() {
              Row() {
                Text(this.previewScoreText())
                  .fontSize(34)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.previewScoreColor())
                Text(this.previewSummary())
                  .fontSize(13)
                  .fontColor("#12222B")
                  .layoutWeight(1)
                  .margin({ left: 12 })
              }
              .width("100%")
              .alignItems(VerticalAlign.Center)

              if (this.preview.risks.length > 0) {
                Column() {
                  ForEach(this.preview.risks, (r: string, idx: number) => {
                    Text("· " + r)
                      .fontSize(12)
                      .fontColor("#E5484D")
                      .width("100%")
                      .margin({ top: idx === 0 ? 6 : 4 })
                  }, (r: string, idx: number) => idx + "_" + r)
                }
                .width("100%")
                .alignItems(HorizontalAlign.Start)
                .margin({ top: 8 })
              }

              ForEach(this.preview.items, (j: ParamJudge) => {
                ParamRow({ judge: j })
              }, (j: ParamJudge) => j.key + "_" + j.level + "_" + j.value)
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .margin({ bottom: 12 })

          Button("保存测水记录")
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
