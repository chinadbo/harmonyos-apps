import relationalStore from "@ohos.data.relationalStore";
import common from "@ohos.app.ability.common";
import { BusinessError } from "@ohos.base";

export const SQL_CREATE_CASE: string = "CREATE TABLE IF NOT EXISTS labor_case (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "title TEXT, " +
  "company TEXT, " +
  "city TEXT, " +
  "type TEXT, " +
  "status TEXT, " +
  "start_date TEXT, " +
  "end_date TEXT, " +
  "monthly_salary REAL, " +
  "avg_city_wage REAL, " +
  "leave_type TEXT, " +
  "notes TEXT, " +
  "created_at INTEGER)";

export const SQL_CREATE_CLAIM: string = "CREATE TABLE IF NOT EXISTS claim (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "case_id INTEGER, " +
  "name TEXT, " +
  "category TEXT, " +
  "amount REAL, " +
  "note TEXT, " +
  "created_at INTEGER)";

export const SQL_CREATE_EVIDENCE: string = "CREATE TABLE IF NOT EXISTS evidence (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "case_id INTEGER, " +
  "name TEXT, " +
  "category TEXT, " +
  "obtained INTEGER, " +
  "note TEXT, " +
  "created_at INTEGER)";

export const SQL_CREATE_TIMELINE: string = "CREATE TABLE IF NOT EXISTS timeline (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "case_id INTEGER, " +
  "event_date TEXT, " +
  "title TEXT, " +
  "detail TEXT, " +
  "created_at INTEGER)";

export const SQL_CREATE_CALC: string = "CREATE TABLE IF NOT EXISTS calc_record (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "kind TEXT, " +
  "summary TEXT, " +
  "input_json TEXT, " +
  "output_json TEXT, " +
  "created_at INTEGER)";

export const SQL_CREATE_IDX_CASE_STATUS: string = "CREATE INDEX IF NOT EXISTS idx_case_status ON labor_case(status)";
export const SQL_CREATE_IDX_CLAIM_CASE: string = "CREATE INDEX IF NOT EXISTS idx_claim_case ON claim(case_id)";
export const SQL_CREATE_IDX_EVIDENCE_CASE: string = "CREATE INDEX IF NOT EXISTS idx_evidence_case ON evidence(case_id)";
export const SQL_CREATE_IDX_TIMELINE_CASE: string = "CREATE INDEX IF NOT EXISTS idx_timeline_case ON timeline(case_id)";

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
      const config: relationalStore.StoreConfig = {
        name: "clause.db",
        securityLevel: relationalStore.SecurityLevel.S1
      };
      this.store = await relationalStore.getRdbStore(context, config);
      await this.store.executeSql(SQL_CREATE_CASE);
      await this.store.executeSql(SQL_CREATE_CLAIM);
      await this.store.executeSql(SQL_CREATE_EVIDENCE);
      await this.store.executeSql(SQL_CREATE_TIMELINE);
      await this.store.executeSql(SQL_CREATE_CALC);
      await this.store.executeSql(SQL_CREATE_IDX_CASE_STATUS);
      await this.store.executeSql(SQL_CREATE_IDX_CLAIM_CASE);
      await this.store.executeSql(SQL_CREATE_IDX_EVIDENCE_CASE);
      await this.store.executeSql(SQL_CREATE_IDX_TIMELINE_CASE);
      this.inited = true;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`DbUtil.init failed: code=${e.code}, message=${e.message}`);
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error("DbUtil not initialized, call init() first");
    }
    return this.store;
  }

  async exec(sql: string, args?: Array<relationalStore.ValueType>): Promise<void> {
    const store = this.getStore();
    if (args === undefined) {
      await store.executeSql(sql);
    } else {
      await store.executeSql(sql, args);
    }
  }

  async insert(table: string, values: relationalStore.ValuesBucket): Promise<number> {
    try {
      return await this.getStore().insert(table, values);
    } catch (err) {
      const e = err as BusinessError;
      console.error(`DbUtil.insert ${table} failed: code=${e.code}, message=${e.message}`);
      return -1;
    }
  }

  async query(sql: string, args: Array<relationalStore.ValueType>): Promise<relationalStore.ResultSet> {
    return await this.getStore().querySql(sql, args);
  }

  async update(values: relationalStore.ValuesBucket, table: string, cond: string,
    args: Array<relationalStore.ValueType>): Promise<number> {
    const predicates = new relationalStore.RdbPredicates(table);
    predicates.equalTo(cond, args[0]);
    return await this.getStore().update(values, predicates);
  }

  async remove(table: string, cond: string, args: Array<relationalStore.ValueType>): Promise<number> {
    const predicates = new relationalStore.RdbPredicates(table);
    predicates.equalTo(cond, args[0]);
    return await this.getStore().delete(predicates);
  }

  async removeWhere(table: string, field: string, value: relationalStore.ValueType): Promise<number> {
    const predicates = new relationalStore.RdbPredicates(table);
    predicates.equalTo(field, value);
    return await this.getStore().delete(predicates);
  }

  async count(sql: string, args: Array<relationalStore.ValueType>): Promise<number> {
    const rs = await this.getStore().querySql(sql, args);
    try {
      if (rs.goToNextRow()) {
        return rs.getLong(0);
      }
      return 0;
    } finally {
      rs.close();
    }
  }
}
