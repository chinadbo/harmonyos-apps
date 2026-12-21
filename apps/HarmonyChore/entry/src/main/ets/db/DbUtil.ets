import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';

export class DbUtil {
  private static store: relationalStore.RdbStore | null = null;

  static readonly SQL_MEMBER: string =
    'CREATE TABLE IF NOT EXISTS member (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'name TEXT NOT NULL, ' +
      'color TEXT NOT NULL, ' +
      'active INTEGER NOT NULL DEFAULT 1, ' +
      'created_at INTEGER NOT NULL' +
    ')';

  static readonly SQL_CHORE: string =
    'CREATE TABLE IF NOT EXISTS chore (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'title TEXT NOT NULL, ' +
      'icon TEXT NOT NULL DEFAULT \'🧹\', ' +
      'frequency TEXT NOT NULL, ' +
      'times INTEGER NOT NULL DEFAULT 1, ' +
      'per_days INTEGER NOT NULL DEFAULT 1, ' +
      'category TEXT NOT NULL, ' +
      'active INTEGER NOT NULL DEFAULT 1, ' +
      'created_at INTEGER NOT NULL' +
    ')';

  static readonly SQL_CHORE_LOG: string =
    'CREATE TABLE IF NOT EXISTS chore_log (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'chore_id INTEGER NOT NULL, ' +
      'member_id INTEGER NOT NULL, ' +
      'done_at INTEGER NOT NULL, ' +
      'date_str TEXT NOT NULL, ' +
      'skipped INTEGER NOT NULL DEFAULT 0, ' +
      'reason TEXT DEFAULT \'\'' +
    ')';

  static readonly SQL_IDX_DATE: string = 'CREATE INDEX IF NOT EXISTS idx_log_date ON chore_log(date_str)';
  static readonly SQL_IDX_MEMBER: string = 'CREATE INDEX IF NOT EXISTS idx_log_member ON chore_log(member_id)';

  static async init(context: common.Context): Promise<void> {
    if (DbUtil.store !== null) {
      return;
    }
    const config: relationalStore.StoreConfig = {
      name: 'harmonychore.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
    await store.executeSql(DbUtil.SQL_MEMBER);
    await store.executeSql(DbUtil.SQL_CHORE);
    await store.executeSql(DbUtil.SQL_CHORE_LOG);
    await store.executeSql(DbUtil.SQL_IDX_DATE);
    await store.executeSql(DbUtil.SQL_IDX_MEMBER);
    DbUtil.store = store;
  }

  static getStore(): relationalStore.RdbStore {
    if (DbUtil.store === null) {
      throw new Error('DbUtil not initialized');
    }
    return DbUtil.store;
  }

  static isReady(): boolean {
    return DbUtil.store !== null;
  }

  static async execute(sql: string, args: Array<relationalStore.ValueType> = []): Promise<void> {
    await DbUtil.getStore().executeSql(sql, args);
  }

  static async query(sql: string, args: Array<relationalStore.ValueType> = []): Promise<relationalStore.ResultSet> {
    return await DbUtil.getStore().querySql(sql, args);
  }
}
