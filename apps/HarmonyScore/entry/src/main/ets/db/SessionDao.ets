import relationalStore from '@ohos.data.relationalStore';
import { GameSession } from '../model/GameSession';
import { SessionPlayer } from '../model/SessionPlayer';
import { ScoreTemplate } from '../model/Template';
import { DbHelper } from './DbHelper';
import { todayStr, nowHHmm } from '../util/DateUtil';

const SESSION_COLUMNS: string =
  'id, template_id, name, mode, direction, target_score, status, rounds_done, started_at, ended_at, note';

const PLAYER_COLUMNS: string =
  'id, session_id, player_id, name, total, wins, rounds, active';

export class SessionDao {
  private static readSession(rs: relationalStore.ResultSet): GameSession {
    const s: GameSession = new GameSession();
    s.id = rs.getLong(rs.getColumnIndex('id'));
    s.templateId = rs.getString(rs.getColumnIndex('template_id'));
    s.name = rs.getString(rs.getColumnIndex('name'));
    s.mode = rs.getLong(rs.getColumnIndex('mode'));
    s.direction = rs.getLong(rs.getColumnIndex('direction'));
    s.targetScore = rs.getLong(rs.getColumnIndex('target_score'));
    s.status = rs.getLong(rs.getColumnIndex('status'));
    s.roundsDone = rs.getLong(rs.getColumnIndex('rounds_done'));
    s.startedAt = rs.getString(rs.getColumnIndex('started_at'));
    s.endedAt = rs.getString(rs.getColumnIndex('ended_at'));
    s.note = rs.getString(rs.getColumnIndex('note'));
    return s;
  }

  private static readSessionPlayer(rs: relationalStore.ResultSet): SessionPlayer {
    const p: SessionPlayer = new SessionPlayer();
    p.id = rs.getLong(rs.getColumnIndex('id'));
    p.sessionId = rs.getLong(rs.getColumnIndex('session_id'));
    p.playerId = rs.getLong(rs.getColumnIndex('player_id'));
    p.name = rs.getString(rs.getColumnIndex('name'));
    p.total = rs.getLong(rs.getColumnIndex('total'));
    p.wins = rs.getLong(rs.getColumnIndex('wins'));
    p.rounds = rs.getLong(rs.getColumnIndex('rounds'));
    p.active = rs.getLong(rs.getColumnIndex('active'));
    return p;
  }

  static async createSession(tpl: ScoreTemplate, playerNames: string[]): Promise<number> {
    if (playerNames.length < 2) {
      return 0;
    }
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      store.beginTransaction();
      const today: string = todayStr();
      const sessionVb: relationalStore.ValuesBucket = {
        'template_id': tpl.id,
        'name': tpl.name + ' 对局',
        'mode': tpl.mode,
        'direction': tpl.direction,
        'target_score': tpl.targetScore,
        'status': 0,
        'rounds_done': 0,
        'started_at': today,
        'ended_at': '',
        'note': ''
      };
      const sessionId: number = await store.insert('game_session', sessionVb);
      for (let i: number = 0; i < playerNames.length; i++) {
        const playerName: string = playerNames[i];
        let playerId: number = 0;
        const prs: relationalStore.ResultSet = await store.querySql(
          'SELECT id FROM player WHERE name = ?', [playerName]);
        try {
          if (prs.goToNextRow()) {
            playerId = prs.getLong(prs.getColumnIndex('id'));
          }
        } finally {
          prs.close();
        }
        if (playerId <= 0) {
          const playerVb: relationalStore.ValuesBucket = {
            'name': playerName,
            'created_at': today
          };
          playerId = await store.insert('player', playerVb);
        }
        const spVb: relationalStore.ValuesBucket = {
          'session_id': sessionId,
          'player_id': playerId,
          'name': playerName,
          'total': 0,
          'wins': 0,
          'rounds': 0,
          'active': 1
        };
        await store.insert('session_player', spVb);
      }
      store.commit();
      return sessionId;
    } catch (e) {
      console.error('SessionDao createSession failed: ' + JSON.stringify(e));
      try {
        DbHelper.getInstance().getStore().rollBack();
      } catch (re) {
        console.error('SessionDao createSession rollBack failed: ' + JSON.stringify(re));
      }
      return 0;
    }
  }

  static async queryRunning(): Promise<GameSession[]> {
    const res: GameSession[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + SESSION_COLUMNS + ' FROM game_session WHERE status = 0 ORDER BY id DESC');
      try {
        while (rs.goToNextRow()) {
          res.push(SessionDao.readSession(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SessionDao queryRunning failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async queryRecent(n: number): Promise<GameSession[]> {
    const res: GameSession[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + SESSION_COLUMNS + ' FROM game_session WHERE status = 1 ORDER BY id DESC LIMIT ?', [n]);
      try {
        while (rs.goToNextRow()) {
          res.push(SessionDao.readSession(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SessionDao queryRecent failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async queryById(id: number): Promise<GameSession | null> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + SESSION_COLUMNS + ' FROM game_session WHERE id = ?', [id]);
      try {
        if (rs.goToNextRow()) {
          return SessionDao.readSession(rs);
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SessionDao queryById failed: ' + JSON.stringify(e));
      return null;
    }
    return null;
  }

  static async playersOf(sessionId: number): Promise<SessionPlayer[]> {
    const res: SessionPlayer[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + PLAYER_COLUMNS + ' FROM session_player WHERE session_id = ? ORDER BY id ASC', [sessionId]);
      try {
        while (rs.goToNextRow()) {
          res.push(SessionDao.readSessionPlayer(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SessionDao playersOf failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async finishSession(sessionId: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      store.beginTransaction();
      let mode: number = 0;
      let direction: number = 0;
      const srs: relationalStore.ResultSet = await store.querySql(
        'SELECT mode, direction FROM game_session WHERE id = ?', [sessionId]);
      try {
        if (srs.goToNextRow()) {
          mode = srs.getLong(srs.getColumnIndex('mode'));
          direction = srs.getLong(srs.getColumnIndex('direction'));
        }
      } finally {
        srs.close();
      }
      const players: SessionPlayer[] = [];
      const prs: relationalStore.ResultSet = await store.querySql(
        'SELECT ' + PLAYER_COLUMNS + ' FROM session_player WHERE session_id = ? ORDER BY id ASC', [sessionId]);
      try {
        while (prs.goToNextRow()) {
          players.push(SessionDao.readSessionPlayer(prs));
        }
      } finally {
        prs.close();
      }
      if (mode === 0) {
        let hasBest: boolean = false;
        let best: number = 0;
        for (let i: number = 0; i < players.length; i++) {
          const total: number = players[i].total;
          if (!hasBest || (direction === 1 ? total < best : total > best)) {
            best = total;
            hasBest = true;
          }
        }
        if (hasBest) {
          for (let i: number = 0; i < players.length; i++) {
            if (players[i].total === best) {
              await store.executeSql(
                'UPDATE session_player SET wins = wins + 1 WHERE session_id = ? AND player_id = ?',
                [sessionId, players[i].playerId]);
            }
          }
        }
      } else {
        for (let i: number = 0; i < players.length; i++) {
          await store.executeSql(
            'UPDATE session_player SET wins = (SELECT COUNT(*) FROM score_entry ' +
            'WHERE session_id = ? AND player_id = ? AND is_win = 1) ' +
            'WHERE session_id = ? AND player_id = ?',
            [sessionId, players[i].playerId, sessionId, players[i].playerId]);
        }
      }
      const vb: relationalStore.ValuesBucket = {
        'status': 1,
        'ended_at': todayStr() + ' ' + nowHHmm()
      };
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('game_session');
      pred.equalTo('id', sessionId);
      const rows: number = await store.update(vb, pred);
      store.commit();
      return rows;
    } catch (e) {
      console.error('SessionDao finishSession failed: ' + JSON.stringify(e));
      try {
        DbHelper.getInstance().getStore().rollBack();
      } catch (re) {
        console.error('SessionDao finishSession rollBack failed: ' + JSON.stringify(re));
      }
      return 0;
    }
  }

  static async deleteSession(sessionId: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      store.beginTransaction();
      await store.executeSql('DELETE FROM score_entry WHERE session_id = ?', [sessionId]);
      await store.executeSql('DELETE FROM round_log WHERE session_id = ?', [sessionId]);
      await store.executeSql('DELETE FROM session_player WHERE session_id = ?', [sessionId]);
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('game_session');
      pred.equalTo('id', sessionId);
      const rows: number = await store.delete(pred);
      store.commit();
      return rows;
    } catch (e) {
      console.error('SessionDao deleteSession failed: ' + JSON.stringify(e));
      try {
        DbHelper.getInstance().getStore().rollBack();
      } catch (re) {
        console.error('SessionDao deleteSession rollBack failed: ' + JSON.stringify(re));
      }
      return 0;
    }
  }

  static async countRunning(): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT COUNT(*) AS c FROM game_session WHERE status = 0');
      let count: number = 0;
      try {
        if (rs.goToNextRow()) {
          count = rs.getLong(rs.getColumnIndex('c'));
        }
      } finally {
        rs.close();
      }
      return count;
    } catch (e) {
      console.error('SessionDao countRunning failed: ' + JSON.stringify(e));
      return 0;
    }
  }
}
