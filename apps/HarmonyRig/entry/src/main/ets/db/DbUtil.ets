import relationalStore from "@ohos.data.relationalStore";
import common from "@ohos.app.ability.common";

const SQL_CREATE_RIG: string = "CREATE TABLE IF NOT EXISTS rig (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "name TEXT NOT NULL DEFAULT '', " +
  "purpose TEXT NOT NULL DEFAULT '', " +
  "budget REAL NOT NULL DEFAULT 0, " +
  "status TEXT NOT NULL DEFAULT '', " +
  "notes TEXT NOT NULL DEFAULT '', " +
  "created_at INTEGER NOT NULL DEFAULT 0)";

const SQL_CREATE_PART: string = "CREATE TABLE IF NOT EXISTS part (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "rig_id INTEGER NOT NULL DEFAULT 0, " +
  "category TEXT NOT NULL DEFAULT '', " +
  "name TEXT NOT NULL DEFAULT '', " +
  "brand TEXT NOT NULL DEFAULT '', " +
  "price REAL NOT NULL DEFAULT 0, " +
  "qty INTEGER NOT NULL DEFAULT 1, " +
  "tdp REAL NOT NULL DEFAULT 0, " +
  "socket TEXT NOT NULL DEFAULT '', " +
  "mem_gen TEXT NOT NULL DEFAULT '', " +
  "form_factor TEXT NOT NULL DEFAULT '', " +
  "watt REAL NOT NULL DEFAULT 0, " +
  "notes TEXT NOT NULL DEFAULT '', " +
  "created_at INTEGER NOT NULL DEFAULT 0)";

const SQL_CREATE_IDX_RIG_STATUS: string = "CREATE INDEX IF NOT EXISTS idx_rig_status ON rig(status)";
const SQL_CREATE_IDX_PART_RIG: string = "CREATE INDEX IF NOT EXISTS idx_part_rig ON part(rig_id)";
const SQL_CREATE_IDX_PART_CATEGORY: string = "CREATE INDEX IF NOT EXISTS idx_part_category ON part(category)";

export class DbUtil {
  private static instance: DbUtil | null = null;
  private store: relationalStore.RdbStore | null = null;
  private inited: boolean = false;

  static getInstance(): DbUtil {
    if (DbUtil.instance === null) {
      DbUtil.instance = new DbUtil();
    }
    return DbUtil.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.inited) {
      return;
    }
    try {
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, {
        name: "rig.db",
        securityLevel: relationalStore.SecurityLevel.S1
      });
      await store.executeSql(SQL_CREATE_RIG);
      await store.executeSql(SQL_CREATE_PART);
      await store.executeSql(SQL_CREATE_IDX_RIG_STATUS);
      await store.executeSql(SQL_CREATE_IDX_PART_RIG);
      await store.executeSql(SQL_CREATE_IDX_PART_CATEGORY);
      this.store = store;
      this.inited = true;
    } catch (e) {
      console.error("DbUtil.init failed: " + JSON.stringify(e));
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error("DbUtil not inited");
    }
    return this.store;
  }

  async exec(sql: string): Promise<void> {
    try {
      await this.getStore().executeSql(sql);
    } catch (e) {
      console.error("DbUtil.exec failed: " + JSON.stringify(e));
    }
  }

  async execArgs(sql: string, args: Array<relationalStore.ValueType>): Promise<void> {
    try {
      await this.getStore().executeSql(sql, args);
    } catch (e) {
      console.error("DbUtil.execArgs failed: " + JSON.stringify(e));
    }
  }

  async insert(table: string, values: relationalStore.ValuesBucket): Promise<number> {
    return await this.getStore().insert(table, values);
  }

  async query(sql: string, args: Array<relationalStore.ValueType>): Promise<relationalStore.ResultSet> {
    return await this.getStore().querySql(sql, args);
  }

  async update(values: relationalStore.ValuesBucket,
    pred: relationalStore.RdbPredicates): Promise<number> {
    return await this.getStore().update(values, pred);
  }

  async remove(pred: relationalStore.RdbPredicates): Promise<number> {
    return await this.getStore().delete(pred);
  }
}
