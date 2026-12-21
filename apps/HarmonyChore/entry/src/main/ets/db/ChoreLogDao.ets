import relationalStore from '@ohos.data.relationalStore';
import { DbUtil } from './DbUtil';
import { ChoreLog } from '../model/ChoreLog';
import { DateUtil } from '../util/DateUtil';

const TABLE: string = 'chore_log';
const COLUMNS: string[] = ['id', 'chore_id', 'member_id', 'done_at', 'date_str', 'skipped', 'reason'];

export class MemberCount {
  memberId: number = 0;
  count: number = 0;
}

export class CategoryStat {
  category: string = '';
  count: number = 0;
}

export class DateCount {
  dateStr: string = '';
  count: number = 0;
}

export class HistoryItem {
  id: number = 0;
  choreId: number = 0;
  memberId: number = 0;
  doneAt: number = 0;
  dateStr: string = '';
  skipped: boolean = false;
  reason: string = '';
  choreTitle: string = '';
  choreIcon: string = '🧹';
  memberName: string = '';
  memberColor: string = '#90A4AE';
}

export class ChoreLogDao {
  private getStore(): relationalStore.RdbStore {
    return DbUtil.getStore();
  }

  private toModel(rs: relationalStore.ResultSet): ChoreLog {
    const l: ChoreLog = new ChoreLog();
    l.id = rs.getLong(rs.getColumnIndex('id'));
    l.choreId = rs.getLong(rs.getColumnIndex('chore_id'));
    l.memberId = rs.getLong(rs.getColumnIndex('member_id'));
    l.doneAt = rs.getLong(rs.getColumnIndex('done_at'));
    l.dateStr = rs.getString(rs.getColumnIndex('date_str'));
    l.skipped = rs.getLong(rs.getColumnIndex('skipped')) === 1;
    l.reason = rs.getString(rs.getColumnIndex('reason'));
    return l;
  }

  async insert(l: ChoreLog): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      chore_id: l.choreId,
      member_id: l.memberId,
      done_at: l.doneAt,
      date_str: l.dateStr,
      skipped: l.skipped ? 1 : 0,
      reason: l.reason
    };
    const rowId: number = await this.getStore().insert(TABLE, vb);
    if (rowId > 0) {
      l.id = rowId;
    }
    return rowId;
  }

  async queryByDate(dateStr: string): Promise<ChoreLog[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT ' + COLUMNS.join(', ') + ' FROM chore_log WHERE date_str = ? ORDER BY done_at ASC, id ASC',
      [dateStr]);
    const list: ChoreLog[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryRange(startStr: string, endStr: string): Promise<ChoreLog[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT ' + COLUMNS.join(', ') + ' FROM chore_log WHERE date_str >= ? AND date_str <= ? ORDER BY date_str ASC, done_at ASC, id ASC',
      [startStr, endStr]);
    const list: ChoreLog[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async deleteById(id: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    return await this.getStore().delete(p);
  }

  async countByChoreMemberSince(choreId: number, sinceStr: string, untilStr: string): Promise<MemberCount[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT member_id AS member_id, COUNT(*) AS cnt FROM chore_log ' +
        'WHERE chore_id = ? AND skipped = 0 AND date_str >= ? AND date_str <= ? GROUP BY member_id',
      [choreId, sinceStr, untilStr]);
    const list: MemberCount[] = [];
    while (rs.goToNextRow()) {
      const mc: MemberCount = new MemberCount();
      mc.memberId = rs.getLong(rs.getColumnIndex('member_id'));
      mc.count = rs.getLong(rs.getColumnIndex('cnt'));
      list.push(mc);
    }
    rs.close();
    return list;
  }

  async countByMember(): Promise<MemberCount[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT member_id AS member_id, COUNT(*) AS cnt FROM chore_log WHERE skipped = 0 GROUP BY member_id');
    const list: MemberCount[] = [];
    while (rs.goToNextRow()) {
      const mc: MemberCount = new MemberCount();
      mc.memberId = rs.getLong(rs.getColumnIndex('member_id'));
      mc.count = rs.getLong(rs.getColumnIndex('cnt'));
      list.push(mc);
    }
    rs.close();
    return list;
  }

  async countByMemberRange(sinceStr: string, untilStr: string): Promise<MemberCount[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT member_id AS member_id, COUNT(*) AS cnt FROM chore_log ' +
        'WHERE skipped = 0 AND date_str >= ? AND date_str <= ? GROUP BY member_id',
      [sinceStr, untilStr]);
    const list: MemberCount[] = [];
    while (rs.goToNextRow()) {
      const mc: MemberCount = new MemberCount();
      mc.memberId = rs.getLong(rs.getColumnIndex('member_id'));
      mc.count = rs.getLong(rs.getColumnIndex('cnt'));
      list.push(mc);
    }
    rs.close();
    return list;
  }

  async countByDateRange(sinceStr: string, untilStr: string): Promise<DateCount[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT date_str AS date_str, COUNT(*) AS cnt FROM chore_log ' +
        'WHERE skipped = 0 AND date_str >= ? AND date_str <= ? GROUP BY date_str ORDER BY date_str ASC',
      [sinceStr, untilStr]);
    const list: DateCount[] = [];
    while (rs.goToNextRow()) {
      const dc: DateCount = new DateCount();
      dc.dateStr = rs.getString(rs.getColumnIndex('date_str'));
      dc.count = rs.getLong(rs.getColumnIndex('cnt'));
      list.push(dc);
    }
    rs.close();
    return list;
  }

  async countByCategory(): Promise<CategoryStat[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT COALESCE(c.category, \'其他\') AS category, COUNT(*) AS cnt FROM chore_log l ' +
        'LEFT JOIN chore c ON l.chore_id = c.id WHERE l.skipped = 0 GROUP BY category ORDER BY cnt DESC');
    const list: CategoryStat[] = [];
    while (rs.goToNextRow()) {
      const cs: CategoryStat = new CategoryStat();
      cs.category = rs.getString(rs.getColumnIndex('category'));
      cs.count = rs.getLong(rs.getColumnIndex('cnt'));
      list.push(cs);
    }
    rs.close();
    return list;
  }

  async queryDoneDates(memberId: number): Promise<string[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT DISTINCT date_str FROM chore_log WHERE member_id = ? AND skipped = 0 ORDER BY date_str DESC',
      [memberId]);
    const list: string[] = [];
    while (rs.goToNextRow()) {
      list.push(rs.getString(rs.getColumnIndex('date_str')));
    }
    rs.close();
    return list;
  }

  async queryHistory(limit: number): Promise<HistoryItem[]> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT l.id AS id, l.chore_id AS chore_id, l.member_id AS member_id, l.done_at AS done_at, ' +
        'l.date_str AS date_str, l.skipped AS skipped, COALESCE(l.reason, \'\') AS reason, ' +
        'COALESCE(c.title, \'已删除家务\') AS chore_title, COALESCE(c.icon, \'🧹\') AS chore_icon, ' +
        'COALESCE(m.name, \'已移除成员\') AS member_name, COALESCE(m.color, \'#90A4AE\') AS member_color ' +
        'FROM chore_log l LEFT JOIN chore c ON l.chore_id = c.id LEFT JOIN member m ON l.member_id = m.id ' +
        'ORDER BY l.done_at DESC, l.id DESC LIMIT ?',
      [limit]);
    const list: HistoryItem[] = [];
    while (rs.goToNextRow()) {
      const h: HistoryItem = new HistoryItem();
      h.id = rs.getLong(rs.getColumnIndex('id'));
      h.choreId = rs.getLong(rs.getColumnIndex('chore_id'));
      h.memberId = rs.getLong(rs.getColumnIndex('member_id'));
      h.doneAt = rs.getLong(rs.getColumnIndex('done_at'));
      h.dateStr = rs.getString(rs.getColumnIndex('date_str'));
      h.skipped = rs.getLong(rs.getColumnIndex('skipped')) === 1;
      h.reason = rs.getString(rs.getColumnIndex('reason'));
      h.choreTitle = rs.getString(rs.getColumnIndex('chore_title'));
      h.choreIcon = rs.getString(rs.getColumnIndex('chore_icon'));
      h.memberName = rs.getString(rs.getColumnIndex('member_name'));
      h.memberColor = rs.getString(rs.getColumnIndex('member_color'));
      list.push(h);
    }
    rs.close();
    return list;
  }

  static computeStreak(dates: string[], todayStr: string): number {
    if (dates.length === 0) {
      return 0;
    }
    let cursor: string = todayStr;
    if (dates[0] !== todayStr) {
      const yesterday: string = DateUtil.addDays(todayStr, -1);
      if (dates[0] !== yesterday) {
        return 0;
      }
      cursor = yesterday;
    }
    let streak: number = 0;
    for (let i = 0; i < dates.length; i++) {
      if (dates[i] === cursor) {
        streak++;
        cursor = DateUtil.addDays(cursor, -1);
      } else if (dates[i] < cursor) {
        break;
      }
    }
    return streak;
  }
}
