import relationalStore from "@ohos.data.relationalStore";
import { ParamLog } from '../model/ParamLog';
import { DateUtil } from '../util/DateUtil';
import { DbUtil } from './DbUtil';

const PARAM_COLUMNS: string[] = [
  "id", "tank_id", "log_date", "temperature", "ph", "ammonia", "nitrite", "nitrate",
  "gh", "kh", "salinity", "note", "created_at"
];

export class ParamDao {
  private static readStr(rs: relationalStore.ResultSet, col: string): string {
    const v = rs.getString(rs.getColumnIndex(col));
    return v ? v : "";
  }

  private static readNum(rs: relationalStore.ResultSet, col: string): number {
    const idx = rs.getColumnIndex(col);
    if (rs.isColumnNull(idx)) {
      return 0;
    }
    return rs.getDouble(idx);
  }

  private static readLong(rs: relationalStore.ResultSet, col: string): number {
    const idx = rs.getColumnIndex(col);
    if (rs.isColumnNull(idx)) {
      return 0;
    }
    return rs.getLong(idx);
  }

  private static readRow(rs: relationalStore.ResultSet): ParamLog {
    const p = new ParamLog();
    p.id = ParamDao.readLong(rs, "id");
    p.tankId = ParamDao.readLong(rs, "tank_id");
    p.logDate = ParamDao.readStr(rs, "log_date");
    p.temperature = ParamDao.readNum(rs, "temperature");
    p.ph = ParamDao.readNum(rs, "ph");
    p.ammonia = ParamDao.readNum(rs, "ammonia");
    p.nitrite = ParamDao.readNum(rs, "nitrite");
    p.nitrate = ParamDao.readNum(rs, "nitrate");
    p.gh = ParamDao.readNum(rs, "gh");
    p.kh = ParamDao.readNum(rs, "kh");
    p.salinity = ParamDao.readNum(rs, "salinity");
    p.note = ParamDao.readStr(rs, "note");
    p.createdAt = ParamDao.readLong(rs, "created_at");
    return p;
  }

  private static sortDesc(list: ParamLog[]): void {
    list.sort((a: ParamLog, b: ParamLog): number => {
      if (a.logDate < b.logDate) {
        return 1;
      }
      if (a.logDate > b.logDate) {
        return -1;
      }
      return b.id - a.id;
    });
  }

  static async listByTank(tankId: number): Promise<ParamLog[]> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("param_log");
    predicates.equalTo("tank_id", tankId);
    predicates.orderByDesc("log_date");
    const rs = await store.query(predicates, PARAM_COLUMNS);
    const result: ParamLog[] = [];
    try {
      while (rs.goToNextRow()) {
        result.push(ParamDao.readRow(rs));
      }
    } finally {
      rs.close();
    }
    ParamDao.sortDesc(result);
    return result;
  }

  static async latest(tankId: number): Promise<ParamLog | null> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("param_log");
    predicates.equalTo("tank_id", tankId);
    predicates.orderByDesc("log_date");
    predicates.orderByDesc("id");
    predicates.limitAs(1);
    const rs = await store.query(predicates, PARAM_COLUMNS);
    try {
      if (rs.goToNextRow()) {
        return ParamDao.readRow(rs);
      }
    } finally {
      rs.close();
    }
    return null;
  }

  static async insert(p: ParamLog): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    if (p.createdAt <= 0) {
      p.createdAt = DateUtil.nowTs();
    }
    const v: relationalStore.ValuesBucket = {
      "tank_id": p.tankId,
      "log_date": p.logDate,
      "temperature": p.temperature,
      "ph": p.ph,
      "ammonia": p.ammonia,
      "nitrite": p.nitrite,
      "nitrate": p.nitrate,
      "gh": p.gh,
      "kh": p.kh,
      "salinity": p.salinity,
      "note": p.note,
      "created_at": p.createdAt
    };
    return await store.insert("param_log", v);
  }

  static async update(p: ParamLog): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const v: relationalStore.ValuesBucket = {
      "tank_id": p.tankId,
      "log_date": p.logDate,
      "temperature": p.temperature,
      "ph": p.ph,
      "ammonia": p.ammonia,
      "nitrite": p.nitrite,
      "nitrate": p.nitrate,
      "gh": p.gh,
      "kh": p.kh,
      "salinity": p.salinity,
      "note": p.note
    };
    const predicates = new relationalStore.RdbPredicates("param_log");
    predicates.equalTo("id", p.id);
    return await store.update(v, predicates);
  }

  static async remove(id: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("param_log");
    predicates.equalTo("id", id);
    return await store.delete(predicates);
  }

  static async removeByTank(tankId: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("param_log");
    predicates.equalTo("tank_id", tankId);
    return await store.delete(predicates);
  }

  static async countByTank(tankId: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const args: relationalStore.ValueType[] = [tankId];
    const rs = await store.querySql("SELECT COUNT(*) AS c FROM param_log WHERE tank_id = ?", args);
    try {
      if (rs.goToNextRow()) {
        return ParamDao.readLong(rs, "c");
      }
    } finally {
      rs.close();
    }
    return 0;
  }

  static async trend(tankId: number, limit: number): Promise<ParamLog[]> {
    const store = DbUtil.getInstance().getStore();
    const args: relationalStore.ValueType[] = [tankId, limit];
    const rs = await store.querySql(
      "SELECT * FROM param_log WHERE tank_id = ? ORDER BY log_date DESC, id DESC LIMIT ?", args);
    const result: ParamLog[] = [];
    try {
      while (rs.goToNextRow()) {
        result.push(ParamDao.readRow(rs));
      }
    } finally {
      rs.close();
    }
    return result;
  }
}
