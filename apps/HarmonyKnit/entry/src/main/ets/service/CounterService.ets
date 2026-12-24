import { Project } from "../model/Project";
import { CounterLog } from "../model/CounterLog";
import { ProjectDao } from "../db/ProjectDao";
import { CounterDao } from "../db/CounterDao";
import { todayStr, nowTs } from "../util/DateUtil";

export interface SectionInfo {
  repeatIndex: number;
  offset: number;
  remainInSection: number;
  totalRepeats: number;
  done: boolean;
}

export class CounterService {
  static async apply(projectId: number, delta: number): Promise<number> {
    const p: Project | null = await ProjectDao.queryById(projectId);
    if (p === null) {
      return -1;
    }
    const newRows: number = Math.max(0, p.currentRows + delta);
    const log: CounterLog = new CounterLog();
    log.projectId = projectId;
    log.delta = delta;
    log.rowsAfter = newRows;
    log.day = todayStr();
    log.createdAt = nowTs();
    await CounterDao.insertLog(log);
    p.currentRows = newRows;
    await ProjectDao.update(p);
    return newRows;
  }

  static async undo(projectId: number): Promise<number> {
    const log: CounterLog | null = await CounterDao.latestLog(projectId);
    if (log === null) {
      return -1;
    }
    const before: CounterLog | null = await CounterDao.latestLogBefore(projectId, log.id);
    const prev: number = before !== null ? before.rowsAfter : 0;
    await CounterDao.removeLog(log.id);
    const p: Project | null = await ProjectDao.queryById(projectId);
    if (p !== null) {
      p.currentRows = prev;
      await ProjectDao.update(p);
    }
    return prev;
  }

  static async rowsToday(projectId: number): Promise<number> {
    return await CounterDao.rowsToday(projectId, todayStr());
  }

  static sectionInfo(p: Project, rows: number): SectionInfo {
    const done: boolean = p.targetRows > 0 && rows >= p.targetRows;
    if (p.sectionGoal <= 0) {
      const empty: SectionInfo = {
        repeatIndex: 0,
        offset: 0,
        remainInSection: 0,
        totalRepeats: 0,
        done: done
      };
      return empty;
    }
    const goal: number = p.sectionGoal;
    const repeatIndex: number = Math.floor(rows / goal);
    const offset: number = rows % goal;
    const remainInSection: number = offset === 0 ? goal : goal - offset;
    const totalRepeats: number = p.targetRows > 0 ? Math.ceil(p.targetRows / goal) : 0;
    const info: SectionInfo = {
      repeatIndex: repeatIndex,
      offset: offset,
      remainInSection: remainInSection,
      totalRepeats: totalRepeats,
      done: done
    };
    return info;
  }
}
