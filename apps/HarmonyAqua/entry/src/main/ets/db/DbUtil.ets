import relationalStore from "@ohos.data.relationalStore";
import common from "@ohos.app.ability.common";

export class DbUtil {
  private static instance: DbUtil | null = null;
  private store: relationalStore.RdbStore | null = null;
  private inited: boolean = false;

  private static readonly DDL: string[] = [
    "CREATE TABLE IF NOT EXISTS tank (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, type TEXT NOT NULL, capacity_l REAL NOT NULL DEFAULT 0, setup_date TEXT, filter_type TEXT, substrate TEXT, co2 INTEGER DEFAULT 0, light_hours REAL DEFAULT 0, target_temp REAL DEFAULT 25, change_cycle INTEGER DEFAULT 7, notes TEXT, created_at INTEGER)",
    "CREATE TABLE IF NOT EXISTS param_log (id INTEGER PRIMARY KEY AUTOINCREMENT, tank_id INTEGER NOT NULL, log_date TEXT NOT NULL, temperature REAL, ph REAL, ammonia REAL, nitrite REAL, nitrate REAL, gh REAL, kh REAL, salinity REAL, note TEXT, created_at INTEGER)",
    "CREATE TABLE IF NOT EXISTS fish (id INTEGER PRIMARY KEY AUTOINCREMENT, tank_id INTEGER NOT NULL, species_id TEXT, species_name TEXT, nickname TEXT, count INTEGER DEFAULT 1, add_date TEXT, status TEXT, note TEXT, created_at INTEGER)",
    "CREATE TABLE IF NOT EXISTS maint_log (id INTEGER PRIMARY KEY AUTOINCREMENT, tank_id INTEGER NOT NULL, kind TEXT, m_date TEXT, minutes INTEGER DEFAULT 0, note TEXT, created_at INTEGER)",
    "CREATE INDEX IF NOT EXISTS idx_tank_type ON tank(type)",
    "CREATE INDEX IF NOT EXISTS idx_param_tank ON param_log(tank_id)",
    "CREATE INDEX IF NOT EXISTS idx_fish_tank ON fish(tank_id)",
    "CREATE INDEX IF NOT EXISTS idx_maint_tank ON maint_log(tank_id)"
  ];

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
    const config: relationalStore.StoreConfig = {
      name: "aqua.db",
      securityLevel: relationalStore.SecurityLevel.S1
    };
    const store = await relationalStore.getRdbStore(context, config);
    for (let i = 0; i < DbUtil.DDL.length; i++) {
      await store.executeSql(DbUtil.DDL[i]);
    }
    this.store = store;
    this.inited = true;
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error("DbUtil not inited");
    }
    return this.store;
  }
}
