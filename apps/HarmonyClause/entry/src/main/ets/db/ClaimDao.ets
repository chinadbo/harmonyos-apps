import relationalStore from "@ohos.data.relationalStore";
import { BusinessError } from "@ohos.base";
import { Claim } from "../model/Claim";
import { DbUtil } from "./DbUtil";
import { DateUtil } from "../util/DateUtil";

export class ClaimDao {
  static async byCase(caseId: number): Promise<Claim[]> {
    const list: Claim[] = [];
    const rs = await DbUtil.getInstance().query(
      "SELECT * FROM claim WHERE case_id = ? ORDER BY id ASC", [caseId]);
    try {
      while (rs.goToNextRow()) {
        list.push(ClaimDao.mapRow(rs));
      }
    } finally {
      rs.close();
    }
    return list;
  }

  static async insert(c: Claim): Promise<number> {
    return await DbUtil.getInstance().insert("claim", ClaimDao.toValues(c));
  }

  static async update(c: Claim): Promise<number> {
    return await DbUtil.getInstance().update(ClaimDao.toValues(c), "claim", "id", [c.id]);
  }

  static async remove(id: number): Promise<void> {
    try {
      await DbUtil.getInstance().remove("claim", "id", [id]);
    } catch (err) {
      const e = err as BusinessError;
      console.error(`ClaimDao.remove failed: code=${e.code}, message=${e.message}`);
    }
  }

  static async sumByCase(caseId: number): Promise<number> {
    const rs = await DbUtil.getInstance().query(
      "SELECT COALESCE(SUM(amount), 0) AS s FROM claim WHERE case_id = ?", [caseId]);
    try {
      if (rs.goToNextRow()) {
        return rs.getDouble(0);
      }
      return 0;
    } finally {
      rs.close();
    }
  }

  private static toValues(c: Claim): relationalStore.ValuesBucket {
    const createdAt = c.createdAt > 0 ? c.createdAt : DateUtil.nowTs();
    const values: relationalStore.ValuesBucket = {
      "case_id": c.caseId,
      "name": c.name,
      "category": c.category,
      "amount": c.amount,
      "note": c.note,
      "created_at": createdAt
    };
    return values;
  }

  private static mapRow(rs: relationalStore.ResultSet): Claim {
    const c = new Claim();
    c.id = rs.getLong(rs.getColumnIndex("id"));
    c.caseId = rs.getLong(rs.getColumnIndex("case_id"));
    c.name = rs.getString(rs.getColumnIndex("name"));
    c.category = rs.getString(rs.getColumnIndex("category"));
    c.amount = rs.getDouble(rs.getColumnIndex("amount"));
    c.note = rs.getString(rs.getColumnIndex("note"));
    c.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return c;
  }
}
