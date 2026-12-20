import relationalStore from '@ohos.data.relationalStore';
import { PlayerStat } from '../model/PlayerStat';
import { DbHelper } from './DbHelper';
import { lastNDays } from '../util/DateUtil';

export interface TemplateUse {
  templateId: string;
  count: number;
}

export interface TotalStat {
  sessions: number;
  rounds: number;
  players: number;
}

export class StatsDao {
  static async playerStats(): Promise<PlayerStat[]> {
    const res: PlayerStat[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT sp.name AS name, COUNT(DISTINCT sp.session_id) AS sessions, SUM(sp.wins) AS wins, ' +
        'SUM(sp.total) AS total, SUM(sp.rounds) AS rounds ' +
        'FROM session_player sp INNER JOIN game_session gs ON gs.id = sp.session_id ' +
        'WHERE gs.status = 1 AND sp.active = 1 ' +
        'GROUP BY sp.name ' +
        'ORDER BY (CAST(SUM(sp.wins) AS REAL) / COUNT(DISTINCT sp.session_id)) DESC, SUM(sp.total) DESC');
      try {
        while (rs.goToNextRow()) {
          const name: string = rs.getString(rs.getColumnIndex('name'));
          const sessions: number = rs.getLong(rs.getColumnIndex('sessions'));
          const wins: number = rs.getLong(rs.getColumnIndex('wins'));
          const total: number = rs.getLong(rs.getColumnIndex('total'));
          const rounds: number = rs.getLong(rs.getColumnIndex('rounds'));
          const winRate: number = sessions > 0 ? Math.round(wins * 100 / sessions) : 0;
          res.push(new PlayerStat(name, sessions, wins, total, rounds, winRate));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('StatsDao playerStats failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async last7SessionCounts(): Promise<number[]> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const counts: Record<string, number> = {};
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT substr(started_at, 1, 10) AS d, COUNT(*) AS c FROM game_session GROUP BY d');
      try {
        while (rs.goToNextRow()) {
          const d: string = rs.getString(rs.getColumnIndex('d'));
          const c: number = rs.getLong(rs.getColumnIndex('c'));
          counts[d] = c;
        }
      } finally {
        rs.close();
      }
      const days: string[] = lastNDays(7);
      const res: number[] = [];
      for (let i: number = 0; i < days.length; i++) {
        const c: number | undefined = counts[days[i]];
        res.push(c === undefined ? 0 : c);
      }
      return res;
    } catch (e) {
      console.error('StatsDao last7SessionCounts failed: ' + JSON.stringify(e));
      return [];
    }
  }

  static async templateUsage(topN: number): Promise<TemplateUse[]> {
    const res: TemplateUse[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT template_id, COUNT(*) AS c FROM game_session GROUP BY template_id ORDER BY c DESC LIMIT ?',
        [topN]);
      try {
        while (rs.goToNextRow()) {
          const item: TemplateUse = {
            templateId: rs.getString(rs.getColumnIndex('template_id')),
            count: rs.getLong(rs.getColumnIndex('c'))
          };
          res.push(item);
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('StatsDao templateUsage failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  private static async countOf(sql: string): Promise<number> {
    const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
    const rs: relationalStore.ResultSet = await store.querySql(sql);
    try {
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
    } finally {
      rs.close();
    }
    return 0;
  }

  static async totals(): Promise<TotalStat> {
    try {
      const sessions: number = await StatsDao.countOf('SELECT COUNT(*) AS c FROM game_session');
      const rounds: number = await StatsDao.countOf('SELECT COUNT(*) AS c FROM round_log');
      const players: number = await StatsDao.countOf('SELECT COUNT(*) AS c FROM player');
      const stat: TotalStat = {
        sessions: sessions,
        rounds: rounds,
        players: players
      };
      return stat;
    } catch (e) {
      console.error('StatsDao totals failed: ' + JSON.stringify(e));
      return { sessions: 0, rounds: 0, players: 0 };
    }
  }

  static async countSessions(): Promise<number> {
    try {
      return await StatsDao.countOf('SELECT COUNT(*) AS c FROM game_session');
    } catch (e) {
      console.error('StatsDao countSessions failed: ' + JSON.stringify(e));
      return 0;
    }
  }
}
