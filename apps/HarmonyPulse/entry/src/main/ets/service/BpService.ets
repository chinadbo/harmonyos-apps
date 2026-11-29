import relationalStore from '@ohos.data.relationalStore';
import { Database } from '../model/Database';
import { BpRecord } from '../model/BpRecord';

/** CRUD + range queries for blood pressure records. All dynamic SQL is parameterized. */
export class BpService {
  static async add(record: BpRecord): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'INSERT INTO bp_records (systolic, diastolic, heart_rate, measure_time, note, created_at) ' +
        'VALUES (?, ?, ?, ?, ?, ?)';
      const args: relationalStore.ValueType[] = [
        record.systolic,
        record.diastolic,
        record.heartRate,
        record.measureTime,
        record.note,
        Date.now()
      ];
      await store.executeSql(sql, args);
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] add failed: ${e.message}`);
      throw e;
    }
  }

  static async list(limit: number): Promise<BpRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, systolic, diastolic, heart_rate, measure_time, note, created_at ' +
        'FROM bp_records ORDER BY measure_time DESC, id DESC LIMIT ?';
      const args: relationalStore.ValueType[] = [limit];
      const rs: relationalStore.ResultSet = await store.querySql(sql, args);
      const result: BpRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(BpService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] list failed: ${e.message}`);
      throw e;
    }
  }

  static async listAll(): Promise<BpRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, systolic, diastolic, heart_rate, measure_time, note, created_at ' +
        'FROM bp_records ORDER BY measure_time DESC, id DESC';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      const result: BpRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(BpService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] listAll failed: ${e.message}`);
      throw e;
    }
  }

  static async listSince(startTime: number): Promise<BpRecord[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, systolic, diastolic, heart_rate, measure_time, note, created_at ' +
        'FROM bp_records WHERE measure_time >= ? ORDER BY measure_time ASC, id ASC';
      const args: relationalStore.ValueType[] = [startTime];
      const rs: relationalStore.ResultSet = await store.querySql(sql, args);
      const result: BpRecord[] = [];
      while (rs.goToNextRow()) {
        result.push(BpService.readRow(rs));
      }
      rs.close();
      return result;
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] listSince failed: ${e.message}`);
      throw e;
    }
  }

  static async latest(): Promise<BpRecord | null> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string =
        'SELECT id, systolic, diastolic, heart_rate, measure_time, note, created_at ' +
        'FROM bp_records ORDER BY measure_time DESC, id DESC LIMIT 1';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      let record: BpRecord | null = null;
      if (rs.goToNextRow()) {
        record = BpService.readRow(rs);
      }
      rs.close();
      return record;
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] latest failed: ${e.message}`);
      throw e;
    }
  }

  static async countSince(startTime: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'SELECT COUNT(*) AS cnt FROM bp_records WHERE measure_time >= ?';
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
      console.error(`[BpService] countSince failed: ${e.message}`);
      throw e;
    }
  }

  static async listAllTimes(): Promise<number[]> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'SELECT measure_time FROM bp_records';
      const rs: relationalStore.ResultSet = await store.querySql(sql);
      const times: number[] = [];
      while (rs.goToNextRow()) {
        times.push(rs.getLong(rs.getColumnIndex('measure_time')));
      }
      rs.close();
      return times;
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] listAllTimes failed: ${e.message}`);
      throw e;
    }
  }

  static async deleteById(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      const sql: string = 'DELETE FROM bp_records WHERE id = ?';
      const args: relationalStore.ValueType[] = [id];
      await store.executeSql(sql, args);
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] deleteById failed: ${e.message}`);
      throw e;
    }
  }

  static async clearAll(): Promise<void> {
    try {
      const store: relationalStore.RdbStore = await Database.getStore();
      await store.executeSql('DELETE FROM bp_records');
    } catch (err) {
      const e = err as Error;
      console.error(`[BpService] clearAll failed: ${e.message}`);
      throw e;
    }
  }

  private static readRow(rs: relationalStore.ResultSet): BpRecord {
    const heartIdx: number = rs.getColumnIndex('heart_rate');
    const noteIdx: number = rs.getColumnIndex('note');
    const record: BpRecord = {
      id: rs.getLong(rs.getColumnIndex('id')),
      systolic: rs.getLong(rs.getColumnIndex('systolic')),
      diastolic: rs.getLong(rs.getColumnIndex('diastolic')),
      heartRate: rs.isColumnNull(heartIdx) ? 0 : rs.getLong(heartIdx),
      measureTime: rs.getLong(rs.getColumnIndex('measure_time')),
      note: rs.isColumnNull(noteIdx) ? '' : rs.getString(noteIdx),
      createdAt: rs.getLong(rs.getColumnIndex('created_at'))
    };
    return record;
  }
}
