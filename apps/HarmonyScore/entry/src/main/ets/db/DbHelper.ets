import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';

const SQL_CREATE_PLAYER: string =
  'CREATE TABLE IF NOT EXISTS player (' +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL DEFAULT '')";

const SQL_CREATE_GAME_SESSION: string =
  'CREATE TABLE IF NOT EXISTS game_session (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, template_id TEXT NOT NULL DEFAULT \'\', ' +
  "name TEXT NOT NULL DEFAULT '', mode INTEGER NOT NULL DEFAULT 0, direction INTEGER NOT NULL DEFAULT 0, " +
  'target_score INTEGER NOT NULL DEFAULT 0, status INTEGER NOT NULL DEFAULT 0, ' +
  "rounds_done INTEGER NOT NULL DEFAULT 0, started_at TEXT NOT NULL DEFAULT '', " +
  "ended_at TEXT NOT NULL DEFAULT '', note TEXT NOT NULL DEFAULT '')";

const SQL_CREATE_SESSION_PLAYER: string =
  'CREATE TABLE IF NOT EXISTS session_player (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, session_id INTEGER NOT NULL DEFAULT 0, ' +
  "player_id INTEGER NOT NULL DEFAULT 0, name TEXT NOT NULL DEFAULT '', " +
  "total INTEGER NOT NULL DEFAULT 0, wins INTEGER NOT NULL DEFAULT 0, " +
  'rounds INTEGER NOT NULL DEFAULT 0, active INTEGER NOT NULL DEFAULT 1)';

const SQL_CREATE_ROUND_LOG: string =
  'CREATE TABLE IF NOT EXISTS round_log (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, session_id INTEGER NOT NULL DEFAULT 0, ' +
  "round_no INTEGER NOT NULL DEFAULT 1, date TEXT NOT NULL DEFAULT '', " +
  "time TEXT NOT NULL DEFAULT '', note TEXT NOT NULL DEFAULT '')";

const SQL_CREATE_SCORE_ENTRY: string =
  'CREATE TABLE IF NOT EXISTS score_entry (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, round_id INTEGER NOT NULL DEFAULT 0, ' +
  'session_id INTEGER NOT NULL DEFAULT 0, player_id INTEGER NOT NULL DEFAULT 0, ' +
  "name TEXT NOT NULL DEFAULT '', score INTEGER NOT NULL DEFAULT 0, " +
  "is_win INTEGER NOT NULL DEFAULT 0, note TEXT NOT NULL DEFAULT '')";

const SQL_INDEXES: string[] = [
  'CREATE INDEX IF NOT EXISTS idx_sp_session ON session_player(session_id)',
  'CREATE INDEX IF NOT EXISTS idx_rl_session ON round_log(session_id)',
  'CREATE INDEX IF NOT EXISTS idx_se_round ON score_entry(round_id)',
  'CREATE INDEX IF NOT EXISTS idx_se_session ON score_entry(session_id)',
  'CREATE INDEX IF NOT EXISTS idx_player_name ON player(name)'
];

export class DbHelper {
  private static instance: DbHelper = new DbHelper();
  private store: relationalStore.RdbStore | null = null;
  private inited: boolean = false;

  static getInstance(): DbHelper {
    return DbHelper.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.inited) {
      return;
    }
    try {
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, {
        name: 'score.db',
        securityLevel: relationalStore.SecurityLevel.S1
      });
      this.store = store;
      await store.executeSql(SQL_CREATE_PLAYER);
      await store.executeSql(SQL_CREATE_GAME_SESSION);
      await store.executeSql(SQL_CREATE_SESSION_PLAYER);
      await store.executeSql(SQL_CREATE_ROUND_LOG);
      await store.executeSql(SQL_CREATE_SCORE_ENTRY);
      for (let i: number = 0; i < SQL_INDEXES.length; i++) {
        await store.executeSql(SQL_INDEXES[i]);
      }
      this.inited = true;
    } catch (e) {
      console.error('DbHelper init failed: ' + JSON.stringify(e));
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbHelper not initialized');
    }
    return this.store;
  }

  async exec(sql: string): Promise<void> {
    try {
      await this.getStore().executeSql(sql);
    } catch (e) {
      console.error('DbHelper exec failed: ' + JSON.stringify(e));
    }
  }
}
