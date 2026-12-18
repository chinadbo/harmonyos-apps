import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';

const SQL_CREATE_FAVORITE: string =
  'CREATE TABLE IF NOT EXISTS favorite (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  "scene_id TEXT NOT NULL DEFAULT '', " +
  "date TEXT NOT NULL DEFAULT '')";

const SQL_CREATE_KIT_ITEM: string =
  'CREATE TABLE IF NOT EXISTS kit_item (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  "name TEXT NOT NULL DEFAULT '', " +
  'quantity REAL NOT NULL DEFAULT 0, ' +
  "unit TEXT NOT NULL DEFAULT '', " +
  "expire_date TEXT NOT NULL DEFAULT '', " +
  "location TEXT NOT NULL DEFAULT '', " +
  'checked INTEGER NOT NULL DEFAULT 0)';

const SQL_CREATE_DRILL_LOG: string =
  'CREATE TABLE IF NOT EXISTS drill_log (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  'target INTEGER NOT NULL DEFAULT 0, ' +
  'bpm INTEGER NOT NULL DEFAULT 110, ' +
  'duration_sec INTEGER NOT NULL DEFAULT 0, ' +
  'press_count INTEGER NOT NULL DEFAULT 0, ' +
  'cycles INTEGER NOT NULL DEFAULT 0, ' +
  "date TEXT NOT NULL DEFAULT '', " +
  "time TEXT NOT NULL DEFAULT '')";

const SQL_CREATE_CONTACT: string =
  'CREATE TABLE IF NOT EXISTS contact (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  "name TEXT NOT NULL DEFAULT '', " +
  "relation TEXT NOT NULL DEFAULT '', " +
  "phone TEXT NOT NULL DEFAULT '', " +
  'primary_flag INTEGER NOT NULL DEFAULT 0)';

const SQL_CREATE_INDEXES: string[] = [
  'CREATE INDEX IF NOT EXISTS idx_fav_scene ON favorite(scene_id)',
  'CREATE INDEX IF NOT EXISTS idx_kit_expire ON kit_item(expire_date)',
  'CREATE INDEX IF NOT EXISTS idx_drill_date ON drill_log(date)',
  'CREATE INDEX IF NOT EXISTS idx_contact_primary ON contact(primary_flag)'
];

export class DbHelper {
  private static instance: DbHelper | null = null;
  private store: relationalStore.RdbStore | null = null;

  private constructor() {
  }

  static getInstance(): DbHelper {
    if (DbHelper.instance === null) {
      DbHelper.instance = new DbHelper();
    }
    return DbHelper.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    try {
      const config: relationalStore.StoreConfig = {
        name: 'aid.db',
        securityLevel: relationalStore.SecurityLevel.S1
      };
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
      this.store = store;
      await store.executeSql(SQL_CREATE_FAVORITE);
      await store.executeSql(SQL_CREATE_KIT_ITEM);
      await store.executeSql(SQL_CREATE_DRILL_LOG);
      await store.executeSql(SQL_CREATE_CONTACT);
      for (let i: number = 0; i < SQL_CREATE_INDEXES.length; i++) {
        await store.executeSql(SQL_CREATE_INDEXES[i]);
      }
    } catch (err) {
      console.error('[DbHelper] init: ' + JSON.stringify(err));
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbHelper not initialized');
    }
    return this.store;
  }

  async clearAll(): Promise<void> {
    try {
      await this.getStore().executeSql('DELETE FROM favorite');
      await this.getStore().executeSql('DELETE FROM kit_item');
      await this.getStore().executeSql('DELETE FROM drill_log');
      await this.getStore().executeSql('DELETE FROM contact');
    } catch (err) {
      console.error('[DbHelper] clearAll: ' + JSON.stringify(err));
      throw err;
    }
  }
}
