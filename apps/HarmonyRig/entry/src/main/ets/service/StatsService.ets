import { Part } from '../model/Part';
import { Rig } from '../model/Rig';
import { PriceUtil } from '../util/PriceUtil';
import { RIG_STATUSES } from '../data/Options';
import { RigDao } from '../db/RigDao';
import { PartDao } from '../db/PartDao';

export interface StatsSummary {
  rigCount: number;
  partCount: number;
  totalSpend: number;
  avgBudget: number;
  avgRigSpend: number;
  maxRigSpend: number;
}

export interface CatSpend {
  label: string;
  value: number;
}

export interface CountItem {
  label: string;
  value: number;
}

export class StatsService {
  static async summary(): Promise<StatsSummary> {
    const rigCount: number = await RigDao.countAll();
    const partCount: number = await PartDao.countAll();
    const rigs: Rig[] = await RigDao.queryAll();
    let totalSpend: number = 0;
    let maxRigSpend: number = 0;
    let budgetSum: number = 0;
    let budgetRigCount: number = 0;
    for (let i: number = 0; i < rigs.length; i++) {
      const rig: Rig = rigs[i];
      const parts: Part[] = await PartDao.byRig(rig.id);
      const spend: number = PriceUtil.totalPrice(parts);
      totalSpend += spend;
      if (spend > maxRigSpend) {
        maxRigSpend = spend;
      }
      if (rig.budget > 0) {
        budgetSum += rig.budget;
        budgetRigCount++;
      }
    }
    totalSpend = Math.round(totalSpend * 100) / 100;
    const avgBudget: number = budgetRigCount > 0 ? Math.round(budgetSum / budgetRigCount * 10) / 10 : 0;
    const avgRigSpend: number = rigCount > 0 ? Math.round(totalSpend / rigCount * 10) / 10 : 0;
    const s: StatsSummary = {
      rigCount: rigCount,
      partCount: partCount,
      totalSpend: totalSpend,
      avgBudget: avgBudget,
      avgRigSpend: avgRigSpend,
      maxRigSpend: maxRigSpend
    };
    return s;
  }

  static async categorySpend(limit: number): Promise<CatSpend[]> {
    const parts: Part[] = await PartDao.queryAll();
    const all: CatSpend[] = [];
    for (let i: number = 0; i < parts.length; i++) {
      const p: Part = parts[i];
      const amount: number = p.price * p.qty;
      let found: boolean = false;
      for (let j: number = 0; j < all.length; j++) {
        if (all[j].label === p.category) {
          all[j].value += amount;
          found = true;
          break;
        }
      }
      if (!found) {
        const it: CatSpend = { label: p.category, value: amount };
        all.push(it);
      }
    }
    all.sort((a: CatSpend, b: CatSpend): number => b.value - a.value);
    const out: CatSpend[] = [];
    const n: number = limit < 0 ? 0 : limit;
    for (let i: number = 0; i < all.length && i < n; i++) {
      out.push(all[i]);
    }
    return out;
  }

  static async purposeDistribution(): Promise<CountItem[]> {
    const rigs: Rig[] = await RigDao.queryAll();
    const all: CountItem[] = [];
    for (let i: number = 0; i < rigs.length; i++) {
      const purpose: string = rigs[i].purpose;
      let found: boolean = false;
      for (let j: number = 0; j < all.length; j++) {
        if (all[j].label === purpose) {
          all[j].value++;
          found = true;
          break;
        }
      }
      if (!found) {
        const it: CountItem = { label: purpose, value: 1 };
        all.push(it);
      }
    }
    all.sort((a: CountItem, b: CountItem): number => b.value - a.value);
    return all;
  }

  static async statusDistribution(): Promise<CountItem[]> {
    const rigs: Rig[] = await RigDao.queryAll();
    const out: CountItem[] = [];
    for (let i: number = 0; i < RIG_STATUSES.length; i++) {
      const status: string = RIG_STATUSES[i];
      let count: number = 0;
      for (let j: number = 0; j < rigs.length; j++) {
        if (rigs[j].status === status) {
          count++;
        }
      }
      if (count > 0) {
        const it: CountItem = { label: status, value: count };
        out.push(it);
      }
    }
    return out;
  }
}
