import { JudgeInput, JudgeResult, ParamJudge } from '../model/JudgeResult';
import { NumUtil } from './NumUtil';

interface Range {
  lo: number;
  hi: number;
}

interface TankRange {
  tankType: string;
  temperature: Range;
  ph: Range;
  nitrate: Range;
  gh: Range;
  kh: Range;
  salinity: Range;
}

const FALLBACK_RANGE: TankRange = {
  tankType: "淡水",
  temperature: { lo: 22, hi: 28 },
  ph: { lo: 6.5, hi: 8.0 },
  nitrate: { lo: 0, hi: 20 },
  gh: { lo: 4, hi: 12 },
  kh: { lo: 3, hi: 8 },
  salinity: { lo: 1.023, hi: 1.026 }
};

const TANK_RANGES: TankRange[] = [
  FALLBACK_RANGE,
  {
    tankType: "草缸",
    temperature: { lo: 22, hi: 26 },
    ph: { lo: 6.0, hi: 7.2 },
    nitrate: { lo: 5, hi: 20 },
    gh: { lo: 4, hi: 8 },
    kh: { lo: 2, hi: 6 },
    salinity: { lo: 1.023, hi: 1.026 }
  },
  {
    tankType: "海水",
    temperature: { lo: 24, hi: 27 },
    ph: { lo: 7.9, hi: 8.4 },
    nitrate: { lo: 0, hi: 5 },
    gh: { lo: 8, hi: 12 },
    kh: { lo: 7, hi: 12 },
    salinity: { lo: 1.023, hi: 1.026 }
  },
  {
    tankType: "虾缸",
    temperature: { lo: 20, hi: 25 },
    ph: { lo: 6.2, hi: 7.2 },
    nitrate: { lo: 0, hi: 10 },
    gh: { lo: 3, hi: 6 },
    kh: { lo: 1, hi: 3 },
    salinity: { lo: 1.023, hi: 1.026 }
  }
];

export class WaterJudge {
  static judge(input: JudgeInput): JudgeResult {
    const result = new JudgeResult();
    result.tankType = input.tankType;
    const ranges = WaterJudge.findRange(input.tankType);
    const items: ParamJudge[] = [];

    if (input.temperature > 0) {
      items.push(WaterJudge.judgeRange("temperature", "温度", "℃", input.temperature,
        ranges.temperature, WaterJudge.rangeText(ranges.temperature.lo, ranges.temperature.hi, 0, " ℃"), false, input.tankType));
    }
    if (input.ph > 0) {
      items.push(WaterJudge.judgeRange("ph", "pH", "", input.ph,
        ranges.ph, WaterJudge.rangeText(ranges.ph.lo, ranges.ph.hi, 1, ""), false, input.tankType));
    }
    if (input.ammonia !== 0) {
      items.push(WaterJudge.judgeToxin("ammonia", "氨氮", input.ammonia));
    }
    if (input.nitrite !== 0) {
      items.push(WaterJudge.judgeToxin("nitrite", "亚硝酸盐", input.nitrite));
    }
    if (input.nitrate !== 0) {
      items.push(WaterJudge.judgeRange("nitrate", "硝酸盐", "mg/L", input.nitrate,
        ranges.nitrate, WaterJudge.rangeText(ranges.nitrate.lo, ranges.nitrate.hi, 0, ""), true, input.tankType));
    }
    if (input.gh !== 0) {
      items.push(WaterJudge.judgeRange("gh", "GH", "dGH", input.gh,
        ranges.gh, WaterJudge.rangeText(ranges.gh.lo, ranges.gh.hi, 0, ""), false, input.tankType));
    }
    if (input.kh !== 0) {
      items.push(WaterJudge.judgeRange("kh", "KH", "dKH", input.kh,
        ranges.kh, WaterJudge.rangeText(ranges.kh.lo, ranges.kh.hi, 0, ""), false, input.tankType));
    }
    if (input.tankType === "海水" && input.salinity > 0) {
      items.push(WaterJudge.judgeRange("salinity", "盐度", "SG", input.salinity,
        ranges.salinity, WaterJudge.rangeText(ranges.salinity.lo, ranges.salinity.hi, 3, ""), false, input.tankType));
    }

    let warnCount = 0;
    let dangerCount = 0;
    const risks: string[] = [];
    for (let i = 0; i < items.length; i++) {
      const it = items[i];
      if (it.level === 1) {
        warnCount++;
      } else if (it.level === 2) {
        dangerCount++;
        const unitPart = it.unit !== "" ? " " + it.unit : "";
        risks.push(it.label + " " + NumUtil.fmt(it.value, 2) + unitPart + " 超出安全区间 " + it.rangeText);
      }
    }

    const score = Math.max(0, 100 - 12 * warnCount - 30 * dangerCount);
    let summary = "";
    if (score >= 85) {
      summary = "水质良好，保持当前维护节奏";
    } else if (score >= 60) {
      summary = "水质一般，有 " + (warnCount + dangerCount) + " 项需处理";
    } else {
      summary = "水质告警，建议立即换水并停食";
    }

    result.score = score;
    result.items = items;
    result.risks = risks;
    result.summary = summary;
    return result;
  }

  private static findRange(tankType: string): TankRange {
    for (let i = 0; i < TANK_RANGES.length; i++) {
      if (TANK_RANGES[i].tankType === tankType) {
        return TANK_RANGES[i];
      }
    }
    return FALLBACK_RANGE;
  }

  private static rangeText(lo: number, hi: number, digits: number, suffix: string): string {
    return lo.toFixed(digits) + "–" + hi.toFixed(digits) + suffix;
  }

  private static rangeLevel(value: number, lo: number, hi: number): number {
    if (value >= lo && value <= hi) {
      return 0;
    }
    if (value < lo) {
      const gap = lo > 0 ? (lo - value) / lo : 1;
      return gap <= 0.1 ? 1 : 2;
    }
    const gap = hi > 0 ? (value - hi) / hi : 1;
    return gap <= 0.1 ? 1 : 2;
  }

  private static judgeToxin(key: string, label: string, value: number): ParamJudge {
    const item = new ParamJudge();
    item.key = key;
    item.label = label;
    item.value = value;
    item.unit = "mg/L";
    item.rangeText = "≤0.02";
    if (value <= 0.02) {
      item.level = 0;
      item.advice = "";
    } else if (value <= 0.2) {
      item.level = 1;
      item.advice = "换水 20% 并加强曝气，48 小时内复测";
    } else {
      item.level = 2;
      item.advice = "立即换水 30%～50%，停食 48 小时，加硝化菌";
    }
    return item;
  }

  private static judgeRange(key: string, label: string, unit: string, value: number, range: Range,
    rangeText: string, isNitrate: boolean, tankType: string): ParamJudge {
    const item = new ParamJudge();
    item.key = key;
    item.label = label;
    item.value = value;
    item.unit = unit;
    item.rangeText = rangeText;
    item.level = 0;
    item.advice = "";

    if (isNitrate) {
      if (tankType === "草缸" && value < range.lo) {
        item.level = 1;
        item.advice = "补加液肥/硝态氮，水草需氮";
      } else if (value > range.hi) {
        if (value <= range.hi * 2) {
          item.level = 1;
        } else {
          item.level = 2;
        }
        item.advice = "换水 30%，增加水草或减少投喂";
      }
      return item;
    }

    const lv = WaterJudge.rangeLevel(value, range.lo, range.hi);
    item.level = lv;
    if (lv > 0) {
      const high = value > range.hi;
      item.advice = WaterJudge.adviceFor(key, high);
    }
    return item;
  }

  private static adviceFor(key: string, high: boolean): string {
    if (key === "temperature") {
      return high ? "加强通风或开风扇，避免阳光直射" : "检查加热棒设定与水温计";
    }
    if (key === "ph") {
      return high ? "淡水可加榄仁叶/沉木；海水检查 KH 与底砂" : "草缸检查 CO2 是否过量；海水检查 KH 与滤材";
    }
    if (key === "gh") {
      return high ? "兑 RO 水降低硬度" : "加化硬盐或珊瑚骨提升硬度";
    }
    if (key === "kh") {
      return high ? "部分换 RO 水稀释" : "补加小苏打/珊瑚骨提升 KH";
    }
    if (key === "salinity") {
      return high ? "补加淡水稀释，避免骤变" : "补加海盐或浓盐水，小量多次调整";
    }
    return "";
  }
}
