import { BpService } from './BpService';
import { SugarService } from './SugarService';
import { WeightService } from './WeightService';
import { BpGrader, BP_LEVELS, BpLevel } from './BpGrader';
import { BpRecord } from '../model/BpRecord';
import { SugarRecord, isSugarInRange } from '../model/SugarRecord';
import { WeightRecord, kgToDisplay } from '../model/WeightRecord';
import { DateUtil } from '../common/DateUtil';

export enum TrendType {
  BP = 0,
  SUGAR = 1,
  WEIGHT = 2
}

export interface TrendSeries {
  labels: string[];
  series1: number[];
  series2: number[];
  unit: string;
  name1: string;
  name2: string;
}

export interface TrendStats {
  count: number;
  avg1: number;
  avg2: number;
  min1: number;
  max1: number;
  min2: number;
  max2: number;
  controlRate: number;
  hasControl: boolean;
  hasSecond: boolean;
}

export interface TrendData {
  series: TrendSeries;
  stats: TrendStats;
}

export interface TodayCounts {
  bp: number;
  sugar: number;
  weight: number;
  total: number;
}

export interface LevelDistribution {
  level: BpLevel;
  label: string;
  color: string;
  count: number;
}

const DAY_MS: number = 24 * 60 * 60 * 1000;

/** Aggregation queries for trend charts and statistics. */
export class TrendService {
  static async getTrend(type: number, days: number, weightUnit: string): Promise<TrendData> {
    try {
      const start: number = DateUtil.daysAgoStart(days);
      if (type === TrendType.BP) {
        return await TrendService.buildBpTrend(start);
      }
      if (type === TrendType.SUGAR) {
        return await TrendService.buildSugarTrend(start);
      }
      return await TrendService.buildWeightTrend(start, weightUnit);
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] getTrend failed: ${e.message}`);
      return TrendService.emptyTrend(type);
    }
  }

  private static async buildBpTrend(start: number): Promise<TrendData> {
    try {
      const records: BpRecord[] = await BpService.listSince(start);
      const labels: string[] = [];
      const series1: number[] = [];
      const series2: number[] = [];
      let controlled: number = 0;
      for (let i = 0; i < records.length; i++) {
        const r: BpRecord = records[i];
        labels.push(DateUtil.shortLabel(r.measureTime));
        series1.push(r.systolic);
        series2.push(r.diastolic);
        if (BpGrader.isControlled(r.systolic, r.diastolic)) {
          controlled++;
        }
      }
      const stats: TrendStats = TrendService.computeStats(series1, series2, true);
      stats.hasControl = true;
      stats.controlRate = records.length > 0 ? Math.round(controlled * 100 / records.length) : 0;
      const series: TrendSeries = {
        labels: labels,
        series1: series1,
        series2: series2,
        unit: 'mmHg',
        name1: '收缩压',
        name2: '舒张压'
      };
      const data: TrendData = { series: series, stats: stats };
      return data;
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] buildBpTrend failed: ${e.message}`);
      throw e;
    }
  }

  private static async buildSugarTrend(start: number): Promise<TrendData> {
    try {
      const records: SugarRecord[] = await SugarService.listSince(start);
      const labels: string[] = [];
      const series1: number[] = [];
      let inRange: number = 0;
      for (let i = 0; i < records.length; i++) {
        const r: SugarRecord = records[i];
        labels.push(DateUtil.shortLabel(r.measureTime));
        series1.push(Math.round(r.value * 10) / 10);
        if (isSugarInRange(r.value, r.phase)) {
          inRange++;
        }
      }
      const empty: number[] = [];
      const stats: TrendStats = TrendService.computeStats(series1, empty, false);
      stats.hasControl = true;
      stats.controlRate = records.length > 0 ? Math.round(inRange * 100 / records.length) : 0;
      const series: TrendSeries = {
        labels: labels,
        series1: series1,
        series2: empty,
        unit: 'mmol/L',
        name1: '血糖',
        name2: ''
      };
      const data: TrendData = { series: series, stats: stats };
      return data;
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] buildSugarTrend failed: ${e.message}`);
      throw e;
    }
  }

  private static async buildWeightTrend(start: number, weightUnit: string): Promise<TrendData> {
    try {
      const records: WeightRecord[] = await WeightService.listSince(start);
      const labels: string[] = [];
      const series1: number[] = [];
      for (let i = 0; i < records.length; i++) {
        const r: WeightRecord = records[i];
        labels.push(DateUtil.shortLabel(r.measureTime));
        series1.push(kgToDisplay(r.value, weightUnit));
      }
      const empty: number[] = [];
      const stats: TrendStats = TrendService.computeStats(series1, empty, false);
      stats.hasControl = false;
      const unit: string = weightUnit === 'lb' ? 'lb' : 'kg';
      const series: TrendSeries = {
        labels: labels,
        series1: series1,
        series2: empty,
        unit: unit,
        name1: '体重',
        name2: ''
      };
      const data: TrendData = { series: series, stats: stats };
      return data;
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] buildWeightTrend failed: ${e.message}`);
      throw e;
    }
  }

  private static computeStats(series1: number[], series2: number[], hasSecond: boolean): TrendStats {
    const stats: TrendStats = {
      count: series1.length,
      avg1: 0,
      avg2: 0,
      min1: 0,
      max1: 0,
      min2: 0,
      max2: 0,
      controlRate: 0,
      hasControl: false,
      hasSecond: hasSecond
    };
    if (series1.length === 0) {
      return stats;
    }
    let sum1: number = 0;
    let min1: number = series1[0];
    let max1: number = series1[0];
    for (let i = 0; i < series1.length; i++) {
      sum1 += series1[i];
      if (series1[i] < min1) {
        min1 = series1[i];
      }
      if (series1[i] > max1) {
        max1 = series1[i];
      }
    }
    stats.avg1 = Math.round(sum1 / series1.length * 10) / 10;
    stats.min1 = min1;
    stats.max1 = max1;
    if (hasSecond && series2.length > 0) {
      let sum2: number = 0;
      let min2: number = series2[0];
      let max2: number = series2[0];
      for (let i = 0; i < series2.length; i++) {
        sum2 += series2[i];
        if (series2[i] < min2) {
          min2 = series2[i];
        }
        if (series2[i] > max2) {
          max2 = series2[i];
        }
      }
      stats.avg2 = Math.round(sum2 / series2.length * 10) / 10;
      stats.min2 = min2;
      stats.max2 = max2;
    }
    return stats;
  }

  static async getLevelDistribution(days: number): Promise<LevelDistribution[]> {
    try {
      const start: number = DateUtil.daysAgoStart(days);
      const records: BpRecord[] = await BpService.listSince(start);
      const counts: number[] = [0, 0, 0, 0, 0];
      for (let i = 0; i < records.length; i++) {
        const level: BpLevel = BpGrader.grade(records[i].systolic, records[i].diastolic).level;
        counts[level] = counts[level] + 1;
      }
      const result: LevelDistribution[] = [];
      for (let i = 0; i < BP_LEVELS.length; i++) {
        const level: BpLevel = BP_LEVELS[i];
        const item: LevelDistribution = {
          level: level,
          label: BpGrader.labelOf(level),
          color: BpGrader.colorOf(level),
          count: counts[level]
        };
        result.push(item);
      }
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] getLevelDistribution failed: ${e.message}`);
      return [];
    }
  }

  static async getStreakDays(): Promise<number> {
    try {
      const bpTimes: number[] = await BpService.listAllTimes();
      const sugarTimes: number[] = await SugarService.listAllTimes();
      const weightTimes: number[] = await WeightService.listAllTimes();
      const daySet: Set<string> = new Set<string>();
      TrendService.collectDays(bpTimes, daySet);
      TrendService.collectDays(sugarTimes, daySet);
      TrendService.collectDays(weightTimes, daySet);
      if (daySet.size === 0) {
        return 0;
      }
      let cursor: number = DateUtil.todayStart();
      if (!daySet.has(DateUtil.dayKey(cursor))) {
        // Nothing recorded yet today: an existing streak keeps going until a day is missed.
        cursor = cursor - DAY_MS;
        if (!daySet.has(DateUtil.dayKey(cursor))) {
          return 0;
        }
      }
      let streak: number = 0;
      while (daySet.has(DateUtil.dayKey(cursor))) {
        streak++;
        cursor = cursor - DAY_MS;
      }
      return streak;
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] getStreakDays failed: ${e.message}`);
      return 0;
    }
  }

  private static collectDays(times: number[], target: Set<string>): void {
    for (let i = 0; i < times.length; i++) {
      target.add(DateUtil.dayKey(times[i]));
    }
  }

  static async getTodayCounts(): Promise<TodayCounts> {
    try {
      const start: number = DateUtil.todayStart();
      const bp: number = await BpService.countSince(start);
      const sugar: number = await SugarService.countSince(start);
      const weight: number = await WeightService.countSince(start);
      const counts: TodayCounts = { bp: bp, sugar: sugar, weight: weight, total: bp + sugar + weight };
      return counts;
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] getTodayCounts failed: ${e.message}`);
      const empty: TodayCounts = { bp: 0, sugar: 0, weight: 0, total: 0 };
      return empty;
    }
  }

  static async hasTodayRecorded(): Promise<boolean> {
    try {
      const counts: TodayCounts = await TrendService.getTodayCounts();
      return counts.total > 0;
    } catch (err) {
      const e = err as Error;
      console.error(`[TrendService] hasTodayRecorded failed: ${e.message}`);
      return false;
    }
  }

  private static emptyTrend(type: number): TrendData {
    let series: TrendSeries;
    if (type === TrendType.BP) {
      series = { labels: [], series1: [], series2: [], unit: 'mmHg', name1: '收缩压', name2: '舒张压' };
    } else if (type === TrendType.SUGAR) {
      series = { labels: [], series1: [], series2: [], unit: 'mmol/L', name1: '血糖', name2: '' };
    } else {
      series = { labels: [], series1: [], series2: [], unit: 'kg', name1: '体重', name2: '' };
    }
    const stats: TrendStats = {
      count: 0,
      avg1: 0,
      avg2: 0,
      min1: 0,
      max1: 0,
      min2: 0,
      max2: 0,
      controlRate: 0,
      hasControl: false,
      hasSecond: type === TrendType.BP
    };
    const data: TrendData = { series: series, stats: stats };
    return data;
  }
}
