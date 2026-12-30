import promptAction from "@ohos.promptAction";
import {
  SeveranceReq,
  SeveranceResult,
  OvertimeReq,
  OvertimeResult,
  AnnualReq,
  AnnualResult
} from "../model/CalcResult";
import { LaborCalc } from "../util/LaborCalc";
import { DateUtil } from "../util/DateUtil";
import { NumUtil } from "../util/NumUtil";
import { LEAVE_TYPES } from "../data/Options";
import { CaseService } from "../service/CaseService";
import { CalcField } from "../components/CalcField";
import { Chip } from "../components/Chip";
import { ResultCard } from "../components/ResultCard";

@Component
export struct CalcView {
  @Prop active: number = 0;
  @Prop @Watch("onRefresh") refreshTick: number = 0;
  @State mode: number = 0;
  @State showResult: boolean = false;

  @State startDate: string = "";
  @State endDate: string = "";
  @State salary0: string = "";
  @State avgCityWage0: string = "";
  @State leaveType: string = LEAVE_TYPES[0];

  @State otSalary: string = "";
  @State weekdayHours: string = "";
  @State restdayHours: string = "";
  @State holidayHours: string = "";

  @State workYears: string = "";
  @State daysWorked: string = "";
  @State unusedDays: string = "";
  @State anSalary: string = "";

  @State sevResult: SeveranceResult | null = null;
  @State otResult: OvertimeResult | null = null;
  @State anResult: AnnualResult | null = null;

  onRefresh(propName: string): void {
  }

  private setMode(m: number): void {
    this.mode = m;
    this.showResult = false;
    this.sevResult = null;
    this.otResult = null;
    this.anResult = null;
  }

  private setLeaveType(v: string): void {
    this.leaveType = v;
    this.showResult = false;
    this.sevResult = null;
  }

  private compute(): void {
    if (this.mode === 0) {
      this.computeSeverance();
    } else if (this.mode === 1) {
      this.computeOvertime();
    } else {
      this.computeAnnual();
    }
  }

  private computeSeverance(): void {
    if (!DateUtil.isValidDate(this.startDate) || !DateUtil.isValidDate(this.endDate)) {
      promptAction.showToast({ message: "请填写正确日期（YYYY-MM-DD）" });
      return;
    }
    if (NumUtil.num(this.salary0) <= 0) {
      promptAction.showToast({ message: "请填写大于 0 的月均工资" });
      return;
    }
    const req: SeveranceReq = {
      start: this.startDate,
      end: this.endDate,
      monthlySalary: NumUtil.num(this.salary0),
      avgCityWage: NumUtil.num(this.avgCityWage0),
      leaveType: this.leaveType
    };
    const res: SeveranceResult = LaborCalc.calcSeverance(req);
    this.sevResult = res;
    this.otResult = null;
    this.anResult = null;
    this.showResult = true;
    CaseService.addCalcRecord("severance", LaborCalc.conclusion(res),
      JSON.stringify(req), JSON.stringify(res)).then(() => {
    }).catch(() => {
    });
  }

  private computeOvertime(): void {
    if (NumUtil.num(this.otSalary) <= 0) {
      promptAction.showToast({ message: "请填写大于 0 的月工资" });
      return;
    }
    const req: OvertimeReq = {
      monthlySalary: NumUtil.num(this.otSalary),
      weekdayHours: NumUtil.num(this.weekdayHours),
      restdayHours: NumUtil.num(this.restdayHours),
      holidayHours: NumUtil.num(this.holidayHours)
    };
    const res: OvertimeResult = LaborCalc.calcOvertime(req);
    this.otResult = res;
    this.sevResult = null;
    this.anResult = null;
    this.showResult = true;
    CaseService.addCalcRecord("overtime", "加班费合计 " + NumUtil.yuan(res.total) + " 元",
      JSON.stringify(req), JSON.stringify(res)).then(() => {
    }).catch(() => {
    });
  }

  private computeAnnual(): void {
    if (NumUtil.num(this.anSalary) <= 0) {
      promptAction.showToast({ message: "请填写大于 0 的月工资" });
      return;
    }
    const req: AnnualReq = {
      workYears: NumUtil.num(this.workYears),
      daysWorkedThisYear: NumUtil.num(this.daysWorked),
      unusedDays: NumUtil.num(this.unusedDays),
      monthlySalary: NumUtil.num(this.anSalary)
    };
    const res: AnnualResult = LaborCalc.calcAnnual(req);
    this.anResult = res;
    this.sevResult = null;
    this.otResult = null;
    this.showResult = true;
    CaseService.addCalcRecord("annual",
      "未休年假 " + res.payableDays + " 天 应付 " + NumUtil.yuan(res.amount300) + " 元",
      JSON.stringify(req), JSON.stringify(res)).then(() => {
    }).catch(() => {
    });
  }

  @Builder
  modeChip(index: number, label: string) {
    Chip({
      text: label,
      selected: this.mode === index,
      onTap: (t: string) => {
        this.setMode(index);
      }
    })
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Row({ space: 8 }) {
            this.modeChip(0, "离职补偿")
            this.modeChip(1, "加班费")
            this.modeChip(2, "年假折算")
          }
          .width("100%")
          .margin({ bottom: 14 })

          if (this.mode === 0) {
            CalcField({
              label: "入职日期", value: this.startDate, hint: "YYYY-MM-DD", numeric: false,
              onChange: (v: string) => {
                this.startDate = v;
              }
            })
            CalcField({
              label: "离职日期", value: this.endDate, hint: "YYYY-MM-DD", numeric: false,
              onChange: (v: string) => {
                this.endDate = v;
              }
            })
            CalcField({
              label: "月均工资", value: this.salary0, unit: "元", hint: "离职前 12 个月平均",
              onChange: (v: string) => {
                this.salary0 = v;
              }
            })
            CalcField({
              label: "当地社平月均工资", value: this.avgCityWage0, unit: "元", hint: "可留空则不封顶",
              onChange: (v: string) => {
                this.avgCityWage0 = v;
              }
            })
            Text("解除情形")
              .fontSize(13)
              .fontColor("#4A5A6A")
              .width("100%")
              .margin({ bottom: 6 })
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(LEAVE_TYPES, (t: string) => {
                Column() {
                  Chip({
                    text: t,
                    selected: this.leaveType === t,
                    onTap: (v: string) => {
                      this.setLeaveType(v);
                    }
                  })
                }
                .margin({ right: 8, bottom: 8 })
              }, (t: string) => t + "_" + (this.leaveType === t ? "1" : "0"))
            }
            .width("100%")
            .margin({ bottom: 6 })
          } else if (this.mode === 1) {
            CalcField({
              label: "月工资", value: this.otSalary, unit: "元", hint: "离职前 12 个月平均",
              onChange: (v: string) => {
                this.otSalary = v;
              }
            })
            CalcField({
              label: "工作日延时加班", value: this.weekdayHours, unit: "小时", hint: "1.5 倍",
              onChange: (v: string) => {
                this.weekdayHours = v;
              }
            })
            CalcField({
              label: "休息日加班", value: this.restdayHours, unit: "小时", hint: "2 倍",
              onChange: (v: string) => {
                this.restdayHours = v;
              }
            })
            CalcField({
              label: "法定节假日加班", value: this.holidayHours, unit: "小时", hint: "3 倍",
              onChange: (v: string) => {
                this.holidayHours = v;
              }
            })
          } else {
            CalcField({
              label: "累计工作年限", value: this.workYears, unit: "年", hint: "含此前单位工龄",
              onChange: (v: string) => {
                this.workYears = v;
              }
            })
            CalcField({
              label: "本年已过天数", value: this.daysWorked, unit: "天", hint: "1-365",
              onChange: (v: string) => {
                this.daysWorked = v;
              }
            })
            CalcField({
              label: "未休天数", value: this.unusedDays, unit: "天", hint: "应休未休天数",
              onChange: (v: string) => {
                this.unusedDays = v;
              }
            })
            CalcField({
              label: "月工资", value: this.anSalary, unit: "元", hint: "前 12 个月平均",
              onChange: (v: string) => {
                this.anSalary = v;
              }
            })
          }

          Button("计算")
            .width("100%")
            .height(46)
            .backgroundColor("#0E5C8A")
            .fontColor("#FFFFFF")
            .borderRadius(10)
            .onClick(() => {
              this.compute();
            })

          if (this.showResult && this.mode === 0 && this.sevResult !== null) {
            Column() {
              ResultCard({
                title: "经济补偿预估合计",
                amount: this.sevResult.total,
                lines: this.sevResult.lines,
                warnings: this.sevResult.warnings
              })
            }
            .width("100%")
            .margin({ top: 14 })
          }

          if (this.showResult && this.mode === 1 && this.otResult !== null) {
            Column() {
              ResultCard({
                title: "加班费合计",
                amount: this.otResult.total,
                lines: this.otResult.lines,
                warnings: []
              })
            }
            .width("100%")
            .margin({ top: 14 })
          }

          if (this.showResult && this.mode === 2 && this.anResult !== null) {
            Column() {
              ResultCard({
                title: "未休年假应付（300%）",
                amount: this.anResult.amount300,
                lines: this.anResult.lines,
                warnings: this.anResult.warnings
              })
            }
            .width("100%")
            .margin({ top: 14 })
          }

          Text("以上为通用口径计算，仅供参考，不构成法律意见")
            .fontSize(11)
            .fontColor("#A5B1BD")
            .width("100%")
            .textAlign(TextAlign.Center)
            .margin({ top: 16, bottom: 8 })
        }
        .width("100%")
      }
      .width("100%")
      .height("100%")
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
    .padding(16)
  }
}
