import {
  ServiceSpan,
  SeveranceReq,
  SeveranceResult,
  OvertimeReq,
  OvertimeResult,
  AnnualReq,
  AnnualResult
} from '../model/CalcResult';
import { leaveCoefficient, needsNoticePay } from '../data/Options';
import { DateUtil } from './DateUtil';
import { NumUtil } from './NumUtil';

export class LaborCalc {
  static splitService(start: string, end: string): ServiceSpan {
    const s = DateUtil.parseDate(start);
    const e = DateUtil.parseDate(end);
    if (s === null || e === null || e.getTime() < s.getTime()) {
      const empty: ServiceSpan = {
        years: 0,
        months: 0,
        days: 0,
        totalMonths: 0,
        payMonths: 0,
        text: "—"
      };
      return empty;
    }
    let a = new Date(s.getTime());
    let years = 0;
    while (true) {
      const t = new Date(a.getFullYear() + 1, a.getMonth(), a.getDate());
      if (t.getTime() <= e.getTime()) {
        years++;
        a = t;
      } else {
        break;
      }
    }
    let months = 0;
    while (true) {
      let t = new Date(a.getFullYear(), a.getMonth() + 1, a.getDate());
      if (t.getMonth() !== (a.getMonth() + 1) % 12) {
        t = new Date(a.getFullYear(), a.getMonth() + 2, 0);
      }
      if (t.getTime() <= e.getTime()) {
        months++;
        a = t;
      } else {
        break;
      }
    }
    const days = Math.floor((e.getTime() - a.getTime()) / 86400000);
    const totalMonths = years * 12 + months;
    const payMonths = years + (months >= 6 ? 1 : (months > 0 ? 0.5 : (days > 0 ? 0.5 : 0)));
    let text = "";
    if (years > 0) {
      text += years + "年";
    }
    if (months > 0) {
      text += months + "个月";
    }
    if (text === "") {
      text = "不足1个月";
    }
    if (days > 0) {
      text += days + "天";
    }
    const span: ServiceSpan = {
      years: years,
      months: months,
      days: days,
      totalMonths: totalMonths,
      payMonths: payMonths,
      text: text
    };
    return span;
  }

  static calcSeverance(req: SeveranceReq): SeveranceResult {
    const span = LaborCalc.splitService(req.start, req.end);
    const coef = leaveCoefficient(req.leaveType);
    const monthly = req.monthlySalary > 0 ? req.monthlySalary : 0;
    let base = monthly;
    let capped = false;
    let capYears = false;
    if (req.avgCityWage > 0 && monthly > req.avgCityWage * 3) {
      base = req.avgCityWage * 3;
      capped = true;
    }
    let months = span.payMonths;
    if (capped && months > 12) {
      months = 12;
      capYears = true;
    }
    const amount = NumUtil.round2(base * months * coef);
    const notice = (needsNoticePay(req.leaveType) && coef === 1) ? NumUtil.round2(monthly) : 0;
    const total = NumUtil.round2(amount + notice);
    const taxFree = req.avgCityWage > 0 ? total <= req.avgCityWage * 12 * 3 : false;

    const lines: string[] = [];
    lines.push("工作年限：" + span.text + "（折算 " + span.payMonths + " 个月）");
    if (capped) {
      lines.push("计发基数：" + NumUtil.yuan(base) + " 元/月（月均 " + NumUtil.yuan(monthly) +
        " 超过社平 3 倍 " + NumUtil.yuan(req.avgCityWage * 3) + "，按 3 倍封顶）");
    } else {
      lines.push("计发基数：" + NumUtil.yuan(base) + " 元/月");
    }
    if (capYears) {
      lines.push("补偿月数：" + months + " 个月（受 12 年封顶）");
    } else {
      lines.push("补偿月数：" + months + " 个月");
    }
    lines.push("补偿系数：" + coef + " 倍（" + req.leaveType + "）");
    lines.push("经济补偿：" + NumUtil.yuan(base) + " × " + months + " × " + coef + " = " + NumUtil.yuan(amount) + " 元");
    if (notice > 0) {
      lines.push("代通知金：1 个月工资 = " + NumUtil.yuan(notice) + " 元（未提前 30 日通知）");
    }
    lines.push("合计：" + NumUtil.yuan(total) + " 元");
    if (taxFree) {
      lines.push("个税：合计不超过当地上年职工年平均工资 3 倍，免征");
    } else {
      lines.push("个税：可能超出免征额（当地上年职工年平均工资 3 倍），超出部分按财税规定单独计税");
    }

    const warnings: string[] = [];
    if (coef === 0) {
      warnings.push("员工主动辞职通常无经济补偿（用人单位存在法定过错时除外）");
    }
    if (capped) {
      warnings.push("已触发三倍社平工资封顶，计发基数上限为 " + NumUtil.yuan(req.avgCityWage * 3));
    }
    if (capYears) {
      warnings.push("已触发 12 年年限封顶");
    }
    if (req.avgCityWage <= 0) {
      warnings.push("未填写当地社平工资，无法判断三倍封顶与个税免征");
    }
    if (span.totalMonths <= 0) {
      warnings.push("入离职日期无效或顺序错误，请检查日期");
    }
    if (monthly <= 0) {
      warnings.push("月均工资为 0，请填写离职前 12 个月平均工资");
    }
    if (req.leaveType === "违法解除") {
      warnings.push("违法解除可主张 2N 赔偿金；若已支付 2N，不再另付 N");
    }

    const result: SeveranceResult = {
      span: span,
      coefficient: coef,
      baseSalary: base,
      capped: capped,
      capYears: capYears,
      payMonths: months,
      amount: amount,
      noticePay: notice,
      total: total,
      taxFree: taxFree,
      lines: lines,
      warnings: warnings
    };
    return result;
  }

  static calcOvertime(req: OvertimeReq): OvertimeResult {
    const monthly = req.monthlySalary > 0 ? req.monthlySalary : 0;
    const dayWage = NumUtil.round2(monthly / 21.75);
    const hourly = NumUtil.round2(dayWage / 8);
    const weekdayPay = NumUtil.round2(hourly * 1.5 * req.weekdayHours);
    const restdayPay = NumUtil.round2(hourly * 2 * req.restdayHours);
    const holidayPay = NumUtil.round2(hourly * 3 * req.holidayHours);
    const total = NumUtil.round2(weekdayPay + restdayPay + holidayPay);

    const lines: string[] = [];
    lines.push("月计薪天数：21.75 天（(365-104)/12）");
    lines.push("日工资：" + NumUtil.yuan(monthly) + " ÷ 21.75 = " + NumUtil.yuan(dayWage) + " 元");
    lines.push("小时工资：" + NumUtil.yuan(dayWage) + " ÷ 8 = " + NumUtil.yuan(hourly) + " 元");
    lines.push("工作日延时：" + NumUtil.yuan(hourly) + " × 1.5 × " + req.weekdayHours +
      " 小时 = " + NumUtil.yuan(weekdayPay) + " 元");
    lines.push("休息日加班：" + NumUtil.yuan(hourly) + " × 2 × " + req.restdayHours +
      " 小时 = " + NumUtil.yuan(restdayPay) + " 元");
    lines.push("法定节假日：" + NumUtil.yuan(hourly) + " × 3 × " + req.holidayHours +
      " 小时 = " + NumUtil.yuan(holidayPay) + " 元");
    lines.push("合计：" + NumUtil.yuan(total) + " 元");

    const result: OvertimeResult = {
      dayWage: dayWage,
      hourlyWage: hourly,
      weekdayPay: weekdayPay,
      restdayPay: restdayPay,
      holidayPay: holidayPay,
      total: total,
      lines: lines
    };
    return result;
  }

  static calcAnnual(req: AnnualReq): AnnualResult {
    const workYears = req.workYears > 0 ? req.workYears : 0;
    const monthly = req.monthlySalary > 0 ? req.monthlySalary : 0;
    const entitled = workYears < 1 ? 0 : (workYears < 10 ? 5 : (workYears < 20 ? 10 : 15));
    let prorated = entitled > 0 ? Math.floor(entitled / 365 * req.daysWorkedThisYear) : 0;
    if (prorated < 0) {
      prorated = 0;
    }
    if (prorated > entitled) {
      prorated = entitled;
    }
    let payable = req.unusedDays > prorated ? prorated : req.unusedDays;
    if (payable < 0) {
      payable = 0;
    }
    const dayWage = NumUtil.round2(monthly / 21.75);
    const amount300 = NumUtil.round2(dayWage * payable * 3);
    const extra200 = NumUtil.round2(dayWage * payable * 2);

    const lines: string[] = [];
    lines.push("累计工龄 " + workYears + " 年 → 全年应享 " + entitled + " 天");
    lines.push("本年已过 " + req.daysWorkedThisYear + " 天 → 折算应享 " + prorated + " 天（不足 1 整天不计）");
    lines.push("未休天数：" + payable + " 天");
    lines.push("日工资：" + NumUtil.yuan(monthly) + " ÷ 21.75 = " + NumUtil.yuan(dayWage) + " 元");
    lines.push("未休年假工资：" + NumUtil.yuan(dayWage) + " × " + payable + " × 300% = " +
      NumUtil.yuan(amount300) + " 元");
    lines.push("其中正常工资已发，单位应另付 200% = " + NumUtil.yuan(extra200) + " 元");

    const warnings: string[] = [];
    if (workYears < 1) {
      warnings.push("累计工作不满 1 年不享受带薪年休假（需连续工作满 12 个月）");
    }
    if (req.unusedDays > prorated) {
      warnings.push("未休天数超过折算应享天数，已按应享天数上限计算");
    }
    if (req.daysWorkedThisYear > 366) {
      warnings.push("本年已过天数异常，请检查");
    }
    if (monthly <= 0) {
      warnings.push("月工资为 0，请填写");
    }

    const result: AnnualResult = {
      entitledDays: entitled,
      proratedDays: prorated,
      payableDays: payable,
      dayWage: dayWage,
      amount300: amount300,
      extra200: extra200,
      lines: lines,
      warnings: warnings
    };
    return result;
  }

  static conclusion(res: SeveranceResult): string {
    if (res.coefficient === 0) {
      return "该情形通常无经济补偿";
    }
    const prefix = res.capped ? "已封顶，" : "";
    return prefix + "预计可主张 " + NumUtil.yuan(res.total) + " 元（N=" + res.coefficient +
      "，" + res.payMonths + " 个月）";
  }
}
