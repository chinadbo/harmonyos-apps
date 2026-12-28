import { Issue } from '../model/Issue';
import { Part } from '../model/Part';
import { Rig } from '../model/Rig';
import { FORM_FACTORS, REQUIRED_CATEGORIES } from '../data/Options';
import { PriceUtil } from './PriceUtil';

export class Compat {
  private static firstOf(parts: Part[], category: string): Part | null {
    for (let i: number = 0; i < parts.length; i++) {
      if (parts[i].category === category) {
        return parts[i];
      }
    }
    return null;
  }

  private static hasCategory(parts: Part[], category: string): boolean {
    for (let i: number = 0; i < parts.length; i++) {
      if (parts[i].category === category) {
        return true;
      }
    }
    return false;
  }

  private static indexOfStr(arr: string[], v: string): number {
    for (let i: number = 0; i < arr.length; i++) {
      if (arr[i] === v) {
        return i;
      }
    }
    return -1;
  }

  static check(rig: Rig, parts: Part[]): Issue[] {
    const issues: Issue[] = [];
    const cpu: Part | null = Compat.firstOf(parts, "CPU");
    const mb: Part | null = Compat.firstOf(parts, "主板");
    const mem: Part | null = Compat.firstOf(parts, "内存");
    const psu: Part | null = Compat.firstOf(parts, "电源");
    const pcCase: Part | null = Compat.firstOf(parts, "机箱");

    if (cpu !== null && mb !== null && cpu.socket.length > 0 && mb.socket.length > 0 && cpu.socket !== mb.socket) {
      const it: Issue = new Issue();
      it.level = "error";
      it.code = "R1";
      it.title = "CPU 与主板插槽不匹配";
      it.detail = `CPU 插槽为 ${cpu.socket}，主板插槽为 ${mb.socket}`;
      issues.push(it);
    }

    if (mem !== null && mb !== null && mem.memGen.length > 0 && mb.memGen.length > 0 && mem.memGen !== mb.memGen) {
      const it: Issue = new Issue();
      it.level = "error";
      it.code = "R2";
      it.title = "内存代际与主板不匹配";
      it.detail = `内存为 ${mem.memGen}，主板支持 ${mb.memGen}`;
      issues.push(it);
    }

    if (mb !== null && pcCase !== null && mb.formFactor.length > 0 && pcCase.formFactor.length > 0) {
      const mbIdx: number = Compat.indexOfStr(FORM_FACTORS, mb.formFactor);
      const caseIdx: number = Compat.indexOfStr(FORM_FACTORS, pcCase.formFactor);
      if (mbIdx >= 0 && caseIdx >= 0 && mbIdx > caseIdx) {
        const it: Issue = new Issue();
        it.level = "error";
        it.code = "R3";
        it.title = "主板板型超出机箱支持范围";
        it.detail = `主板板型为 ${mb.formFactor}，机箱最大支持 ${pcCase.formFactor}`;
        issues.push(it);
      }
    }

    if (psu !== null && psu.watt > 0) {
      const tdp: number = PriceUtil.totalTdp(parts);
      if (psu.watt < tdp) {
        const it: Issue = new Issue();
        it.level = "error";
        it.code = "R4";
        it.title = "电源额定功率不足";
        it.detail = `整机估算功耗 ${tdp}W，电源额定功率仅 ${psu.watt}W`;
        issues.push(it);
      } else if (psu.watt < tdp * 1.3) {
        const it: Issue = new Issue();
        it.level = "warn";
        it.code = "R4";
        it.title = "电源余量偏小";
        it.detail = `整机估算功耗 ${tdp}W，电源额定 ${psu.watt}W，建议留 1.3 倍以上余量`;
        issues.push(it);
      }
    }

    const missing: string[] = [];
    for (let i: number = 0; i < REQUIRED_CATEGORIES.length; i++) {
      const cat: string = REQUIRED_CATEGORIES[i];
      if (!Compat.hasCategory(parts, cat)) {
        missing.push(cat);
      }
    }
    if (missing.length > 0) {
      let detail: string = "缺少：";
      for (let i: number = 0; i < missing.length; i++) {
        if (i > 0) {
          detail += "、";
        }
        detail += missing[i];
      }
      const it: Issue = new Issue();
      it.level = "warn";
      it.code = "R5";
      it.title = "缺少关键部件";
      it.detail = detail;
      issues.push(it);
    }

    const totalPrice: number = PriceUtil.totalPrice(parts);
    if (rig.budget > 0 && totalPrice > rig.budget) {
      const it: Issue = new Issue();
      it.level = "warn";
      it.code = "R6";
      it.title = "超出预算";
      it.detail = `合计 ${PriceUtil.fmtYuan(totalPrice)}，预算 ${PriceUtil.fmtYuan(rig.budget)}`;
      issues.push(it);
    }

    if ((rig.purpose === "游戏" || rig.purpose === "剪辑") && !Compat.hasCategory(parts, "显卡")) {
      const it: Issue = new Issue();
      it.level = "warn";
      it.code = "R7";
      it.title = "用途需要独立显卡";
      it.detail = `当前用途为 ${rig.purpose}，未添加显卡；若使用核显请确认 CPU 支持`;
      issues.push(it);
    }

    return issues;
  }

  static countErrors(issues: Issue[]): number {
    let n: number = 0;
    for (let i: number = 0; i < issues.length; i++) {
      if (issues[i].level === "error") {
        n++;
      }
    }
    return n;
  }

  static countWarns(issues: Issue[]): number {
    let n: number = 0;
    for (let i: number = 0; i < issues.length; i++) {
      if (issues[i].level === "warn") {
        n++;
      }
    }
    return n;
  }

  static score(issues: Issue[]): number {
    const s: number = 100 - 25 * Compat.countErrors(issues) - 8 * Compat.countWarns(issues);
    if (s < 0) {
      return 0;
    }
    return s;
  }

  static verdict(score: number): string {
    if (score >= 90) {
      return "可下单";
    }
    if (score >= 70) {
      return "有隐患";
    }
    return "不建议下单";
  }
}
