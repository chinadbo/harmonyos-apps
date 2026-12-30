import relationalStore from "@ohos.data.relationalStore";
import { BusinessError } from "@ohos.base";
import { CaseItem } from "../model/Case";
import { DbUtil } from "./DbUtil";
import { DateUtil } from "../util/DateUtil";

export class CaseDao {
  static async queryAll(): Promise<CaseItem[]> {
    const list: CaseItem[] = [];
    const rs = await DbUtil.getInstance().query(
      "SELECT * FROM labor_case ORDER BY created_at DESC", []);
    try {
      while (rs.goToNextRow()) {
        list.push(CaseDao.mapRow(rs));
      }
    } finally {
      rs.close();
    }
    return list;
  }

  static async queryById(id: number): Promise<CaseItem | null> {
    const rs = await DbUtil.getInstance().query(
      "SELECT * FROM labor_case WHERE id = ? LIMIT 1", [id]);
    let item: CaseItem | null = null;
    try {
      if (rs.goToNextRow()) {
        item = CaseDao.mapRow(rs);
      }
    } finally {
      rs.close();
    }
    return item;
  }

  static async insert(c: CaseItem): Promise<number> {
    return await DbUtil.getInstance().insert("labor_case", CaseDao.toValues(c));
  }

  static async update(c: CaseItem): Promise<number> {
    return await DbUtil.getInstance().update(CaseDao.toValues(c), "labor_case", "id", [c.id]);
  }

  static async remove(id: number): Promise<void> {
    try {
      const db = DbUtil.getInstance();
      await db.removeWhere("claim", "case_id", id);
      await db.removeWhere("evidence", "case_id", id);
      await db.removeWhere("timeline", "case_id", id);
      await db.remove("labor_case", "id", [id]);
    } catch (err) {
      const e = err as BusinessError;
      console.error(`CaseDao.remove failed: code=${e.code}, message=${e.message}`);
    }
  }

  private static toValues(c: CaseItem): relationalStore.ValuesBucket {
    const createdAt = c.createdAt > 0 ? c.createdAt : DateUtil.nowTs();
    const values: relationalStore.ValuesBucket = {
      "title": c.title,
      "company": c.company,
      "city": c.city,
      "type": c.type,
      "status": c.status,
      "start_date": c.startDate,
      "end_date": c.endDate,
      "monthly_salary": c.monthlySalary,
      "avg_city_wage": c.avgCityWage,
      "leave_type": c.leaveType,
      "notes": c.notes,
      "created_at": createdAt
    };
    return values;
  }

  private static mapRow(rs: relationalStore.ResultSet): CaseItem {
    const c = new CaseItem();
    c.id = rs.getLong(rs.getColumnIndex("id"));
    c.title = rs.getString(rs.getColumnIndex("title"));
    c.company = rs.getString(rs.getColumnIndex("company"));
    c.city = rs.getString(rs.getColumnIndex("city"));
    c.type = rs.getString(rs.getColumnIndex("type"));
    c.status = rs.getString(rs.getColumnIndex("status"));
    c.startDate = rs.getString(rs.getColumnIndex("start_date"));
    c.endDate = rs.getString(rs.getColumnIndex("end_date"));
    c.monthlySalary = rs.getDouble(rs.getColumnIndex("monthly_salary"));
    c.avgCityWage = rs.getDouble(rs.getColumnIndex("avg_city_wage"));
    c.leaveType = rs.getString(rs.getColumnIndex("leave_type"));
    c.notes = rs.getString(rs.getColumnIndex("notes"));
    c.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return c;
  }
}
