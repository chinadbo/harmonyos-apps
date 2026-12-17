import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

const CREATE_JOB: string = `CREATE TABLE IF NOT EXISTS job (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  company TEXT DEFAULT '',
  title TEXT DEFAULT '',
  city TEXT DEFAULT '',
  salary_min REAL DEFAULT 0,
  salary_max REAL DEFAULT 0,
  months_per_year INTEGER DEFAULT 13,
  source TEXT DEFAULT '',
  stage INTEGER DEFAULT 0,
  priority INTEGER DEFAULT 0,
  applied_date TEXT DEFAULT '',
  note TEXT DEFAULT ''
)`;

const CREATE_INTERVIEW: string = `CREATE TABLE IF NOT EXISTS interview (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  job_id INTEGER DEFAULT 0,
  round INTEGER DEFAULT 0,
  date TEXT DEFAULT '',
  time TEXT DEFAULT '',
  mode INTEGER DEFAULT 0,
  interviewer TEXT DEFAULT '',
  duration_min INTEGER DEFAULT 60,
  rating INTEGER DEFAULT 0,
  feedback TEXT DEFAULT ''
)`;

const CREATE_OFFER: string = `CREATE TABLE IF NOT EXISTS offer (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  job_id INTEGER DEFAULT 0,
  salary_month REAL DEFAULT 0,
  months_per_year INTEGER DEFAULT 0,
  bonus REAL DEFAULT 0,
  stock_per_year REAL DEFAULT 0,
  city TEXT DEFAULT '',
  city_factor REAL DEFAULT 0,
  score_growth INTEGER DEFAULT 0,
  score_stable INTEGER DEFAULT 0,
  deadline TEXT DEFAULT '',
  status INTEGER DEFAULT 0,
  note TEXT DEFAULT ''
)`;

const CREATE_RESUME: string = `CREATE TABLE IF NOT EXISTS resume (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  version TEXT DEFAULT '',
  title TEXT DEFAULT '',
  updated_date TEXT DEFAULT '',
  summary TEXT DEFAULT '',
  used_count INTEGER DEFAULT 0
)`;

const CREATE_STAGE_LOG: string = `CREATE TABLE IF NOT EXISTS stage_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  job_id INTEGER DEFAULT 0,
  from_stage INTEGER DEFAULT 0,
  to_stage INTEGER DEFAULT 0,
  date TEXT DEFAULT '',
  note TEXT DEFAULT ''
)`;

const CREATE_TASK: string = `CREATE TABLE IF NOT EXISTS task (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  job_id INTEGER DEFAULT 0,
  title TEXT DEFAULT '',
  due_date TEXT DEFAULT '',
  done INTEGER DEFAULT 0,
  note TEXT DEFAULT ''
)`;

const CREATE_INDEXES: string[] = [
  'CREATE INDEX IF NOT EXISTS idx_job_stage ON job(stage)',
  'CREATE INDEX IF NOT EXISTS idx_interview_job ON interview(job_id)',
  'CREATE INDEX IF NOT EXISTS idx_interview_date ON interview(date)',
  'CREATE INDEX IF NOT EXISTS idx_offer_job ON offer(job_id)',
  'CREATE INDEX IF NOT EXISTS idx_task_due ON task(due_date)',
  'CREATE INDEX IF NOT EXISTS idx_log_job ON stage_log(job_id)'
];

export class DbHelper {
  private static instance: DbHelper = new DbHelper();
  private store: relationalStore.RdbStore | null = null;

  private constructor() {
  }

  static getInstance(): DbHelper {
    return DbHelper.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    try {
      const config: relationalStore.StoreConfig = {
        name: 'offer.db',
        securityLevel: relationalStore.SecurityLevel.S1
      };
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
      await store.executeSql(CREATE_JOB);
      await store.executeSql(CREATE_INTERVIEW);
      await store.executeSql(CREATE_OFFER);
      await store.executeSql(CREATE_RESUME);
      await store.executeSql(CREATE_STAGE_LOG);
      await store.executeSql(CREATE_TASK);
      for (let i = 0; i < CREATE_INDEXES.length; i++) {
        await store.executeSql(CREATE_INDEXES[i]);
      }
      this.store = store;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`DbHelper init failed: ${err.code} ${err.message}`);
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbHelper not initialized');
    }
    return this.store;
  }
}
