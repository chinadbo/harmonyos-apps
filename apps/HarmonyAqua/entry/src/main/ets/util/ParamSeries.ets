import { ChartPoint } from '../model/ChartPoint';
import { ParamLog } from '../model/ParamLog';
import { NumUtil } from './NumUtil';

interface SeriesRange {
  tankType: string;
  tempHi: number;
  phHi: number;
  nitrateHi: number;
}

const SERIES_RANGES: SeriesRange[] = [
  { tankType: "淡水", tempHi: 28, phHi: 8.0, nitrateHi: 20 },
  { tankType: "草缸", tempHi: 26, phHi: 7.2, nitrateHi: 20 },
  { tankType: "海水", tempHi: 27, phHi: 8.4, nitrateHi: 5 },
  { tankType: "虾缸", tempHi: 25, phHi: 7.2, nitrateHi: 10 }
];

export class ParamSeries {
  static build(logs: ParamLog[], key: string): ChartPoint[] {
    const points: ChartPoint[] = [];
    if (!ParamSeries.isSupported(key)) {
      return points;
    }
    const sorted: ParamLog[] = logs.slice();
    sorted.sort((x: ParamLog, y: ParamLog): number => {
      if (x.logDate < y.logDate) {
        return -1;
      }
      if (x.logDate > y.logDate) {
        return 1;
      }
      return 0;
    });

    for (let i = 0; i < sorted.length; i++) {
      const log = sorted[i];
      const value = ParamSeries.valueOf(log, key);
      if (value <= 0) {
        continue;
      }
      const point = new ChartPoint();
      point.label = log.logDate.length >= 10 ? log.logDate.substring(5, 10) : log.logDate;
      point.value = value;
      points.push(point);
    }

    if (points.length > 30) {
      const trimmed: ChartPoint[] = [];
      for (let i = points.length - 30; i < points.length; i++) {
        trimmed.push(points[i]);
      }
      return trimmed;
    }
    return points;
  }

  static warnLine(key: string, tankType: string): number {
    const r = ParamSeries.findRange(tankType);
    if (key === "temperature") {
      return r.tempHi + 1;
    }
    if (key === "ph") {
      return NumUtil.round2(r.phHi + 0.2);
    }
    if (key === "ammonia" || key === "nitrite") {
      return 0.02;
    }
    if (key === "nitrate") {
      return r.nitrateHi;
    }
    if (key === "salinity") {
      return 1.026;
    }
    return 0;
  }

  static dangerLine(key: string, tankType: string): number {
    const r = ParamSeries.findRange(tankType);
    if (key === "temperature") {
      return r.tempHi + 3;
    }
    if (key === "ph") {
      return NumUtil.round2(r.phHi + 0.5);
    }
    if (key === "ammonia" || key === "nitrite") {
      return 0.2;
    }
    if (key === "nitrate") {
      return r.nitrateHi * 2;
    }
    if (key === "salinity") {
      return 1.03;
    }
    return 0;
  }

  static unit(key: string): string {
    if (key === "temperature") {
      return "℃";
    }
    if (key === "ammonia" || key === "nitrite" || key === "nitrate") {
      return "mg/L";
    }
    if (key === "salinity") {
      return "SG";
    }
    return "";
  }

  private static isSupported(key: string): boolean {
    return key === "temperature" || key === "ph" || key === "ammonia" || key === "nitrite" ||
      key === "nitrate" || key === "salinity";
  }

  private static valueOf(log: ParamLog, key: string): number {
    if (key === "temperature") {
      return log.temperature;
    }
    if (key === "ph") {
      return log.ph;
    }
    if (key === "ammonia") {
      return log.ammonia;
    }
    if (key === "nitrite") {
      return log.nitrite;
    }
    if (key === "nitrate") {
      return log.nitrate;
    }
    if (key === "salinity") {
      return log.salinity;
    }
    return 0;
  }

  private static findRange(tankType: string): SeriesRange {
    for (let i = 0; i < SERIES_RANGES.length; i++) {
      if (SERIES_RANGES[i].tankType === tankType) {
        return SERIES_RANGES[i];
      }
    }
    return SERIES_RANGES[0];
  }
}
