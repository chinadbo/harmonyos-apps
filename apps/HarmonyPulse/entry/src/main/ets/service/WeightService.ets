import relationalStore from '@ohos.data.relationalStore';
import { Database } from '../model/Database';
import { WeightRecord } from '../model/WeightRecord';

/** CRUD + range queries for weight records (always stored in kg). */
export class WeightService {
  static async add(record: WeightRecord): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'INSERT INTO weight_records (value, measure_time, note, created_at) VALUES (?, ?, ?, ?)';
      const args: relationalStore.ValueType[] = [
        record.value,
        record.measureTime,
        record.note,
        Date.now()
      ];
      await store.executeSql(sql, args);
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] add failed: ${e.message}`);
      throw e;
    }
  }

  static async list(limit: number): Promise<WeightRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, measure_time, note, created_at ' +
        'FROM weight_records ORDER BY measure_time DESC, id DESC LIMIT ?';
      const args: relationalStore.ValueType[] = [limit];
      const rs: relationalStore.ResultSet = await store.querySql(sql, args);
      const result: WeightRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(WeightService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] list failed: ${e.message}`);
      throw e;
    }
  }

  static async listAll(): Promise<WeightRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, measure_time, note, created_at ' +
        'FROM weight_records ORDER BY measure_time DESC, id DESC';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      const result: WeightRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(WeightService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] listAll failed: ${e.message}`);
      throw e;
    }
  }

  static async listSince(startTime: number): Promise<WeightRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, measure_time, note, created_at ' +
        'FROM weight_records WHERE measure_time >= ? ORDER BY measure_time ASC, id ASC';
      const args: relationalStore.ValueType[] = [startTime];
      const rs: relationalStore.ResultSet = await store.querySql(sql, args);
      const result: WeightRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(WeightService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] listSince failed: ${e.message}`);
      throw e;
    }
  }

  static async latest(): Promise<WeightRecord | null> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, value, measure_time, note, created_at ' +
        'FROM weight_records ORDER BY measure_time DESC, id DESC LIMIT 1';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      let record: WeightRecord | null = null;
      if (rs.goToNextRow()) {
        record = WeightService.readRow(rs);
      }
      rs.close();
      return record;
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] latest failed: ${e.message}`);
      throw e;
    }
  }

  static async countSince(startTime: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'SELECT COUNT(*) AS cnt FROM weight_records WHERE measure_time >= ?';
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
      console.error(`[WeightService] countSince failed: ${e.message}`);
      throw e;
    }
  }

  static async listAllTimes(): Promise<number[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'SELECT measure_time FROM weight_records';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      const times: number[] = [];
      while (rs.goToNextRow()) {
        times.push(rs.getLong(rs.getColumnIndex('measure_time')));
      }
      rs.close();
      return times;
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] listAllTimes failed: ${e.message}`);
      throw e;
    }
  }

  static async deleteById(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'DELETE FROM weight_records WHERE id = ?';
      const args: relationalStore.ValueType[] = [id];
      await store.executeSql(sql, args);
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] deleteById failed: ${e.message}`);
      throw e;
    }
  }

  static async clearAll(): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      await store.executeSql('DELETE FROM weight_records');
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightService] clearAll failed: ${e.message}`);
      throw e;
    }
  }

  private static readRow(rs: relationalStore.ResultSet): WeightRecord {
    const noteIdx: number = rs.getColumnIndex('note');
    const record: WeightRecord = {
      id: rs.getLong(rs.getColumnIndex('id')),
      value: rs.getDouble(rs.getColumnIndex('value')),
      measureTime: rs.getLong(rs.getColumnIndex('measure_time')),
      note: rs.isColumnNull(noteIdx) ? '' : rs.getString(noteIdx),
      createdAt: rs.getLong(rs.getColumnIndex('created_at'))
    };
    return record;
  }
}
