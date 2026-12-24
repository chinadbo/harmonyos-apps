import relationalStore from "@ohos.data.relationalStore";
import common from "@ohos.app.ability.common";

const DB_NAME: string = "knit.db";

const SQL_CREATE_PROJECT: string = "CREATE TABLE IF NOT EXISTS project (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "name TEXT NOT NULL, " +
  "craft_type TEXT NOT NULL DEFAULT '毛衣', " +
  "status TEXT NOT NULL DEFAULT '进行中', " +
  "needle_size TEXT DEFAULT '', " +
  "gauge_stitches REAL NOT NULL DEFAULT 0, " +
  "gauge_rows REAL NOT NULL DEFAULT 0, " +
  "cast_on INTEGER NOT NULL DEFAULT 0, " +
  "target_rows INTEGER NOT NULL DEFAULT 0, " +
  "current_rows INTEGER NOT NULL DEFAULT 0, " +
  "section_goal INTEGER NOT NULL DEFAULT 0, " +
  "yarn_id INTEGER NOT NULL DEFAULT 0, " +
  "color_theme TEXT DEFAULT '', " +
  "notes TEXT DEFAULT '', " +
  "started_at INTEGER NOT NULL DEFAULT 0, " +
  "finished_at INTEGER NOT NULL DEFAULT 0, " +
  "created_at INTEGER NOT NULL" +
  ")";

const SQL_CREATE_YARN: string = "CREATE TABLE IF NOT EXISTS yarn (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "brand TEXT NOT NULL DEFAULT '', " +
  "color_code TEXT NOT NULL DEFAULT '', " +
  "color_name TEXT NOT NULL DEFAULT '', " +
  "material TEXT NOT NULL DEFAULT '羊毛', " +
  "weight_g REAL NOT NULL DEFAULT 0, " +
  "length_m REAL NOT NULL DEFAULT 0, " +
  "remaining_g REAL NOT NULL DEFAULT 0, " +
  "needle_suggest TEXT NOT NULL DEFAULT '', " +
  "price REAL NOT NULL DEFAULT 0, " +
  "purchase_date TEXT NOT NULL DEFAULT '', " +
  "swatch_color TEXT NOT NULL DEFAULT '#8A6D3B', " +
  "note TEXT NOT NULL DEFAULT '', " +
  "created_at INTEGER NOT NULL" +
  ")";

const SQL_CREATE_COUNTER_LOG: string = "CREATE TABLE IF NOT EXISTS counter_log (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "project_id INTEGER NOT NULL, " +
  "delta INTEGER NOT NULL DEFAULT 0, " +
  "rows_after INTEGER NOT NULL DEFAULT 0, " +
  "day TEXT NOT NULL DEFAULT '', " +
  "created_at INTEGER NOT NULL" +
  ")";

const SQL_INDEX_PROJECT_STATUS: string = "CREATE INDEX IF NOT EXISTS idx_project_status ON project(status)";
const SQL_INDEX_LOG_PROJECT_DAY: string = "CREATE INDEX IF NOT EXISTS idx_log_project_day ON counter_log(project_id, day)";
const SQL_INDEX_YARN_MATERIAL: string = "CREATE INDEX IF NOT EXISTS idx_yarn_material ON yarn(material)";

export class DbUtil {
  private static instance: DbUtil | null = null;
  private store: relationalStore.RdbStore | null = null;
  private inited: boolean = false;

  private constructor() {
  }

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
      const config: relationalStore.StoreConfig = {
        name: DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      };
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
      await store.executeSql(SQL_CREATE_PROJECT);
      await store.executeSql(SQL_CREATE_YARN);
      await store.executeSql(SQL_CREATE_COUNTER_LOG);
      await store.executeSql(SQL_INDEX_PROJECT_STATUS);
      await store.executeSql(SQL_INDEX_LOG_PROJECT_DAY);
      await store.executeSql(SQL_INDEX_YARN_MATERIAL);
      this.store = store;
      this.inited = true;
    } catch (e) {
      const err = e as Error;
      console.error("[DbUtil] init failed: " + err.message);
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error("DbUtil not inited");
    }
    return this.store;
  }

  async exec(sql: string, args: Array<relationalStore.ValueType> = []): Promise<void> {
    try {
      await this.getStore().executeSql(sql, args);
    } catch (e) {
      const err = e as Error;
      console.error("[DbUtil] exec failed: " + err.message);
    }
  }

  async insert(table: string, values: relationalStore.ValuesBucket): Promise<number> {
    try {
      const lineId: number = await this.getStore().insert(table, values);
      return lineId;
    } catch (e) {
      const err = e as Error;
      console.error("[DbUtil] insert failed: " + err.message);
      return -1;
    }
  }

  async query(sql: string, args: Array<relationalStore.ValueType>): Promise<relationalStore.ResultSet> {
    return await this.getStore().querySql(sql, args);
  }

  async update(values: relationalStore.ValuesBucket, table: string, cond: string, args: Array<relationalStore.ValueType>): Promise<number> {
    try {
      const store: relationalStore.RdbStore = this.getStore();
      const keys: string[] = Object.keys(values);
      const sets: string[] = [];
      const bindArgs: Array<relationalStore.ValueType> = [];
      for (const key of keys) {
        sets.push(key + " = ?");
        bindArgs.push(values[key]);
      }
      for (const arg of args) {
        bindArgs.push(arg);
      }
      const sql: string = "UPDATE " + table + " SET " + sets.join(", ") + " WHERE " + cond;
      await store.executeSql(sql, bindArgs);
      return await this.readChanges(store);
    } catch (e) {
      const err = e as Error;
      console.error("[DbUtil] update failed: " + err.message);
      return 0;
    }
  }

  async remove(table: string, cond: string, args: Array<relationalStore.ValueType>): Promise<number> {
    try {
      const store: relationalStore.RdbStore = this.getStore();
      const sql: string = "DELETE FROM " + table + " WHERE " + cond;
      await store.executeSql(sql, args);
      return await this.readChanges(store);
    } catch (e) {
      const err = e as Error;
      console.error("[DbUtil] remove failed: " + err.message);
      return 0;
    }
  }

  private async readChanges(store: relationalStore.RdbStore): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await store.querySql("SELECT changes() AS n");
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex("n"));
      }
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }
}
