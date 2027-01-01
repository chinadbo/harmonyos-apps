import relationalStore from "@ohos.data.relationalStore";
import { MaintLog } from '../model/MaintLog';
import { DateUtil } from '../util/DateUtil';
import { DbUtil } from './DbUtil';

const MAINT_COLUMNS: string[] = [
  "id", "tank_id", "kind", "m_date", "minutes", "note", "created_at"
];

export class MaintDao {
  private static readStr(rs: relationalStore.ResultSet, col: string): string {
    const v = rs.getString(rs.getColumnIndex(col));
    return v ? v : "";
  }

  private static readLong(rs: relationalStore.ResultSet, col: string): number {
    const idx = rs.getColumnIndex(col);
    if (rs.isColumnNull(idx)) {
      return 0;
    }
    return rs.getLong(idx);
  }

  private static readRow(rs: relationalStore.ResultSet): MaintLog {
    const m = new MaintLog();
    m.id = MaintDao.readLong(rs, "id");
    m.tankId = MaintDao.readLong(rs, "tank_id");
    m.kind = MaintDao.readStr(rs, "kind");
    m.mDate = MaintDao.readStr(rs, "m_date");
    m.minutes = MaintDao.readLong(rs, "minutes");
    m.note = MaintDao.readStr(rs, "note");
    m.createdAt = MaintDao.readLong(rs, "created_at");
    return m;
  }

  private static sortDesc(list: MaintLog[]): void {
    list.sort((a: MaintLog, b: MaintLog): number => {
      if (a.mDate < b.mDate) {
        return 1;
      }
      if (a.mDate > b.mDate) {
        return -1;
      }
      return b.id - a.id;
    });
  }

  static async listByTank(tankId: number): Promise<MaintLog[]> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("maint_log");
    predicates.equalTo("tank_id", tankId);
    predicates.orderByDesc("m_date");
    const rs = await store.query(predicates, MAINT_COLUMNS);
    const result: MaintLog[] = [];
    try {
      while (rs.goToNextRow()) {
        result.push(MaintDao.readRow(rs));
      }
    } finally {
      rs.close();
    }
    MaintDao.sortDesc(result);
    return result;
  }

  static async insert(m: MaintLog): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    if (m.createdAt <= 0) {
      m.createdAt = DateUtil.nowTs();
    }
    const v: relationalStore.ValuesBucket = {
      "tank_id": m.tankId,
      "kind": m.kind,
      "m_date": m.mDate,
      "minutes": m.minutes,
      "note": m.note,
      "created_at": m.createdAt
    };
    return await store.insert("maint_log", v);
  }

  static async update(m: MaintLog): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const v: relationalStore.ValuesBucket = {
      "tank_id": m.tankId,
      "kind": m.kind,
      "m_date": m.mDate,
      "minutes": m.minutes,
      "note": m.note
    };
    const predicates = new relationalStore.RdbPredicates("maint_log");
    predicates.equalTo("id", m.id);
    return await store.update(v, predicates);
  }

  static async remove(id: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("maint_log");
    predicates.equalTo("id", id);
    return await store.delete(predicates);
  }

  static async removeByTank(tankId: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("maint_log");
    predicates.equalTo("tank_id", tankId);
    return await store.delete(predicates);
  }

  static async lastByKind(tankId: number, kind: string): Promise<MaintLog | null> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("maint_log");
    predicates.equalTo("tank_id", tankId);
    predicates.equalTo("kind", kind);
    predicates.orderByDesc("m_date");
    predicates.orderByDesc("id");
    predicates.limitAs(1);
    const rs = await store.query(predicates, MAINT_COLUMNS);
    try {
      if (rs.goToNextRow()) {
        return MaintDao.readRow(rs);
      }
    } finally {
      rs.close();
    }
    return null;
  }

  static async countByTank(tankId: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const args: relationalStore.ValueType[] = [tankId];
    const rs = await store.querySql("SELECT COUNT(*) AS c FROM maint_log WHERE tank_id = ?", args);
    try {
      if (rs.goToNextRow()) {
        return MaintDao.readLong(rs, "c");
      }
    } finally {
      rs.close();
    }
    return 0;
  }
}
