import { Part } from '../model/Part';
import { Rig } from '../model/Rig';
import { Issue } from '../model/Issue';
import { Preset, PresetPart } from '../data/Presets';
import { DateUtil } from '../util/DateUtil';
import { PriceUtil } from '../util/PriceUtil';
import { Compat } from '../util/Compat';
import { RigDao } from '../db/RigDao';
import { PartDao } from '../db/PartDao';

export interface RigSummary {
  rig: Rig;
  partCount: number;
  totalPrice: number;
  score: number;
  errorCount: number;
  warnCount: number;
}

export class RigService {
  static async saveRig(r: Rig): Promise<number> {
    if (r.id > 0) {
      await RigDao.update(r);
      return r.id;
    }
    return await RigDao.insert(r);
  }

  static async removeRig(id: number): Promise<number> {
    await PartDao.removeByRig(id);
    return await RigDao.remove(id);
  }

  static async savePart(p: Part): Promise<number> {
    if (p.id > 0) {
      await PartDao.update(p);
      return p.id;
    }
    return await PartDao.insert(p);
  }

  static async removePart(id: number): Promise<number> {
    return await PartDao.remove(id);
  }

  static async listRigs(): Promise<Rig[]> {
    return await RigDao.queryAll();
  }

  static async partsOf(rigId: number): Promise<Part[]> {
    return await PartDao.byRig(rigId);
  }

  static async createFromPreset(preset: Preset): Promise<number> {
    const rig: Rig = new Rig();
    rig.name = preset.name;
    rig.purpose = preset.purpose;
    rig.budget = preset.budget;
    rig.status = '规划中';
    rig.notes = preset.notes;
    rig.createdAt = DateUtil.nowTs();
    const rigId: number = await RigDao.insert(rig);
    if (rigId <= 0) {
      return rigId;
    }
    for (let i: number = 0; i < preset.parts.length; i++) {
      const pp: PresetPart = preset.parts[i];
      const p: Part = new Part();
      p.rigId = rigId;
      p.category = pp.category;
      p.name = pp.name;
      p.brand = pp.brand;
      p.price = pp.price;
      p.qty = pp.qty;
      p.tdp = pp.tdp;
      p.socket = pp.socket;
      p.memGen = pp.memGen;
      p.formFactor = pp.formFactor;
      p.watt = pp.watt;
      p.createdAt = DateUtil.nowTs();
      await PartDao.insert(p);
    }
    return rigId;
  }

  static async summaries(): Promise<RigSummary[]> {
    const rigs: Rig[] = await RigDao.queryAll();
    const out: RigSummary[] = [];
    for (let i: number = 0; i < rigs.length; i++) {
      const rig: Rig = rigs[i];
      const parts: Part[] = await PartDao.byRig(rig.id);
      const issues: Issue[] = Compat.check(rig, parts);
      const s: RigSummary = {
        rig: rig,
        partCount: parts.length,
        totalPrice: PriceUtil.totalPrice(parts),
        score: Compat.score(issues),
        errorCount: Compat.countErrors(issues),
        warnCount: Compat.countWarns(issues)
      };
      out.push(s);
    }
    return out;
  }
}
