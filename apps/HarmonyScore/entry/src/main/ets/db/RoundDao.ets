import relationalStore from '@ohos.data.relationalStore';
import { RoundLog } from '../model/RoundLog';
import { ScoreEntry } from '../model/ScoreEntry';
import { DbHelper } from './DbHelper';
import { todayStr, nowHHmm } from '../util/DateUtil';

const ROUND_COLUMNS: string = 'id, session_id, round_no, date, time, note';
const ENTRY_COLUMNS: string = 'id, round_id, session_id, player_id, name, score, is_win, note';

export class RoundDao {
  private static readRound(rs: relationalStore.ResultSet): RoundLog {
    const r: RoundLog = new RoundLog();
    r.id = rs.getLong(rs.getColumnIndex('id'));
    r.sessionId = rs.getLong(rs.getColumnIndex('session_id'));
    r.roundNo = rs.getLong(rs.getColumnIndex('round_no'));
    r.date = rs.getString(rs.getColumnIndex('date'));
    r.time = rs.getString(rs.getColumnIndex('time'));
    r.note = rs.getString(rs.getColumnIndex('note'));
    return r;
  }

  private static readEntry(rs: relationalStore.ResultSet): ScoreEntry {
    const e: ScoreEntry = new ScoreEntry();
    e.id = rs.getLong(rs.getColumnIndex('id'));
    e.roundId = rs.getLong(rs.getColumnIndex('round_id'));
    e.sessionId = rs.getLong(rs.getColumnIndex('session_id'));
    e.playerId = rs.getLong(rs.getColumnIndex('player_id'));
    e.name = rs.getString(rs.getColumnIndex('name'));
    e.score = rs.getLong(rs.getColumnIndex('score'));
    e.isWin = rs.getLong(rs.getColumnIndex('is_win'));
    e.note = rs.getString(rs.getColumnIndex('note'));
    return e;
  }

  // lowWins 胜负判定由调用方写入每条的 isWin，本方法仅持久化并累加 total/rounds
  static async commitRound(sessionId: number, entries: ScoreEntry[], lowWins: boolean): Promise<number> {
    if (entries.length === 0) {
      return 0;
    }
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      store.beginTransaction();
      let maxRound: number = 0;
      const mrs: relationalStore.ResultSet = await store.querySql(
        'SELECT COALESCE(MAX(round_no), 0) AS m FROM round_log WHERE session_id = ?', [sessionId]);
      try {
        if (mrs.goToNextRow()) {
          maxRound = mrs.getLong(mrs.getColumnIndex('m'));
        }
      } finally {
        mrs.close();
      }
      const roundNo: number = maxRound + 1;
      const roundVb: relationalStore.ValuesBucket = {
        'session_id': sessionId,
        'round_no': roundNo,
        'date': todayStr(),
        'time': nowHHmm(),
        'note': ''
      };
      const roundId: number = await store.insert('round_log', roundVb);
      for (let i: number = 0; i < entries.length; i++) {
        const e: ScoreEntry = entries[i];
        const entryVb: relationalStore.ValuesBucket = {
          'round_id': roundId,
          'session_id': sessionId,
          'player_id': e.playerId,
          'name': e.name,
          'score': e.score,
          'is_win': e.isWin,
          'note': ''
        };
        await store.insert('score_entry', entryVb);
        await store.executeSql(
          'UPDATE session_player SET total = total + ?, rounds = rounds + 1 ' +
          'WHERE session_id = ? AND player_id = ?',
          [e.score, sessionId, e.playerId]);
      }
      await store.executeSql(
        'UPDATE game_session SET rounds_done = rounds_done + 1 WHERE id = ?', [sessionId]);
      store.commit();
      return roundId;
    } catch (e) {
      console.error('RoundDao commitRound failed: ' + JSON.stringify(e));
      try {
        DbHelper.getInstance().getStore().rollBack();
      } catch (re) {
        console.error('RoundDao commitRound rollBack failed: ' + JSON.stringify(re));
      }
      return 0;
    }
  }

  static async roundsOf(sessionId: number): Promise<RoundLog[]> {
    const res: RoundLog[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + ROUND_COLUMNS + ' FROM round_log WHERE session_id = ? ORDER BY round_no DESC', [sessionId]);
      try {
        while (rs.goToNextRow()) {
          res.push(RoundDao.readRound(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('RoundDao roundsOf failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async entriesOfRound(roundId: number): Promise<ScoreEntry[]> {
    const res: ScoreEntry[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + ENTRY_COLUMNS + ' FROM score_entry WHERE round_id = ? ORDER BY id ASC', [roundId]);
      try {
        while (rs.goToNextRow()) {
          res.push(RoundDao.readEntry(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('RoundDao entriesOfRound failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async entriesOfSession(sessionId: number): Promise<ScoreEntry[]> {
    const res: ScoreEntry[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + ENTRY_COLUMNS + ' FROM score_entry WHERE session_id = ? ORDER BY round_id ASC, id ASC',
        [sessionId]);
      try {
        while (rs.goToNextRow()) {
          res.push(RoundDao.readEntry(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('RoundDao entriesOfSession failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async entryMap(sessionId: number): Promise<Record<string, string>> {
    const map: Record<string, string> = {};
    try {
      const entries: ScoreEntry[] = await RoundDao.entriesOfSession(sessionId);
      for (let i: number = 0; i < entries.length; i++) {
        const e: ScoreEntry = entries[i];
        const key: string = e.roundId.toString();
        const part: string = e.name + ' ' + e.score.toString();
        const prev: string | undefined = map[key];
        map[key] = prev === undefined ? part : prev + ' | ' + part;
      }
    } catch (e) {
      console.error('RoundDao entryMap failed: ' + JSON.stringify(e));
      return {};
    }
    return map;
  }

  static async undoLastRound(sessionId: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      store.beginTransaction();
      let roundId: number = 0;
      const lrs: relationalStore.ResultSet = await store.querySql(
        'SELECT id, round_no FROM round_log WHERE session_id = ? ORDER BY round_no DESC LIMIT 1', [sessionId]);
      try {
        if (lrs.goToNextRow()) {
          roundId = lrs.getLong(lrs.getColumnIndex('id'));
        }
      } finally {
        lrs.close();
      }
      if (roundId <= 0) {
        store.commit();
        return 0;
      }
      const entries: ScoreEntry[] = [];
      const ers: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + ENTRY_COLUMNS + ' FROM score_entry WHERE round_id = ? ORDER BY id ASC', [roundId]);
      try {
        while (ers.goToNextRow()) {
          entries.push(RoundDao.readEntry(ers));
        }
      } finally {
        ers.close();
      }
      for (let i: number = 0; i < entries.length; i++) {
        const e: ScoreEntry = entries[i];
        // wins 由 finishSession 统一重算，此处不调整
        await store.executeSql(
          'UPDATE session_player SET total = total - ?, rounds = rounds - 1 ' +
          'WHERE session_id = ? AND player_id = ?',
          [e.score, sessionId, e.playerId]);
      }
      await store.executeSql('DELETE FROM score_entry WHERE round_id = ?', [roundId]);
      await store.executeSql('DELETE FROM round_log WHERE id = ?', [roundId]);
      await store.executeSql(
        'UPDATE game_session SET rounds_done = CASE WHEN rounds_done > 0 THEN rounds_done - 1 ELSE 0 END ' +
        'WHERE id = ?', [sessionId]);
      store.commit();
      return 1;
    } catch (e) {
      console.error('RoundDao undoLastRound failed: ' + JSON.stringify(e));
      try {
        DbHelper.getInstance().getStore().rollBack();
      } catch (re) {
        console.error('RoundDao undoLastRound rollBack failed: ' + JSON.stringify(re));
      }
      return -1;
    }
  }
}
