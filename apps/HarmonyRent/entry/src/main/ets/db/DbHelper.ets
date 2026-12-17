import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

const DB_NAME: string = 'rent.db';

const SQL_CREATE_PROPERTY: string =
  `CREATE TABLE IF NOT EXISTS property (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL DEFAULT '',
    address TEXT NOT NULL DEFAULT '',
    type TEXT NOT NULL DEFAULT '',
    note TEXT NOT NULL DEFAULT ''
  )`;

const SQL_CREATE_ROOM: string =
  `CREATE TABLE IF NOT EXISTS room (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    property_id INTEGER NOT NULL DEFAULT 0,
    name TEXT NOT NULL DEFAULT '',
    area REAL NOT NULL DEFAULT 0,
    rent REAL NOT NULL DEFAULT 0,
    status INTEGER NOT NULL DEFAULT 0,
    note TEXT NOT NULL DEFAULT ''
  )`;

const SQL_CREATE_LEASE: string =
  `CREATE TABLE IF NOT EXISTS lease (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    room_id INTEGER NOT NULL DEFAULT 0,
    tenant TEXT NOT NULL DEFAULT '',
    phone TEXT NOT NULL DEFAULT '',
    start_date TEXT NOT NULL DEFAULT '',
    end_date TEXT NOT NULL DEFAULT '',
    rent REAL NOT NULL DEFAULT 0,
    deposit REAL NOT NULL DEFAULT 0,
    cycle INTEGER NOT NULL DEFAULT 0,
    pay_day INTEGER NOT NULL DEFAULT 0,
    active INTEGER NOT NULL DEFAULT 0,
    note TEXT NOT NULL DEFAULT ''
  )`;

const SQL_CREATE_BILL: string =
  `CREATE TABLE IF NOT EXISTS bill (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    lease_id INTEGER NOT NULL DEFAULT 0,
    period TEXT NOT NULL DEFAULT '',
    due_date TEXT NOT NULL DEFAULT '',
    amount REAL NOT NULL DEFAULT 0,
    paid INTEGER NOT NULL DEFAULT 0,
    paid_date TEXT NOT NULL DEFAULT '',
    note TEXT NOT NULL DEFAULT ''
  )`;

const SQL_CREATE_METER: string =
  `CREATE TABLE IF NOT EXISTS meter (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    room_id INTEGER NOT NULL DEFAULT 0,
    kind INTEGER NOT NULL DEFAULT 0,
    period TEXT NOT NULL DEFAULT '',
    prev REAL NOT NULL DEFAULT 0,
    curr REAL NOT NULL DEFAULT 0,
    usage REAL NOT NULL DEFAULT 0,
    price REAL NOT NULL DEFAULT 0,
    cost REAL NOT NULL DEFAULT 0,
    date TEXT NOT NULL DEFAULT ''
  )`;

const SQL_CREATE_REPAIR: string =
  `CREATE TABLE IF NOT EXISTS repair (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    room_id INTEGER NOT NULL DEFAULT 0,
    title TEXT NOT NULL DEFAULT '',
    status INTEGER NOT NULL DEFAULT 0,
    cost REAL NOT NULL DEFAULT 0,
    report_date TEXT NOT NULL DEFAULT '',
    done_date TEXT NOT NULL DEFAULT '',
    note TEXT NOT NULL DEFAULT ''
  )`;

const SQL_CREATE_INDEXES: string[] = [
  'CREATE INDEX IF NOT EXISTS idx_room_property ON room(property_id)',
  'CREATE INDEX IF NOT EXISTS idx_lease_room ON lease(room_id)',
  'CREATE INDEX IF NOT EXISTS idx_bill_lease ON bill(lease_id)',
  'CREATE INDEX IF NOT EXISTS idx_meter_room ON meter(room_id)'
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
    if (this.store !== null) {
      return;
    }
    try {
      const config: relationalStore.StoreConfig = {
        name: DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      };
      this.store = await relationalStore.getRdbStore(context, config);
      await this.createTables();
    } catch (e) {
      const err = e as BusinessError;
      console.error(`DbHelper.init failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  getStore(): relationalStore.RdbStore {
    const current = this.store;
    if (current === null) {
      throw new Error('DbHelper is not initialized. Call init(context) first.');
    }
    return current;
  }

  private async createTables(): Promise<void> {
    const store = this.getStore();
    await store.executeSql(SQL_CREATE_PROPERTY);
    await store.executeSql(SQL_CREATE_ROOM);
    await store.executeSql(SQL_CREATE_LEASE);
    await store.executeSql(SQL_CREATE_BILL);
    await store.executeSql(SQL_CREATE_METER);
    await store.executeSql(SQL_CREATE_REPAIR);
    for (const sql of SQL_CREATE_INDEXES) {
      await store.executeSql(sql);
    }
  }
}
