import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';

export class DbHelper {
  private static instance: DbHelper | null = null;
  private store: relationalStore.RdbStore | null = null;

  static readonly SQL_GUEST: string =
    'CREATE TABLE IF NOT EXISTS guest (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'name TEXT NOT NULL, ' +
      'side INTEGER NOT NULL DEFAULT 0, ' +
      'relation TEXT NOT NULL DEFAULT \'\', ' +
      'rsvp INTEGER NOT NULL DEFAULT 0, ' +
      'companions INTEGER NOT NULL DEFAULT 0, ' +
      'gift REAL NOT NULL DEFAULT 0, ' +
      'table_id INTEGER NOT NULL DEFAULT -1, ' +
      'phone TEXT NOT NULL DEFAULT \'\', ' +
      'note TEXT NOT NULL DEFAULT \'\'' +
    ')';

  static readonly SQL_BUDGET: string =
    'CREATE TABLE IF NOT EXISTS budget_item (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'category TEXT NOT NULL, ' +
      'name TEXT NOT NULL, ' +
      'planned REAL NOT NULL DEFAULT 0, ' +
      'actual REAL NOT NULL DEFAULT 0, ' +
      'paid INTEGER NOT NULL DEFAULT 0, ' +
      'vendor TEXT NOT NULL DEFAULT \'\', ' +
      'note TEXT NOT NULL DEFAULT \'\'' +
    ')';

  static readonly SQL_TASK: string =
    'CREATE TABLE IF NOT EXISTS prep_task (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'title TEXT NOT NULL, ' +
      'stage INTEGER NOT NULL DEFAULT 0, ' +
      'done INTEGER NOT NULL DEFAULT 0, ' +
      'due_date TEXT NOT NULL DEFAULT \'\', ' +
      'note TEXT NOT NULL DEFAULT \'\', ' +
      'custom INTEGER NOT NULL DEFAULT 0' +
    ')';

  static readonly SQL_TABLE: string =
    'CREATE TABLE IF NOT EXISTS seat_table (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'name TEXT NOT NULL, ' +
      'capacity INTEGER NOT NULL DEFAULT 10, ' +
      'kind INTEGER NOT NULL DEFAULT 0' +
    ')';

  static readonly SQL_SETTING: string =
    'CREATE TABLE IF NOT EXISTS app_setting (' +
      'key TEXT PRIMARY KEY, ' +
      'value TEXT NOT NULL DEFAULT \'\'' +
    ')';

  static getInstance(): DbHelper {
    if (DbHelper.instance === null) {
      DbHelper.instance = new DbHelper();
    }
    return DbHelper.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.store !== null) {
      return;
    }
    const config: relationalStore.StoreConfig = {
      name: 'harmonyvow.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.store = await relationalStore.getRdbStore(context, config);
    await this.store.executeSql(DbHelper.SQL_GUEST);
    await this.store.executeSql(DbHelper.SQL_BUDGET);
    await this.store.executeSql(DbHelper.SQL_TASK);
    await this.store.executeSql(DbHelper.SQL_TABLE);
    await this.store.executeSql(DbHelper.SQL_SETTING);
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbHelper not initialized');
    }
    return this.store;
  }

  isReady(): boolean {
    return this.store !== null;
  }
}
