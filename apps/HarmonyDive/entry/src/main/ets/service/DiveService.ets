import { Dive } from '../model/Dive';
import { DateUtil } from '../util/DateUtil';
import { DiveDao } from '../db/DiveDao';

export interface MonthCount {
  label: string;
  value: number;
}

export interface DepthBucket {
  label: string;
  value: number;
}

export interface SiteStat {
  name: string;
  count: number;
}

export class DiveService {
  static async save(d: Dive): Promise<number> {
    if (d.id > 0) {
      await DiveDao.update(d);
      return d.id;
    }
    return await DiveDao.insert(d);
  }

  static async remove(id: number): Promise<number> {
    return await DiveDao.remove(id);
  }

  static async listRecent(limit: number): Promise<Dive[]> {
    const all = await DiveDao.queryAll();
    return all.slice(0, limit);
  }

  static async listByFilter(filter: string, kw: string): Promise<Dive[]> {
    const all = await DiveDao.queryAll();
    const result: Dive[] = [];
    const currentYear = new Date().getFullYear();
    for (let i = 0; i < all.length; i++) {
      const d = all[i];
      if (filter === '今年' && DateUtil.yearOf(d.diveDate) !== currentYear) {
        continue;
      }
      if (filter === '深潜' && d.maxDepth <= 18) {
        continue;
      }
      if (filter === '训练' && d.diveType !== '训练') {
        continue;
      }
      if (filter === '夜潜' && d.diveType !== '夜潜') {
        continue;
      }
      if (kw.length > 0) {
        if (d.siteName.indexOf(kw) < 0 && d.notes.indexOf(kw) < 0 && d.buddy.indexOf(kw) < 0) {
          continue;
        }
      }
      result.push(d);
    }
    return result;
  }

  static async monthlyCount(months: number): Promise<MonthCount[]> {
    const labels = DateUtil.lastNMonths(months);
    const counts: number[] = [];
    for (let i = 0; i < labels.length; i++) {
      counts.push(0);
    }
    const all = await DiveDao.queryAll();
    for (let i = 0; i < all.length; i++) {
      const d = all[i];
      const key = DateUtil.monthKey(new Date(d.diveDate + 'T00:00:00').getTime());
      for (let j = 0; j < labels.length; j++) {
        if (labels[j] === key) {
          counts[j] = counts[j] + 1;
          break;
        }
      }
    }
    const result: MonthCount[] = [];
    for (let i = 0; i < labels.length; i++) {
      const label = labels[i].substring(labels[i].length - 2);
      result.push({ label: label, value: counts[i] });
    }
    return result;
  }

  static async depthDistribution(): Promise<DepthBucket[]> {
    const labels: string[] = ['0-10', '10-20', '20-30', '30+'];
    const counts: number[] = [0, 0, 0, 0];
    const all = await DiveDao.queryAll();
    for (let i = 0; i < all.length; i++) {
      const depth = all[i].maxDepth;
      if (depth < 10) {
        counts[0] = counts[0] + 1;
      } else if (depth < 20) {
        counts[1] = counts[1] + 1;
      } else if (depth < 30) {
        counts[2] = counts[2] + 1;
      } else {
        counts[3] = counts[3] + 1;
      }
    }
    const result: DepthBucket[] = [];
    for (let i = 0; i < labels.length; i++) {
      result.push({ label: labels[i], value: counts[i] });
    }
    return result;
  }

  static async topSites(limit: number): Promise<SiteStat[]> {
    const all = await DiveDao.queryAll();
    const names: string[] = [];
    const counts: number[] = [];
    for (let i = 0; i < all.length; i++) {
      const name = all[i].siteName;
      if (name.length === 0) {
        continue;
      }
      let idx = -1;
      for (let j = 0; j < names.length; j++) {
        if (names[j] === name) {
          idx = j;
          break;
        }
      }
      if (idx < 0) {
        names.push(name);
        counts.push(1);
      } else {
        counts[idx] = counts[idx] + 1;
      }
    }
    const stats: SiteStat[] = [];
    for (let i = 0; i < names.length; i++) {
      stats.push({ name: names[i], count: counts[i] });
    }
    stats.sort((a: SiteStat, b: SiteStat): number => b.count - a.count);
    return stats.slice(0, limit);
  }
}
