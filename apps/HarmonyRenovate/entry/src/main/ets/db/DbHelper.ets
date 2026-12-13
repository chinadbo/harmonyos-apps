import relationalStore from '@ohos.relationalStore'
import common from '@ohos.app.ability.common'
import { BusinessError } from '@ohos.base'

const SQL_CREATE_PROJECT: string =
  "CREATE TABLE IF NOT EXISTS project (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "name TEXT DEFAULT '', " +
  "start_date TEXT DEFAULT '', " +
  "end_date TEXT DEFAULT '', " +
  "total_budget REAL DEFAULT 0, " +
  "area REAL DEFAULT 0, " +
  "note TEXT DEFAULT '')"

const SQL_CREATE_STAGE: string =
  "CREATE TABLE IF NOT EXISTS stage (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "name TEXT DEFAULT '', " +
  "seq INTEGER DEFAULT 0, " +
  "plan_start TEXT DEFAULT '', " +
  "plan_end TEXT DEFAULT '', " +
  "actual_end TEXT DEFAULT '', " +
  "progress INTEGER DEFAULT 0, " +
  "status INTEGER DEFAULT 0, " +
  "budget_est REAL DEFAULT 0, " +
  "note TEXT DEFAULT '')"

const SQL_CREATE_BUDGET: string =
  "CREATE TABLE IF NOT EXISTS budget_item (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "space TEXT DEFAULT '', " +
  "category TEXT DEFAULT '', " +
  "name TEXT DEFAULT '', " +
  "planned REAL DEFAULT 0, " +
  "actual REAL DEFAULT 0, " +
  "paid INTEGER DEFAULT 0, " +
  "pay_node TEXT DEFAULT '', " +
  "date TEXT DEFAULT '')"

const SQL_CREATE_MATERIAL: string =
  "CREATE TABLE IF NOT EXISTS material (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "name TEXT DEFAULT '', " +
  "brand TEXT DEFAULT '', " +
  "spec TEXT DEFAULT '', " +
  "space TEXT DEFAULT '', " +
  "qty REAL DEFAULT 0, " +
  "unit TEXT DEFAULT '', " +
  "unit_price REAL DEFAULT 0, " +
  "total_price REAL DEFAULT 0, " +
  "status INTEGER DEFAULT 0, " +
  "arrive_date TEXT DEFAULT '', " +
  "note TEXT DEFAULT '')"

const SQL_CREATE_INSPECTION: string =
  "CREATE TABLE IF NOT EXISTS inspection (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "stage_id INTEGER DEFAULT 0, " +
  "title TEXT DEFAULT '', " +
  "checked INTEGER DEFAULT 0, " +
  "passed INTEGER DEFAULT 0, " +
  "note TEXT DEFAULT '', " +
  "check_date TEXT DEFAULT '', " +
  "photo_path TEXT DEFAULT '')"

const SQL_CREATE_PHOTO: string =
  "CREATE TABLE IF NOT EXISTS photo (" +
  "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
  "stage_id INTEGER DEFAULT 0, " +
  "path TEXT DEFAULT '', " +
  "taken_at TEXT DEFAULT '', " +
  "caption TEXT DEFAULT '')"

const SQL_INDEX_INSPECTION: string =
  "CREATE INDEX IF NOT EXISTS idx_insp_stage ON inspection(stage_id)"
const SQL_INDEX_PHOTO: string =
  "CREATE INDEX IF NOT EXISTS idx_photo_stage ON photo(stage_id)"
const SQL_INDEX_BUDGET: string =
  "CREATE INDEX IF NOT EXISTS idx_budget_space ON budget_item(space)"

export class DbHelper {
  private static instance: DbHelper | null = null
  private store: relationalStore.RdbStore | null = null

  static getInstance(): DbHelper {
    if (DbHelper.instance === null) {
      DbHelper.instance = new DbHelper()
    }
    return DbHelper.instance
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    try {
      if (this.store !== null) {
        return
      }
      const config: relationalStore.StoreConfig = {
        name: 'renovate.db',
        securityLevel: relationalStore.SecurityLevel.S1
      }
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config)
      await store.executeSql(SQL_CREATE_PROJECT)
      await store.executeSql(SQL_CREATE_STAGE)
      await store.executeSql(SQL_CREATE_BUDGET)
      await store.executeSql(SQL_CREATE_MATERIAL)
      await store.executeSql(SQL_CREATE_INSPECTION)
      await store.executeSql(SQL_CREATE_PHOTO)
      await store.executeSql(SQL_INDEX_INSPECTION)
      await store.executeSql(SQL_INDEX_PHOTO)
      await store.executeSql(SQL_INDEX_BUDGET)
      this.store = store
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[DbHelper] init failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbHelper has not been initialized, call init() first')
    }
    return this.store
  }
}
