import relationalStore from "@ohos.data.relationalStore";
import common from "@ohos.app.ability.common";

const SQL_CREATE_DIVE: string = `CREATE TABLE IF NOT EXISTS dive (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  dive_date TEXT,
  site_id INTEGER,
  site_name TEXT,
  entry_type TEXT,
  dive_type TEXT,
  max_depth REAL,
  avg_depth REAL,
  duration_min INTEGER,
  water_temp REAL,
  visibility REAL,
  start_bar REAL,
  end_bar REAL,
  tank_size_l REAL,
  gas_type TEXT,
  o2_percent INTEGER,
  suit_mm REAL,
  weight_kg REAL,
  buddy TEXT,
  rating INTEGER,
  notes TEXT,
  created_at INTEGER
)`;

const SQL_CREATE_SITE: string = `CREATE TABLE IF NOT EXISTS site (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  region TEXT,
  site_type TEXT,
  max_depth REAL,
  difficulty TEXT,
  best_season TEXT,
  hazards TEXT,
  access TEXT,
  notes TEXT,
  created_at INTEGER
)`;

const SQL_CREATE_GEAR: string = `CREATE TABLE IF NOT EXISTS gear (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  category TEXT,
  brand TEXT,
  purchase_date TEXT,
  service_interval INTEGER,
  last_service TEXT,
  note TEXT,
  created_at INTEGER
)`;

const SQL_IDX_DIVE_DATE: string = 'CREATE INDEX IF NOT EXISTS idx_dive_date ON dive(dive_date)';
const SQL_IDX_DIVE_SITE: string = 'CREATE INDEX IF NOT EXISTS idx_dive_site ON dive(site_id)';
const SQL_IDX_SITE_REGION: string = 'CREATE INDEX IF NOT EXISTS idx_site_region ON site(region)';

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
        name: 'dive.db',
        securityLevel: relationalStore.SecurityLevel.S1
      };
      const store = await relationalStore.getRdbStore(context, config);
      await store.executeSql(SQL_CREATE_DIVE);
      await store.executeSql(SQL_CREATE_SITE);
      await store.executeSql(SQL_CREATE_GEAR);
      await store.executeSql(SQL_IDX_DIVE_DATE);
      await store.executeSql(SQL_IDX_DIVE_SITE);
      await store.executeSql(SQL_IDX_SITE_REGION);
      this.store = store;
      this.inited = true;
    } catch (e) {
      console.error('DbUtil.init failed', e);
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbUtil not inited');
    }
    return this.store;
  }

  async exec(sql: string, args?: Array<relationalStore.ValueType>): Promise<void> {
    try {
      await this.getStore().executeSql(sql, args ?? []);
    } catch (e) {
      console.error('DbUtil.exec failed', e);
    }
  }

  async insert(table: string, values: relationalStore.ValuesBucket): Promise<number> {
    try {
      return await this.getStore().insert(table, values);
    } catch (e) {
      console.error('DbUtil.insert failed', e);
      return -1;
    }
  }

  async query(sql: string, args: Array<relationalStore.ValueType>): Promise<relationalStore.ResultSet> {
    return await this.getStore().querySql(sql, args);
  }

  async update(values: relationalStore.ValuesBucket, table: string, cond: string,
    args: Array<relationalStore.ValueType>): Promise<number> {
    try {
      const parts = cond.split(" = ?");
      const field: string = parts[0].trim();
      const predicates = new relationalStore.RdbPredicates(table);
      predicates.equalTo(field, args[0]);
      return await this.getStore().update(values, predicates);
    } catch (e) {
      console.error('DbUtil.update failed', e);
      return 0;
    }
  }

  async remove(table: string, cond: string, args: Array<relationalStore.ValueType>): Promise<number> {
    try {
      const parts = cond.split(" = ?");
      const field: string = parts[0].trim();
      const predicates = new relationalStore.RdbPredicates(table);
      predicates.equalTo(field, args[0]);
      return await this.getStore().delete(predicates);
    } catch (e) {
      console.error('DbUtil.remove failed', e);
      return 0;
    }
  }
}
