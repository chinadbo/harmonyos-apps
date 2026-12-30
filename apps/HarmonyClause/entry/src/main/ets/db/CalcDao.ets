import relationalStore from "@ohos.data.relationalStore";
import { BusinessError } from "@ohos.base";
import { CalcRecord } from "../model/CalcRecord";
import { DbUtil } from "./DbUtil";
import { DateUtil } from "../util/DateUtil";

export class CalcDao {
  static async queryAll(): Promise<CalcRecord[]> {
    const list: CalcRecord[] = [];
    const rs = await DbUtil.getInstance().query(
      "SELECT * FROM calc_record ORDER BY created_at DESC LIMIT 50", []);
    try {
      while (rs.goToNextRow()) {
        list.push(CalcDao.mapRow(rs));
      }
    } finally {
      rs.close();
    }
    return list;
  }

  static async insert(r: CalcRecord): Promise<number> {
    return await DbUtil.getInstance().insert("calc_record", CalcDao.toValues(r));
  }

  static async remove(id: number): Promise<void> {
    try {
      await DbUtil.getInstance().remove("calc_record", "id", [id]);
    } catch (err) {
      const e = err as BusinessError;
      console.error(`CalcDao.remove failed: code=${e.code}, message=${e.message}`);
    }
  }

  static async clearAll(): Promise<void> {
    try {
      await DbUtil.getInstance().exec("DELETE FROM calc_record");
    } catch (err) {
      const e = err as BusinessError;
      console.error(`CalcDao.clearAll failed: code=${e.code}, message=${e.message}`);
    }
  }

  private static toValues(r: CalcRecord): relationalStore.ValuesBucket {
    const createdAt = r.createdAt > 0 ? r.createdAt : DateUtil.nowTs();
    const values: relationalStore.ValuesBucket = {
      "kind": r.kind,
      "summary": r.summary,
      "input_json": r.inputJson,
      "output_json": r.outputJson,
      "created_at": createdAt
    };
    return values;
  }

  private static mapRow(rs: relationalStore.ResultSet): CalcRecord {
    const r = new CalcRecord();
    r.id = rs.getLong(rs.getColumnIndex("id"));
    r.kind = rs.getString(rs.getColumnIndex("kind"));
    r.summary = rs.getString(rs.getColumnIndex("summary"));
    r.inputJson = rs.getString(rs.getColumnIndex("input_json"));
    r.outputJson = rs.getString(rs.getColumnIndex("output_json"));
    r.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return r;
  }
}
