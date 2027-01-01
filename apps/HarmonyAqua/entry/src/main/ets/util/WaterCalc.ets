import { ChangeResult } from '../model/ChangeResult';
import { NumUtil } from './NumUtil';

export class WaterCalc {
  static waterChange(capacityL: number, pct: number, targetTemp: number, newTemp: number, tankType: string): ChangeResult {
    const result = new ChangeResult();
    result.capacityL = capacityL;
    result.pct = pct;
    result.targetTemp = targetTemp;

    const invalid = pct <= 0 || capacityL <= 0;
    let waterL = NumUtil.round2(capacityL * pct / 100);
    if (invalid) {
      waterL = 0;
    }
    result.waterL = waterL;

    if (tankType === "海水") {
      result.saltG = Math.round(waterL * 35);
      result.warnings.push("新水需先化盐至 1.025，温度与缸水一致再入缸");
    } else {
      result.saltG = 0;
    }

    if (Math.abs(newTemp - targetTemp) > 2) {
      result.warnings.push("新水与缸水温差 " + NumUtil.fmt(Math.abs(newTemp - targetTemp), 1) + "℃，超过 2℃，请先调温");
    }
    if (pct > 50) {
      result.warnings.push("单次换水超过 50%，建议分两次进行");
    }
    if (invalid) {
      result.warnings.push("请填写有效的缸容与换水比例");
    }
    return result;
  }

  static sgToPpt(sg: number): number {
    if (sg <= 1) {
      return 0;
    }
    return Math.round((sg - 1) * 1300 * 10) / 10;
  }

  static pptToSalt(saltPpt: number, waterL: number): number {
    return Math.round(saltPpt * waterL);
  }

  static dilutionPct(current: number, target: number): number {
    if (current <= 0 || target <= 0 || current <= target) {
      return 0;
    }
    let pct = (1 - target / current) * 100;
    if (pct > 90) {
      pct = 90;
    }
    return NumUtil.round1(pct);
  }

  static mixTemp(v1: number, t1: number, v2: number, t2: number): number {
    if (v1 + v2 <= 0) {
      return 0;
    }
    return NumUtil.round1((v1 * t1 + v2 * t2) / (v1 + v2));
  }

  static needVolumeForTemp(vTank: number, tTank: number, tNew: number, tTarget: number): number {
    if (vTank <= 0) {
      return 0;
    }
    const denom = tTank - tNew;
    if (denom === 0) {
      return 0;
    }
    const num = tTank - tTarget;
    if ((num > 0 && denom < 0) || (num < 0 && denom > 0)) {
      return 0;
    }
    const vOut = NumUtil.round1(vTank * num / denom);
    return vOut < 0 ? 0 : vOut;
  }
}
