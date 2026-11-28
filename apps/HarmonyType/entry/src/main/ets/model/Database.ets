import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';
import { TestRecord, NewTestRecord } from './TestRecord';
import { KeyStat } from './KeyStat';

const DB_NAME: string = 'harmony_type.db';

const SQL_CREATE_TEST_RECORD: string =
  'CREATE TABLE IF NOT EXISTS test_record (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  'ts INTEGER NOT NULL, ' +
  'mode TEXT NOT NULL, ' +
  'difficulty INTEGER NOT NULL, ' +
  'wpm REAL NOT NULL, ' +
  'kpm REAL NOT NULL, ' +
  'accuracy REAL NOT NULL, ' +
  'duration_ms INTEGER NOT NULL, ' +
  'char_total INTEGER NOT NULL, ' +
  'char_correct INTEGER NOT NULL)';

const SQL_CREATE_KEY_STAT: string =
  'CREATE TABLE IF NOT EXISTS key_stat (' +
  'key_char TEXT PRIMARY KEY, ' +
  'hit_count INTEGER NOT NULL DEFAULT 0, ' +
  'err_count INTEGER NOT NULL DEFAULT 0, ' +
  'last_ts INTEGER NOT NULL DEFAULT 0)';

const SQL_CREATE_LESSON_PROGRESS: string =
  'CREATE TABLE IF NOT EXISTS lesson_progress (' +
  'lesson_id INTEGER PRIMARY KEY, ' +
  'completed INTEGER NOT NULL DEFAULT 0, ' +
  'best_wpm REAL NOT NULL DEFAULT 0, ' +
  'best_accuracy REAL NOT NULL DEFAULT 0, ' +
  'updated_at INTEGER NOT NULL DEFAULT 0)';

const SQL_CREATE_TEST_RECORD_INDEX: string =
  'CREATE INDEX IF NOT EXISTS idx_test_record_ts ON test_record (ts)';

const RECORD_COLUMNS: string[] = [
  'id', 'ts', 'mode', 'difficulty', 'wpm', 'kpm',
  'accuracy', 'duration_ms', 'char_total', 'char_correct'
];

const KEY_STAT_COLUMNS: string[] = ['key_char', 'hit_count', 'err_count', 'last_ts'];

const LESSON_COLUMNS: string[] = ['lesson_id', 'completed', 'best_wpm', 'best_accuracy', 'updated_at'];

export interface LessonProgress {
  lessonId: number;
  completed: boolean;
  bestWpm: number;
  bestAccuracy: number;
  updatedAt: number;
}

export class Database {
  private static readonly instance: Database = new Database();
  private store: relationalStore.RdbStore | null = null;
  private initPromise: Promise<void> | null = null;

  static getInstance(): Database {
    return Database.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.store !== null) {
      return;
    }
    if (this.initPromise === null) {
      this.initPromise = this.doInit(context);
    }
    await this.initPromise;
  }

  private async doInit(context: common.UIAbilityContext): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };
    try {
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
      await store.executeSql(SQL_CREATE_TEST_RECORD);
      await store.executeSql(SQL_CREATE_KEY_STAT);
      await store.executeSql(SQL_CREATE_LESSON_PROGRESS);
      await store.executeSql(SQL_CREATE_TEST_RECORD_INDEX);
      this.store = store;
    } catch (err) {
      this.initPromise = null;
      throw new Error(`初始化数据库失败: ${JSON.stringify(err)}`);
    }
  }

  private requireStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('数据库尚未初始化');
    }
    return this.store;
  }

  async insertTestRecord(record: NewTestRecord): Promise<number> {
    const store: relationalStore.RdbStore = this.requireStore();
    const bucket: relationalStore.ValuesBucket = {
      'ts': record.ts,
      'mode': record.mode,
      'difficulty': record.difficulty,
      'wpm': record.wpm,
      'kpm': record.kpm,
      'accuracy': record.accuracy,
      'duration_ms': record.durationMs,
      'char_total': record.charTotal,
      'char_correct': record.charCorrect
    };
    return await store.insert('test_record', bucket);
  }

  async queryTestRecords(limit: number): Promise<TestRecord[]> {
    const store: relationalStore.RdbStore = this.requireStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('test_record');
    predicates.orderByDesc('ts');
    if (limit > 0) {
      predicates.limitAs(limit);
    }
    const rs: relationalStore.ResultSet = await store.query(predicates, RECORD_COLUMNS);
    const list: TestRecord[] = [];
    while (rs.goToNextRow()) {
      list.push(this.readRecord(rs));
    }
    rs.close();
    return list;
  }

  async queryTestRecordsSince(startTs: number): Promise<TestRecord[]> {
    const store: relationalStore.RdbStore = this.requireStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('test_record');
    predicates.greaterThanOrEqualTo('ts', startTs);
    predicates.orderByDesc('ts');
    const rs: relationalStore.ResultSet = await store.query(predicates, RECORD_COLUMNS);
    const list: TestRecord[] = [];
    while (rs.goToNextRow()) {
      list.push(this.readRecord(rs));
    }
    rs.close();
    return list;
  }

  private readRecord(rs: relationalStore.ResultSet): TestRecord {
    const record: TestRecord = {
      id: rs.getLong(rs.getColumnIndex('id')),
      ts: rs.getLong(rs.getColumnIndex('ts')),
      mode: rs.getString(rs.getColumnIndex('mode')),
      difficulty: rs.getLong(rs.getColumnIndex('difficulty')),
      wpm: rs.getDouble(rs.getColumnIndex('wpm')),
      kpm: rs.getDouble(rs.getColumnIndex('kpm')),
      accuracy: rs.getDouble(rs.getColumnIndex('accuracy')),
      durationMs: rs.getLong(rs.getColumnIndex('duration_ms')),
      charTotal: rs.getLong(rs.getColumnIndex('char_total')),
      charCorrect: rs.getLong(rs.getColumnIndex('char_correct'))
    };
    return record;
  }

  async upsertKeyStat(key: string, hit: number, err: number): Promise<void> {
    const store: relationalStore.RdbStore = this.requireStore();
    const ts: number = Date.now();
    const insertArgs: Array<relationalStore.ValueType> = [key, hit, err, ts];
    await store.executeSql(
      'INSERT OR IGNORE INTO key_stat (key_char, hit_count, err_count, last_ts) VALUES (?, ?, ?, ?)',
      insertArgs
    );
    const updateArgs: Array<relationalStore.ValueType> = [hit, err, ts, key];
    await store.executeSql(
      'UPDATE key_stat SET hit_count = hit_count + ?, err_count = err_count + ?, last_ts = ? WHERE key_char = ?',
      updateArgs
    );
  }

  async queryKeyStats(): Promise<KeyStat[]> {
    const store: relationalStore.RdbStore = this.requireStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('key_stat');
    const rs: relationalStore.ResultSet = await store.query(predicates, KEY_STAT_COLUMNS);
    const list: KeyStat[] = [];
    while (rs.goToNextRow()) {
      const stat: KeyStat = {
        keyChar: rs.getString(rs.getColumnIndex('key_char')),
        hitCount: rs.getLong(rs.getColumnIndex('hit_count')),
        errCount: rs.getLong(rs.getColumnIndex('err_count')),
        lastTs: rs.getLong(rs.getColumnIndex('last_ts'))
      };
      list.push(stat);
    }
    rs.close();
    return list;
  }

  async upsertLessonProgress(progress: LessonProgress): Promise<void> {
    const store: relationalStore.RdbStore = this.requireStore();
    const args: Array<relationalStore.ValueType> = [
      progress.lessonId,
      progress.completed ? 1 : 0,
      progress.bestWpm,
      progress.bestAccuracy,
      progress.updatedAt
    ];
    await store.executeSql(
      'INSERT OR REPLACE INTO lesson_progress (lesson_id, completed, best_wpm, best_accuracy, updated_at) VALUES (?, ?, ?, ?, ?)',
      args
    );
  }

  async queryLessonProgress(): Promise<LessonProgress[]> {
    const store: relationalStore.RdbStore = this.requireStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('lesson_progress');
    const rs: relationalStore.ResultSet = await store.query(predicates, LESSON_COLUMNS);
    const list: LessonProgress[] = [];
    while (rs.goToNextRow()) {
      const progress: LessonProgress = {
        lessonId: rs.getLong(rs.getColumnIndex('lesson_id')),
        completed: rs.getLong(rs.getColumnIndex('completed')) === 1,
        bestWpm: rs.getDouble(rs.getColumnIndex('best_wpm')),
        bestAccuracy: rs.getDouble(rs.getColumnIndex('best_accuracy')),
        updatedAt: rs.getLong(rs.getColumnIndex('updated_at'))
      };
      list.push(progress);
    }
    rs.close();
    return list;
  }

  async clearAll(): Promise<void> {
    const store: relationalStore.RdbStore = this.requireStore();
    await store.executeSql('DELETE FROM test_record');
    await store.executeSql('DELETE FROM key_stat');
    await store.executeSql('DELETE FROM lesson_progress');
  }
}
