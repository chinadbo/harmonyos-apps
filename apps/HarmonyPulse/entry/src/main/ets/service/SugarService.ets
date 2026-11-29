import relationalStore from '@ohos.data.relationalStore';
import { Database } from '../model/Database';
import { SugarRecord } from '../model/SugarRecord';

/** CRUD + range queries for blood sugar records. All dynamic SQL is parameterized. */
export class SugarService {
  static async add(record: SugarRecord): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'INSERT INTO sugar_records (value, phase, measure_time, note, created_at) ' +
        'VALUES (?, ?, ?, ?, ?)';
      const args: relationalStore.ValueType[] = [
        record.value,
        record.phase,
        record.measureTime,
        record.note,
        Date.now()
      ];
      await store.executeSql(sql, args);
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] add failed: ${e.message}`);
      throw e;
    }
  }

  static async list(limit: number): Promise<SugarRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, phase, measure_time, note, created_at ' +
        'FROM sugar_records ORDER BY measure_time DESC, id DESC LIMIT ?';
      const args: relationalStore.ValueType[] = [limit];
      const rs: relationalStore.ResultSet = await store.querySql(sql, args);
      const result: SugarRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(SugarService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] list failed: ${e.message}`);
      throw e;
    }
  }

  static async listAll(): Promise<SugarRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, phase, measure_time, note, created_at ' +
        'FROM sugar_records ORDER BY measure_time DESC, id DESC';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      const result: SugarRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(SugarService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] listAll failed: ${e.message}`);
      throw e;
    }
  }

  static async listSince(startTime: number): Promise<SugarRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, phase, measure_time, note, created_at ' +
        'FROM sugar_records WHERE measure_time >= ? ORDER BY measure_time ASC, id ASC';
      const args: relationalStore.ValueType[] = [startTime];
      const rs: relationalStore.ResultSet = await store.querySql(sql, args);
      const result: SugarRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(SugarService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] listSince failed: ${e.message}`);
      throw e;
    }
  }

  static async latest(): Promise<SugarRecord | null> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, phase, measure_time, note, created_at ' +
        'FROM sugar_records ORDER BY measure_time DESC, id DESC LIMIT 1';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      let record: SugarRecord | null = null;
      if (rs.goToNextRow()) {
        record = SugarService.readRow(rs);
      }
      rs.close();
      return record;
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] latest failed: ${e.message}`);
      throw e;
    }
  }

  static async countSince(startTime: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'SELECT COUNT(*) AS cnt FROM sugar_records WHERE measure_time >= ?';
      const args: relationalStore.ValueType[] = [startTime];
      const rs: relationalStore.ResultSet = await store.querySql(sql, args);
      let count: number = 0;
      if (rs.goToNextRow()) {
        count = rs.getLong(rs.getColumnIndex('cnt'));
      }
      rs.close();
      return count;
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] countSince failed: ${e.message}`);
      throw e;
    }
  }

  static async listAllTimes(): Promise<number[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'SELECT measure_time FROM sugar_records';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      const times: number[] = [];
      while (rs.goToNextRow()) {
        times.push(rs.getLong(rs.getColumnIndex('measure_time')));
      }
      rs.close();
      return times;
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] listAllTimes failed: ${e.message}`);
      throw e;
    }
  }

  static async deleteById(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'DELETE FROM sugar_records WHERE id = ?';
      const args: relationalStore.ValueType[] = [id];
      await store.executeSql(sql, args);
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] deleteById failed: ${e.message}`);
      throw e;
    }
  }

  static async clearAll(): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      await store.executeSql('DELETE FROM sugar_records');
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarService] clearAll failed: ${e.message}`);
      throw e;
    }
  }

  private static readRow(rs: relationalStore.ResultSet): SugarRecord {
    const noteIdx: number = rs.getColumnIndex('note');
    const record: SugarRecord = {
      id: rs.getLong(rs.getColumnIndex('id')),
      value: rs.getDouble(rs.getColumnIndex('value')),
      phase: rs.getLong(rs.getColumnIndex('phase')),
      measureTime: rs.getLong(rs.getColumnIndex('measure_time')),
      note: rs.isColumnNull(noteIdx) ? '' : rs.getString(noteIdx),
      createdAt: rs.getLong(rs.getColumnIndex('created_at'))
    };
    return record;
  }
}
