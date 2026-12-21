import common from '@ohos.app.ability.common';
import preferences from '@ohos.data.preferences';
import { Chore, frequencyLabel } from '../model/Chore';
import { Member } from '../model/Member';
import { ChoreLog } from '../model/ChoreLog';
import { DutyTask } from '../model/DutyTask';
import { ChoreDao } from '../db/ChoreDao';
import { MemberDao } from '../db/MemberDao';
import { ChoreLogDao, MemberCount } from '../db/ChoreLogDao';
import { DateUtil } from '../util/DateUtil';

export class DueChore {
  chore: Chore = new Chore();
  slot: number = 0;
}

const PREF_NAME: string = 'chore_settings';
const KEY_OVERRIDES: string = 'overrides';

export class Scheduler {
  private static prefs: preferences.Preferences | null = null;
  private static overrideMap: Map<string, number> = new Map();
  private static overridesLoaded: boolean = false;

  private choreDao: ChoreDao = new ChoreDao();
  private memberDao: MemberDao = new MemberDao();
  private logDao: ChoreLogDao = new ChoreLogDao();

  static async init(context: common.Context): Promise<void> {
    try {
      Scheduler.prefs = await preferences.getPreferences(context, PREF_NAME);
    } catch (err) {
      console.error('Scheduler prefs init failed: ' + JSON.stringify(err));
    }
  }

  private static overrideKey(dateStr: string, choreId: number, slot: number): string {
    return dateStr + '|' + choreId.toString() + '|' + slot.toString();
  }

  private static async loadOverrides(): Promise<void> {
    if (Scheduler.overridesLoaded) {
      return;
    }
    Scheduler.overridesLoaded = true;
    if (Scheduler.prefs === null) {
      return;
    }
    try {
      const raw: string = await Scheduler.prefs.get(KEY_OVERRIDES, '') as string;
      if (raw === '') {
        return;
      }
      const parts: string[] = raw.split(';');
      for (let i = 0; i < parts.length; i++) {
        const kv: string[] = parts[i].split('=');
        if (kv.length === 2) {
          const mid: number = parseInt(kv[1], 10);
          if (!Number.isNaN(mid) && mid > 0) {
            Scheduler.overrideMap.set(kv[0], mid);
          }
        }
      }
    } catch (err) {
      console.error('loadOverrides failed: ' + JSON.stringify(err));
    }
  }

  private static async saveOverrides(): Promise<void> {
    if (Scheduler.prefs === null) {
      return;
    }
    const parts: string[] = [];
    Scheduler.overrideMap.forEach((value: number, key: string) => {
      parts.push(key + '=' + value.toString());
    });
    try {
      await Scheduler.prefs.put(KEY_OVERRIDES, parts.join(';'));
      await Scheduler.prefs.flush();
    } catch (err) {
      console.error('saveOverrides failed: ' + JSON.stringify(err));
    }
  }

  static async setOverride(dateStr: string, choreId: number, slot: number, memberId: number): Promise<void> {
    await Scheduler.loadOverrides();
    Scheduler.overrideMap.set(Scheduler.overrideKey(dateStr, choreId, slot), memberId);
    await Scheduler.saveOverrides();
  }

  static async clearOverride(dateStr: string, choreId: number, slot: number): Promise<void> {
    await Scheduler.loadOverrides();
    Scheduler.overrideMap.delete(Scheduler.overrideKey(dateStr, choreId, slot));
    await Scheduler.saveOverrides();
  }

  private static async getOverride(dateStr: string, choreId: number, slot: number): Promise<number> {
    await Scheduler.loadOverrides();
    const value: number | undefined = Scheduler.overrideMap.get(Scheduler.overrideKey(dateStr, choreId, slot));
    return value === undefined ? -1 : value;
  }

  /**
   * 计算某天该家务需要出现的任务槽位数：
   * - daily：每天 times 个任务
   * - weekly：把 times 次分散到周一..周日，dayIndex % ceil(7/times) == 0 的日期到期
   * - monthly：以创建日为锚点，30 天为一个周期，把 times 次分散到周期内
   * - custom：以创建日为锚点，每 perDays 天一个周期，把 times 次分散到周期内
   */
  slotCount(chore: Chore, dateStr: string): number {
    const times: number = chore.times > 0 ? Math.floor(chore.times) : 1;
    if (chore.frequency === 'daily') {
      return Math.min(times, 10);
    }
    if (chore.frequency === 'weekly') {
      const step: number = Math.ceil(7 / times);
      const dayIdx: number = DateUtil.weekdayIndex(dateStr);
      if (dayIdx % step === 0 && Math.floor(dayIdx / step) < times) {
        return 1;
      }
      return 0;
    }
    const cycleDays: number = chore.frequency === 'monthly' ? 30 : Math.max(1, chore.perDays);
    const anchorTs: number = chore.createdAt > 0 ? chore.createdAt : Date.now();
    const anchorStr: string = DateUtil.dateStr(anchorTs);
    const diff: number = DateUtil.diffDays(anchorStr, dateStr);
    if (diff < 0) {
      return 0;
    }
    const step: number = Math.ceil(cycleDays / times);
    const dayInCycle: number = diff % cycleDays;
    if (dayInCycle % step === 0 && Math.floor(dayInCycle / step) < times) {
      return 1;
    }
    return 0;
  }

  async dueChores(dateStr: string): Promise<DueChore[]> {
    const chores: Chore[] = await this.choreDao.queryActive();
    const result: DueChore[] = [];
    for (let i = 0; i < chores.length; i++) {
      const chore: Chore = chores[i];
      const slots: number = this.slotCount(chore, dateStr);
      for (let s = 0; s < slots; s++) {
        const item: DueChore = new DueChore();
        item.chore = chore;
        item.slot = s;
        result.push(item);
      }
    }
    return result;
  }

  async pickAssignee(choreId: number, dateStr: string, excludeIds: number[] = []): Promise<number> {
    const members: Member[] = await this.memberDao.queryActive();
    if (members.length === 0) {
      return 0;
    }
    const since: string = DateUtil.addDays(dateStr, -29);
    const counts: MemberCount[] = await this.logDao.countByChoreMemberSince(choreId, since, dateStr);
    return this.chooseAssignee(members, counts, choreId, dateStr, excludeIds);
  }

  private chooseAssignee(members: Member[], counts: MemberCount[], choreId: number, dateStr: string,
    excludeIds: number[]): number {
    let pool: Member[] = [];
    for (let i = 0; i < members.length; i++) {
      if (excludeIds.indexOf(members[i].id) < 0) {
        pool.push(members[i]);
      }
    }
    if (pool.length === 0) {
      pool = members.slice();
    }
    let minCount: number = -1;
    let tied: Member[] = [];
    for (let i = 0; i < pool.length; i++) {
      let c: number = 0;
      for (let j = 0; j < counts.length; j++) {
        if (counts[j].memberId === pool[i].id) {
          c = counts[j].count;
          break;
        }
      }
      if (minCount < 0 || c < minCount) {
        minCount = c;
        tied = [pool[i]];
      } else if (c === minCount) {
        tied.push(pool[i]);
      }
    }
    if (tied.length === 0) {
      return 0;
    }
    const idx: number = Math.abs(choreId + DateUtil.dayOrdinal(dateStr)) % tied.length;
    return tied[idx].id;
  }

  async dueTasks(dateStr: string): Promise<DutyTask[]> {
    const chores: Chore[] = await this.choreDao.queryActive();
    const allMembers: Member[] = await this.memberDao.queryAll();
    const activeMembers: Member[] = [];
    const memberMap: Map<number, Member> = new Map();
    for (let i = 0; i < allMembers.length; i++) {
      memberMap.set(allMembers[i].id, allMembers[i]);
      if (!allMembers[i].offDuty) {
        activeMembers.push(allMembers[i]);
      }
    }
    const logs: ChoreLog[] = await this.logDao.queryByDate(dateStr);
    const counts: Map<number, MemberCount[]> = new Map();
    const since: string = DateUtil.addDays(dateStr, -29);
    for (let i = 0; i < chores.length; i++) {
      const cs: MemberCount[] = await this.logDao.countByChoreMemberSince(chores[i].id, since, dateStr);
      counts.set(chores[i].id, cs);
    }
    return await this.buildTasks(dateStr, chores, activeMembers, memberMap, logs, counts);
  }

  async weekTasks(weekStartStr: string): Promise<DutyTask[]> {
    const endStr: string = DateUtil.addDays(weekStartStr, 6);
    const chores: Chore[] = await this.choreDao.queryActive();
    const allMembers: Member[] = await this.memberDao.queryAll();
    const activeMembers: Member[] = [];
    const memberMap: Map<number, Member> = new Map();
    for (let i = 0; i < allMembers.length; i++) {
      memberMap.set(allMembers[i].id, allMembers[i]);
      if (!allMembers[i].offDuty) {
        activeMembers.push(allMembers[i]);
      }
    }
    const rangeLogs: ChoreLog[] = await this.logDao.queryRange(DateUtil.addDays(weekStartStr, -29), endStr);
    const tasks: DutyTask[] = [];
    for (let d = 0; d < 7; d++) {
      const date: string = DateUtil.addDays(weekStartStr, d);
      const since: string = DateUtil.addDays(date, -29);
      const dayLogs: ChoreLog[] = [];
      const countMap: Map<number, Map<number, number>> = new Map();
      for (let i = 0; i < rangeLogs.length; i++) {
        const log: ChoreLog = rangeLogs[i];
        if (log.dateStr === date) {
          dayLogs.push(log);
        }
        if (!log.skipped && log.dateStr >= since && log.dateStr <= date) {
          let m: Map<number, number> | undefined = countMap.get(log.choreId);
          if (m === undefined) {
            m = new Map();
            countMap.set(log.choreId, m);
          }
          const prev: number | undefined = m.get(log.memberId);
          m.set(log.memberId, prev === undefined ? 1 : prev + 1);
        }
      }
      const counts: Map<number, MemberCount[]> = new Map();
      countMap.forEach((m: Map<number, number>, choreId: number) => {
        const arr: MemberCount[] = [];
        m.forEach((cnt: number, memberId: number) => {
          const mc: MemberCount = new MemberCount();
          mc.memberId = memberId;
          mc.count = cnt;
          arr.push(mc);
        });
        counts.set(choreId, arr);
      });
      const dayTasks: DutyTask[] = await this.buildTasks(date, chores, activeMembers, memberMap, dayLogs, counts);
      for (let j = 0; j < dayTasks.length; j++) {
        tasks.push(dayTasks[j]);
      }
    }
    return tasks;
  }

  private isActiveMember(activeMembers: Member[], memberId: number): boolean {
    for (let i = 0; i < activeMembers.length; i++) {
      if (activeMembers[i].id === memberId) {
        return true;
      }
    }
    return false;
  }

  private async buildTasks(dateStr: string, chores: Chore[], activeMembers: Member[],
    memberMap: Map<number, Member>, logs: ChoreLog[], counts: Map<number, MemberCount[]>): Promise<DutyTask[]> {
    const tasks: DutyTask[] = [];
    for (let i = 0; i < chores.length; i++) {
      const chore: Chore = chores[i];
      const slots: number = this.slotCount(chore, dateStr);
      if (slots <= 0) {
        continue;
      }
      const doneLogs: ChoreLog[] = [];
      let skipLog: ChoreLog | null = null;
      for (let j = 0; j < logs.length; j++) {
        const log: ChoreLog = logs[j];
        if (log.choreId !== chore.id) {
          continue;
        }
        if (log.skipped) {
          if (skipLog === null) {
            skipLog = log;
          }
        } else {
          doneLogs.push(log);
        }
      }
      doneLogs.sort((a: ChoreLog, b: ChoreLog): number => {
        if (a.doneAt === b.doneAt) {
          return a.id - b.id;
        }
        return a.doneAt - b.doneAt;
      });
      const assignedIds: number[] = [];
      for (let s = 0; s < slots; s++) {
        const task: DutyTask = new DutyTask();
        task.key = dateStr + '|' + chore.id.toString() + '|' + s.toString();
        task.choreId = chore.id;
        task.slot = s;
        task.title = chore.title;
        task.icon = chore.icon;
        task.category = chore.category;
        task.frequency = chore.frequency;
        task.times = chore.times;
        task.perDays = chore.perDays;
        task.dueInfo = frequencyLabel(chore);
        task.dateStr = dateStr;

        const doneLog: ChoreLog | null = s < doneLogs.length ? doneLogs[s] : null;
        if (doneLog !== null) {
          task.done = true;
          task.logId = doneLog.id;
          task.assigneeId = doneLog.memberId;
        } else if (skipLog !== null) {
          task.skipped = true;
          task.reason = skipLog.reason;
          task.logId = skipLog.id;
          task.assigneeId = skipLog.memberId;
          if (skipLog.memberId > 0 && assignedIds.indexOf(skipLog.memberId) < 0) {
            assignedIds.push(skipLog.memberId);
          }
        } else {
          let chosen: number = -1;
          const overrideId: number = await Scheduler.getOverride(dateStr, chore.id, s);
          if (overrideId > 0 && this.isActiveMember(activeMembers, overrideId)) {
            chosen = overrideId;
            task.overridden = true;
          } else {
            const cs: MemberCount[] | undefined = counts.get(chore.id);
            chosen = this.chooseAssignee(activeMembers, cs === undefined ? [] : cs, chore.id, dateStr, assignedIds);
          }
          task.assigneeId = chosen;
          if (chosen > 0 && assignedIds.indexOf(chosen) < 0) {
            assignedIds.push(chosen);
          }
        }

        const member: Member | undefined = memberMap.get(task.assigneeId);
        if (member !== undefined) {
          task.assigneeName = member.name;
          task.assigneeColor = member.colorHex;
        } else if (task.assigneeId > 0) {
          task.assigneeName = '成员' + task.assigneeId.toString();
        }
        tasks.push(task);
      }
    }
    return tasks;
  }
}
