import { Database } from '../model/Database';
import { TestRecord } from '../model/TestRecord';
import { KeyStat, WeakKey } from '../model/KeyStat';
import { KeyDelta } from './TestEngine';
import { round1 } from './TestEngine';

export interface TodaySummary {
  sessions: number;
  minutes: number;
  bestWpm: number;
  avgWpm: number;
  avgAccuracy: number;
  totalChars: number;
}

export class StatsService {
  static async applyKeyStats(deltas: KeyDelta[]): Promise<void> {
    const db: Database = Database.getInstance();
    for (let i = 0; i < deltas.length; i++) {
      const delta: KeyDelta = deltas[i];
      if (delta.key.length === 0) {
        continue;
      }
      await db.upsertKeyStat(delta.key, delta.hit, delta.err);
    }
  }

  static async getWeakKeys(limit: number): Promise<WeakKey[]> {
    const db: Database = Database.getInstance();
    const stats: KeyStat[] = await db.queryKeyStats();
    const weak: WeakKey[] = [];
    for (let i = 0; i < stats.length; i++) {
      const stat: KeyStat = stats[i];
      if (stat.keyChar === ' ' || stat.errCount <= 0) {
        continue;
      }
      const total: number = stat.hitCount + stat.errCount;
      const item: WeakKey = {
        key: stat.keyChar,
        hit: stat.hitCount,
        err: stat.errCount,
        errRate: total > 0 ? round1((stat.errCount / total) * 100) : 0
      };
      weak.push(item);
    }
    weak.sort((a: WeakKey, b: WeakKey) => {
      if (b.err !== a.err) {
        return b.err - a.err;
      }
      return b.errRate - a.errRate;
    });
    if (weak.length > limit) {
      return weak.slice(0, limit);
    }
    return weak;
  }

  static async getHistory(limit: number): Promise<TestRecord[]> {
    return await Database.getInstance().queryTestRecords(limit);
  }

  static async getTodaySummary(): Promise<TodaySummary> {
    const start: Date = new Date();
    start.setHours(0, 0, 0, 0);
    const records: TestRecord[] = await Database.getInstance().queryTestRecordsSince(start.getTime());
    let minutes: number = 0;
    let bestWpm: number = 0;
    let wpmSum: number = 0;
    let accSum: number = 0;
    let totalChars: number = 0;
    for (let i = 0; i < records.length; i++) {
      const record: TestRecord = records[i];
      minutes += record.durationMs / 60000;
      if (record.wpm > bestWpm) {
        bestWpm = record.wpm;
      }
      wpmSum += record.wpm;
      accSum += record.accuracy;
      totalChars += record.charCorrect;
    }
    const count: number = records.length;
    const summary: TodaySummary = {
      sessions: count,
      minutes: round1(minutes),
      bestWpm: round1(bestWpm),
      avgWpm: count > 0 ? round1(wpmSum / count) : 0,
      avgAccuracy: count > 0 ? round1(accSum / count) : 0,
      totalChars: totalChars
    };
    return summary;
  }

  static async getOverallSummary(): Promise<TodaySummary> {
    const records: TestRecord[] = await Database.getInstance().queryTestRecords(0);
    let minutes: number = 0;
    let bestWpm: number = 0;
    let wpmSum: number = 0;
    let accSum: number = 0;
    let totalChars: number = 0;
    for (let i = 0; i < records.length; i++) {
      const record: TestRecord = records[i];
      minutes += record.durationMs / 60000;
      if (record.wpm > bestWpm) {
        bestWpm = record.wpm;
      }
      wpmSum += record.wpm;
      accSum += record.accuracy;
      totalChars += record.charCorrect;
    }
    const count: number = records.length;
    const summary: TodaySummary = {
      sessions: count,
      minutes: round1(minutes),
      bestWpm: round1(bestWpm),
      avgWpm: count > 0 ? round1(wpmSum / count) : 0,
      avgAccuracy: count > 0 ? round1(accSum / count) : 0,
      totalChars: totalChars
    };
    return summary;
  }
}
