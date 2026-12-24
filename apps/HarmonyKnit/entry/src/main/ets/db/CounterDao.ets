import relationalStore from "@ohos.data.relationalStore";
import { CounterLog } from "../model/CounterLog";
import { DbUtil } from "./DbUtil";

const TABLE: string = "counter_log";

export class CounterDao {
  private static mapRow(rs: relationalStore.ResultSet): CounterLog {
    const log: CounterLog = new CounterLog();
    log.id = rs.getLong(rs.getColumnIndex("id"));
    log.projectId = rs.getLong(rs.getColumnIndex("project_id"));
    log.delta = rs.getLong(rs.getColumnIndex("delta"));
    log.rowsAfter = rs.getLong(rs.getColumnIndex("rows_after"));
    log.day = rs.getString(rs.getColumnIndex("day"));
    log.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return log;
  }

  private static async queryList(sql: string, args: Array<relationalStore.ValueType>): Promise<CounterLog[]> {
    const result: CounterLog[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      while (rs.goToNextRow()) {
        result.push(CounterDao.mapRow(rs));
      }
    } catch (e) {
      const err = e as Error;
      console.error("[CounterDao] queryList failed: " + err.message);
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return result;
  }

  private static async queryNumber(sql: string, args: Array<relationalStore.ValueType>): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex("d"));
      }
      return 0;
    } catch (e) {
      const err = e as Error;
      console.error("[CounterDao] queryNumber failed: " + err.message);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async insertLog(log: CounterLog): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      "project_id": log.projectId,
      "delta": log.delta,
      "rows_after": log.rowsAfter,
      "day": log.day,
      "created_at": log.createdAt
    };
    const rowId: number = await DbUtil.getInstance().insert(TABLE, vb);
    if (rowId > 0) {
      log.id = rowId;
    }
    return rowId;
  }

  static async latestLog(projectId: number): Promise<CounterLog | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(
        "SELECT * FROM counter_log WHERE project_id = ? ORDER BY id DESC LIMIT 1", [projectId]);
      if (rs.goToNextRow()) {
        return CounterDao.mapRow(rs);
      }
      return null;
    } catch (e) {
      const err = e as Error;
      console.error("[CounterDao] latestLog failed: " + err.message);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async latestLogBefore(projectId: number, id: number): Promise<CounterLog | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(
        "SELECT * FROM counter_log WHERE project_id = ? AND id < ? ORDER BY id DESC LIMIT 1", [projectId, id]);
      if (rs.goToNextRow()) {
        return CounterDao.mapRow(rs);
      }
      return null;
    } catch (e) {
      const err = e as Error;
      console.error("[CounterDao] latestLogBefore failed: " + err.message);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async lastLogs(projectId: number, limit: number): Promise<CounterLog[]> {
    return await CounterDao.queryList(
      "SELECT * FROM counter_log WHERE project_id = ? ORDER BY id DESC LIMIT ?",
      [projectId, limit]);
  }

  static async removeLog(id: number): Promise<number> {
    return await DbUtil.getInstance().remove(TABLE, "id = ?", [id]);
  }

  static async rowsToday(projectId: number, day: string): Promise<number> {
    return await CounterDao.queryNumber(
      "SELECT COALESCE(SUM(delta),0) AS d FROM counter_log WHERE project_id = ? AND day = ?",
      [projectId, day]);
  }

  static async totalRowsAll(): Promise<number> {
    return await CounterDao.queryNumber(
      "SELECT COALESCE(SUM(delta),0) AS d FROM counter_log", []);
  }

  static async logsByDay(projectId: number, limit: number): Promise<CounterLog[]> {
    return await CounterDao.queryList(
      "SELECT * FROM counter_log WHERE project_id = ? ORDER BY day DESC, id DESC LIMIT ?",
      [projectId, limit]);
  }
}
