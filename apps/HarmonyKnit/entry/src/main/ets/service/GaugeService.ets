import { Project } from "../model/Project";

export interface GaugeSummary {
  widthCm: number;
  remainRows: number;
  remainLenCm: number;
  percent: number;
  estGram: number;
}

export class GaugeService {
  static widthCm(castOn: number, gaugeStitches: number): number {
    if (gaugeStitches <= 0) {
      return 0;
    }
    const x: number = castOn / gaugeStitches * 10;
    return Math.round(x * 10) / 10;
  }

  static remainingLengthCm(remainRows: number, gaugeRows: number): number {
    if (gaugeRows <= 0) {
      return 0;
    }
    const x: number = remainRows / gaugeRows * 10;
    return Math.round(x * 10) / 10;
  }

  static progressPercent(current: number, target: number): number {
    if (target <= 0) {
      return 0;
    }
    return Math.min(100, Math.max(0, Math.round(current / target * 100)));
  }

  static estimateYarnUse(p: Project): number {
    if (p.castOn <= 0 || p.currentRows <= 0) {
      return 0;
    }
    return Math.round(p.castOn * p.currentRows / 1000 * 0.6 * 10) / 10;
  }

  static summary(p: Project): GaugeSummary {
    const remainRows: number = p.targetRows > 0 ? Math.max(0, p.targetRows - p.currentRows) : 0;
    const s: GaugeSummary = {
      widthCm: GaugeService.widthCm(p.castOn, p.gaugeStitches),
      remainRows: remainRows,
      remainLenCm: GaugeService.remainingLengthCm(remainRows, p.gaugeRows),
      percent: GaugeService.progressPercent(p.currentRows, p.targetRows),
      estGram: GaugeService.estimateYarnUse(p)
    };
    return s;
  }
}
