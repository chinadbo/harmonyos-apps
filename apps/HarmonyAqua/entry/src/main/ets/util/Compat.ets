import { SpeciesItem } from '../data/Species';
import { CompatPair, CompatResult } from '../model/CompatResult';
import { NumUtil } from './NumUtil';

export class Compat {
  static checkCompat(list: SpeciesItem[]): CompatResult {
    const result = new CompatResult();
    if (list.length === 0) {
      result.level = 0;
      result.title = "尚未选择物种";
      result.reasons = ["请选择 2 个以上物种开始检查"];
      result.minTankL = 0;
      result.pairs = [];
      return result;
    }
    if (list.length === 1) {
      result.level = 0;
      result.title = "仅选择了一个物种，可单独饲养";
      result.reasons = [];
      result.minTankL = list[0].minTankL;
      result.pairs = [];
      return result;
    }

    let maxLevel = 0;
    const pairs: CompatPair[] = [];
    for (let i = 0; i < list.length; i++) {
      for (let j = i + 1; j < list.length; j++) {
        const pair = Compat.pairLevel(list[i], list[j]);
        pairs.push(pair);
        if (pair.level > maxLevel) {
          maxLevel = pair.level;
        }
      }
    }

    const reasons: string[] = [];
    for (let i = 0; i < pairs.length; i++) {
      const reason = pairs[i].reason;
      if (reason === "") {
        continue;
      }
      let exists = false;
      for (let k = 0; k < reasons.length; k++) {
        if (reasons[k] === reason) {
          exists = true;
          break;
        }
      }
      if (!exists) {
        reasons.push(reason);
      }
    }

    let sum = 0;
    for (let i = 0; i < list.length; i++) {
      sum += list[i].minTankL;
    }
    const minTankL = Math.ceil(sum * 0.8 / 10) * 10;

    result.level = maxLevel;
    result.pairs = pairs;
    result.reasons = reasons;
    result.minTankL = minTankL;
    if (maxLevel === 0) {
      result.title = "可混养";
    } else if (maxLevel === 1) {
      result.title = "需注意";
    } else {
      result.title = "不建议混养";
    }
    return result;
  }

  private static pairLevel(a: SpeciesItem, b: SpeciesItem): CompatPair {
    const pair = new CompatPair();
    pair.a = a.name;
    pair.b = b.name;
    pair.level = 0;
    pair.reason = "";

    if (a.waterType !== b.waterType) {
      pair.level = 2;
      pair.reason = "「" + a.name + "」与「" + b.name + "」水质类型不同（" + a.waterType + " / " + b.waterType + "），不可共存";
    }

    const tHi = Math.min(a.tempMax, b.tempMax);
    const tLo = Math.max(a.tempMin, b.tempMin);
    if (tHi < tLo) {
      if (pair.level < 2) {
        pair.level = 2;
        pair.reason = "温度需求无交集（" + NumUtil.fmt(a.tempMin, 1) + "–" + NumUtil.fmt(a.tempMax, 1) + "℃ vs " +
          NumUtil.fmt(b.tempMin, 1) + "–" + NumUtil.fmt(b.tempMax, 1) + "℃）";
      }
    } else if (tHi - tLo < 2) {
      if (pair.level < 1) {
        pair.level = 1;
        pair.reason = "温度交集仅 " + NumUtil.fmt(NumUtil.round2(tHi - tLo), 2) + "℃，需精细控温";
      }
    }

    const pHi = Math.min(a.phMax, b.phMax);
    const pLo = Math.max(a.phMin, b.phMin);
    if (pHi < pLo) {
      if (pair.level < 2) {
        pair.level = 2;
        pair.reason = "pH 需求无交集（" + a.phMin.toFixed(1) + "–" + a.phMax.toFixed(1) + " vs " +
          b.phMin.toFixed(1) + "–" + b.phMax.toFixed(1) + "）";
      }
    } else if (pHi - pLo < 0.4) {
      if (pair.level < 1) {
        pair.level = 1;
        pair.reason = "pH 交集仅 " + NumUtil.fmt(NumUtil.round2(pHi - pLo), 2) + "，需稳定水质";
      }
    }

    const aPredates = a.temper === 3 && b.adultCm < 5;
    const bPredates = b.temper === 3 && a.adultCm < 5;
    if (aPredates || bPredates) {
      if (pair.level < 2) {
        pair.level = 2;
        if (aPredates) {
          pair.reason = "「" + a.name + "」会捕食「" + b.name + "」";
        } else {
          pair.reason = "「" + b.name + "」会捕食「" + a.name + "」";
        }
      }
    }
    if (a.temper === 3 && b.temper === 3) {
      if (pair.level < 1) {
        pair.level = 1;
        pair.reason = "两者均为掠食性，需大缸与隔离空间";
      }
    }

    const bigCm = Math.max(a.adultCm, b.adultCm);
    const smallCm = Math.max(1, Math.min(a.adultCm, b.adultCm));
    if (bigCm / smallCm >= 3) {
      if (pair.level < 1) {
        pair.level = 1;
        pair.reason = "体型差距大（" + NumUtil.fmt(a.adultCm, 1) + "cm vs " + NumUtil.fmt(b.adultCm, 1) + "cm），小鱼易受压迫";
      }
    }

    if (a.temper === 2 && b.temper === 2) {
      if (pair.level < 1) {
        pair.level = 1;
        pair.reason = "两者均有领地性，需足够躲避物与领地";
      }
    }
    return pair;
  }
}
