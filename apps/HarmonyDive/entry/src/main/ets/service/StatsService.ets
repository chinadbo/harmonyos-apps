import { Dive } from '../model/Dive';
import { Gear } from '../model/Gear';
import { DiveCalc } from '../util/DiveCalc';
import { DiveDao } from '../db/DiveDao';
import { SiteDao } from '../db/SiteDao';
import { GearDao } from '../db/GearDao';

export interface StatsSummary {
  diveCount: number;
  totalMinutes: number;
  maxDepth: number;
  avgDepth: number;
  avgSac: number;
  siteCount: number;
  gearCount: number;
}

export class StatsService {
  static async summary(): Promise<StatsSummary> {
    const diveCount = await DiveDao.countAll();
    const totalMinutes = await DiveDao.totalDuration();
    const maxDepth = await DiveDao.maxDepthAll();
    const avgDepth = await DiveDao.avgDepthAll();
    const avgSac = await StatsService.avgSacNumber();
    const siteCount = await SiteDao.countAll();
    const gearCount = await GearDao.countAll();
    return {
      diveCount: diveCount,
      totalMinutes: totalMinutes,
      maxDepth: maxDepth,
      avgDepth: avgDepth,
      avgSac: avgSac,
      siteCount: siteCount,
      gearCount: gearCount
    };
  }

  static async avgSacNumber(): Promise<number> {
    const all: Dive[] = await DiveDao.queryAll();
    let sum = 0;
    let count = 0;
    for (let i = 0; i < all.length; i++) {
      const d = all[i];
      const sacVal = DiveCalc.sac(d.startBar, d.endBar, d.tankSizeL, d.maxDepth, d.durationMin);
      if (sacVal > 0) {
        sum = sum + sacVal;
        count = count + 1;
      }
    }
    if (count <= 0) {
      return 0;
    }
    return Math.round((sum / count) * 10) / 10;
  }

  static async gearSummary(): Promise<string> {
    const all: Gear[] = await GearDao.queryAll();
    let dueSoon = 0;
    let overdue = 0;
    for (let i = 0; i < all.length; i++) {
      const g = all[i];
      if (g.serviceInterval <= 0) {
        continue;
      }
      const daysLeft = DiveCalc.serviceDaysLeft(g.lastService, g.serviceInterval);
      if (daysLeft < 0) {
        overdue = overdue + 1;
      } else if (daysLeft < 30) {
        dueSoon = dueSoon + 1;
      }
    }
    return '装备 ' + all.length + ' 件 · 即将到期 ' + dueSoon + ' 件 · 超期 ' + overdue + ' 件';
  }
}
