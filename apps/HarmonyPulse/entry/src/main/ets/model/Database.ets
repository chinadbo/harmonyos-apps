import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';

const DB_NAME: string = 'harmony_pulse.db';
const DB_VERSION: number = 1;

const SQL_CREATE_BP: string =
  'CREATE TABLE IF NOT EXISTS bp_records (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  'systolic INTEGER NOT NULL, ' +
  'diastolic INTEGER NOT NULL, ' +
  'heart_rate INTEGER, ' +
  'measure_time INTEGER NOT NULL, ' +
  'note TEXT, ' +
  'created_at INTEGER NOT NULL)';

const SQL_CREATE_SUGAR: string =
  'CREATE TABLE IF NOT EXISTS sugar_records (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  'value REAL NOT NULL, ' +
  'phase INTEGER NOT NULL DEFAULT 0, ' +
  'measure_time INTEGER NOT NULL, ' +
  'note TEXT, ' +
  'created_at INTEGER NOT NULL)';

const SQL_CREATE_WEIGHT: string =
  'CREATE TABLE IF NOT EXISTS weight_records (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  'value REAL NOT NULL, ' +
  'measure_time INTEGER NOT NULL, ' +
  'note TEXT, ' +
  'created_at INTEGER NOT NULL)';

const SQL_INDEX_BP: string = 'CREATE INDEX IF NOT EXISTS idx_bp_time ON bp_records (measure_time)';
const SQL_INDEX_SUGAR: string = 'CREATE INDEX IF NOT EXISTS idx_sugar_time ON sugar_records (measure_time)';
const SQL_INDEX_WEIGHT: string = 'CREATE INDEX IF NOT EXISTS idx_weight_time ON weight_records (measure_time)';

/**
 * RDB singleton. A shared initPromise prevents concurrent double-open while
 * init() is in flight; a failed init resets the promise so a later call retries.
 */
export class Database {
  private static store: relationalStore.RdbStore | null = null;
  private static initPromise: Promise<relationalStore.RdbStore> | null = null;
  private static context: common.UIAbilityContext | null = null;

  static setContext(context: common.UIAbilityContext): void {
    Database.context = context;
  }

  static getContext(): common.UIAbilityContext {
    if (Database.context === null) {
      throw new Error('Database context is not initialized');
    }
    return Database.context;
  }

  static init(context: common.UIAbilityContext): Promise<relationalStore.RdbStore> {
    Database.context = context;
    if (Database.store !== null) {
      return Promise.resolve(Database.store);
    }
    let pending: Promise<relationalStore.RdbStore> | null = Database.initPromise;
    if (pending === null) {
      pending = Database.doInit(context);
      Database.initPromise = pending;
    }
    return pending;
  }

  static async getStore(): Promise<relationalStore.RdbStore> {
    if (Database.store !== null) {
      return Database.store;
    }
    try {
      let pending: Promise<relationalStore.RdbStore> | null = Database.initPromise;
      if (pending === null) {
        if (Database.context === null) {
          throw new Error('Database is not initialized, call Database.init(context) first');
        }
        pending = Database.doInit(Database.context);
        Database.initPromise = pending;
      }
      return await pending;
    } catch (err) {
      // Reset so a later call can retry a failed open.
      Database.initPromise = null;
      const e = err as Error;
      console.error(`[Database] getStore failed: ${e.message}`);
      throw e;
    }
  }

  private static async doInit(context: common.UIAbilityContext): Promise<relationalStore.RdbStore> {
    try {
      const storeConfig: relationalStore.StoreConfig = {
        name: DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      };
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, storeConfig);
      // Tables use IF NOT EXISTS so re-running on an existing DB is safe (migration-friendly).
      await store.executeSql(SQL_CREATE_BP);
      await store.executeSql(SQL_CREATE_SUGAR);
      await store.executeSql(SQL_CREATE_WEIGHT);
      await store.executeSql(SQL_INDEX_BP);
      await store.executeSql(SQL_INDEX_SUGAR);
      await store.executeSql(SQL_INDEX_WEIGHT);
      if (store.version < DB_VERSION) {
        store.version = DB_VERSION;
      }
      Database.store = store;
      return store;
    } catch (err) {
      const e = err as Error;
      console.error(`[Database] init failed: ${e.message}`);
      throw e;
    }
  }
}
