import { Tank } from '../model/Tank';
import { ParamLog } from '../model/ParamLog';
import { JudgeInput, JudgeResult } from '../model/JudgeResult';
import { DbUtil } from '../db/DbUtil';
import { TankDao } from '../db/TankDao';
import { ParamDao } from '../db/ParamDao';
import { FishDao } from '../db/FishDao';
import { MaintDao } from '../db/MaintDao';
import { WaterJudge } from '../util/WaterJudge';
import { DateUtil } from '../util/DateUtil';
import { SpeciesRepo } from '../data/Species';

export class TankBrief {
  tank: Tank = new Tank();
  lastScore: number = -1;
  lastParamDate: string = "";
  paramDays: number = -1;
  changeDays: number = -1;
  fishCount: number = 0;
  todoText: string = "";
  todoCount: number = 0;
}

export class TankStats {
  tankCount: number = 0;
  paramCount: number = 0;
  fishCount: number = 0;
  maintCount: number = 0;
  speciesCount: number = 0;
}

export class AquaService {
  private static judgeInputOf(tankType: string, p: ParamLog): JudgeInput {
    const input = new JudgeInput();
    input.tankType = tankType;
    input.temperature = p.temperature;
    input.ph = p.ph;
    input.ammonia = p.ammonia;
    input.nitrite = p.nitrite;
    input.nitrate = p.nitrate;
    input.gh = p.gh;
    input.kh = p.kh;
    input.salinity = p.salinity;
    return input;
  }

  private static async countQuery(sql: string): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const rs = await store.querySql(sql);
    try {
      if (rs.goToNextRow()) {
        const idx = rs.getColumnIndex("c");
        if (rs.isColumnNull(idx)) {
          return 0;
        }
        return rs.getLong(idx);
      }
    } finally {
      rs.close();
    }
    return 0;
  }

  static async buildBriefs(tanks: Tank[]): Promise<TankBrief[]> {
    const result: TankBrief[] = [];
    for (let i = 0; i < tanks.length; i++) {
      const tank = tanks[i];
      const brief = new TankBrief();
      brief.tank = tank;

      const latest = await ParamDao.latest(tank.id);
      if (latest !== null) {
        const judge = WaterJudge.judge(AquaService.judgeInputOf(tank.type, latest));
        brief.lastScore = judge.score;
        brief.lastParamDate = latest.logDate;
        brief.paramDays = DateUtil.daysSince(latest.logDate);
      }

      const lastChange = await MaintDao.lastByKind(tank.id, "换水");
      if (lastChange !== null && lastChange.mDate !== "") {
        brief.changeDays = DateUtil.daysSince(lastChange.mDate);
      } else if (tank.setupDate !== "") {
        brief.changeDays = DateUtil.daysSince(tank.setupDate);
      } else {
        brief.changeDays = -1;
      }

      brief.fishCount = await FishDao.countInTank(tank.id);

      let todoText = "";
      let todoCount = 0;
      if (brief.changeDays === -1 || brief.changeDays >= tank.changeCycle) {
        todoCount++;
        todoText = brief.changeDays === -1 ? "未记录换水" : "换水到期（已 " + brief.changeDays + " 天）";
      }
      if (brief.paramDays === -1 || brief.paramDays > 7) {
        todoCount++;
        const s = brief.paramDays === -1 ? "未记录测水" : "测水已 " + brief.paramDays + " 天";
        todoText = todoText === "" ? s : todoText + " · " + s;
      }
      brief.todoText = todoText;
      brief.todoCount = todoCount;

      result.push(brief);
    }
    return result;
  }

  static async judgeTank(tank: Tank): Promise<JudgeResult> {
    const latest = await ParamDao.latest(tank.id);
    if (latest === null) {
      const empty = new JudgeResult();
      empty.tankType = tank.type;
      empty.score = -1;
      empty.summary = "尚无测水记录";
      empty.items = [];
      empty.risks = [];
      return empty;
    }
    return WaterJudge.judge(AquaService.judgeInputOf(tank.type, latest));
  }

  static async addParam(p: ParamLog): Promise<number> {
    if (p.createdAt <= 0) {
      p.createdAt = DateUtil.nowTs();
    }
    return await ParamDao.insert(p);
  }

  static async deleteTank(tankId: number): Promise<void> {
    const store = DbUtil.getInstance().getStore();
    try {
      await store.beginTransaction();
      await ParamDao.removeByTank(tankId);
      await FishDao.removeByTank(tankId);
      await MaintDao.removeByTank(tankId);
      await TankDao.remove(tankId);
      await store.commit();
    } catch (e) {
      await store.rollBack();
      throw new Error("删除失败");
    }
  }

  static async saveTank(t: Tank): Promise<number> {
    if (t.id > 0) {
      await TankDao.update(t);
      return t.id;
    }
    return await TankDao.insert(t);
  }

  static async tankStats(): Promise<TankStats> {
    const stats = new TankStats();
    stats.tankCount = await AquaService.countQuery("SELECT COUNT(*) AS c FROM tank");
    stats.paramCount = await AquaService.countQuery("SELECT COUNT(*) AS c FROM param_log");
    stats.fishCount = await AquaService.countQuery("SELECT COUNT(*) AS c FROM fish");
    stats.maintCount = await AquaService.countQuery("SELECT COUNT(*) AS c FROM maint_log");
    stats.speciesCount = SpeciesRepo.count();
    return stats;
  }
}
