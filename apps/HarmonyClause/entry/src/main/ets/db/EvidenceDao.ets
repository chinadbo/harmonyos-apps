import relationalStore from "@ohos.data.relationalStore";
import { BusinessError } from "@ohos.base";
import { Evidence } from "../model/Evidence";
import { DbUtil } from "./DbUtil";
import { DateUtil } from "../util/DateUtil";

export class EvidenceDao {
  static async byCase(caseId: number): Promise<Evidence[]> {
    const list: Evidence[] = [];
    const rs = await DbUtil.getInstance().query(
      "SELECT * FROM evidence WHERE case_id = ? ORDER BY id ASC", [caseId]);
    try {
      while (rs.goToNextRow()) {
        list.push(EvidenceDao.mapRow(rs));
      }
    } finally {
      rs.close();
    }
    return list;
  }

  static async insert(e: Evidence): Promise<number> {
    return await DbUtil.getInstance().insert("evidence", EvidenceDao.toValues(e));
  }

  static async update(e: Evidence): Promise<number> {
    return await DbUtil.getInstance().update(EvidenceDao.toValues(e), "evidence", "id", [e.id]);
  }

  static async remove(id: number): Promise<void> {
    try {
      await DbUtil.getInstance().remove("evidence", "id", [id]);
    } catch (err) {
      const err2 = err as BusinessError;
      console.error(`EvidenceDao.remove failed: code=${err2.code}, message=${err2.message}`);
    }
  }

  static async countByCase(caseId: number): Promise<number> {
    return await DbUtil.getInstance().count(
      "SELECT COUNT(*) AS c FROM evidence WHERE case_id = ?", [caseId]);
  }

  static async countObtained(caseId: number): Promise<number> {
    return await DbUtil.getInstance().count(
      "SELECT COUNT(*) AS c FROM evidence WHERE case_id = ? AND obtained = 1", [caseId]);
  }

  private static toValues(e: Evidence): relationalStore.ValuesBucket {
    const createdAt = e.createdAt > 0 ? e.createdAt : DateUtil.nowTs();
    const values: relationalStore.ValuesBucket = {
      "case_id": e.caseId,
      "name": e.name,
      "category": e.category,
      "obtained": e.obtained,
      "note": e.note,
      "created_at": createdAt
    };
    return values;
  }

  private static mapRow(rs: relationalStore.ResultSet): Evidence {
    const e = new Evidence();
    e.id = rs.getLong(rs.getColumnIndex("id"));
    e.caseId = rs.getLong(rs.getColumnIndex("case_id"));
    e.name = rs.getString(rs.getColumnIndex("name"));
    e.category = rs.getString(rs.getColumnIndex("category"));
    e.obtained = rs.getLong(rs.getColumnIndex("obtained"));
    e.note = rs.getString(rs.getColumnIndex("note"));
    e.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return e;
  }
}
