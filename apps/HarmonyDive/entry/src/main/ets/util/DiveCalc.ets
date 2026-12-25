import { DateUtil } from './DateUtil';
import { NDL_TABLE } from '../data/NdlTable';

export class DiveCalc {
  static ata(depthM: number): number {
    return Math.round((depthM / 10 + 1) * 10) / 10;
  }

  static gasUsedL(startBar: number, endBar: number, tankL: number): number {
    const used = Math.max(0, startBar - endBar) * tankL;
    return Math.round(used * 10) / 10;
  }

  static sac(startBar: number, endBar: number, tankL: number, depthM: number, durationMin: number): number {
    const a = DiveCalc.ata(depthM);
    if (durationMin <= 0 || a <= 0) {
      return 0;
    }
    const used = DiveCalc.gasUsedL(startBar, endBar, tankL);
    return Math.round((used / (a * durationMin)) * 10) / 10;
  }

  static gasEfficiency(sacVal: number): string {
    if (sacVal <= 0) {
      return '—';
    }
    if (sacVal <= 12) {
      return '极佳';
    }
    if (sacVal <= 16) {
      return '良好';
    }
    if (sacVal <= 20) {
      return '一般';
    }
    return '偏高';
  }

  static ndlFor(depthM: number): number {
    let foundIdx: number = -1;
    for (let i = 0; i < NDL_TABLE.length; i++) {
      if (NDL_TABLE[i].depth >= depthM) {
        if (foundIdx < 0 || NDL_TABLE[i].depth < NDL_TABLE[foundIdx].depth) {
          foundIdx = i;
        }
      }
    }
    return foundIdx < 0 ? -1 : NDL_TABLE[foundIdx].minutes;
  }

  static ndlStatus(depthM: number, durationMin: number): string {
    const ndl = DiveCalc.ndlFor(depthM);
    if (ndl < 0) {
      return '超表';
    }
    if (durationMin > ndl) {
      return '超限';
    }
    if (durationMin > ndl * 0.8) {
      return '接近极限';
    }
    return '安全';
  }

  static safetyStop(depthM: number): string {
    if (depthM >= 12) {
      return '5m / 3min 安全停留';
    }
    if (depthM >= 10) {
      return '建议 3min 安全停留';
    }
    return '无需强制停留';
  }

  static serviceDaysLeft(lastService: string, intervalMonths: number): number {
    if (intervalMonths <= 0) {
      return 9999;
    }
    if (lastService === '') {
      return 0;
    }
    return DateUtil.daysBetween(DateUtil.todayStr(), DateUtil.addMonths(lastService, intervalMonths));
  }

  static serviceLabel(daysLeft: number): string {
    if (daysLeft >= 30) {
      return '正常';
    }
    if (daysLeft >= 0) {
      return '即将到期';
    }
    return '已超期';
  }

  static suitFor(tempC: number): string {
    if (tempC < 10) {
      return '干衣 / 7mm+';
    }
    if (tempC < 18) {
      return '5mm';
    }
    if (tempC < 24) {
      return '3mm';
    }
    return '1-2mm 或短款';
  }
}
