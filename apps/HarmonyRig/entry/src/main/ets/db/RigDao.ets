import relationalStore from "@ohos.data.relationalStore";
import { Rig } from "../model/Rig";
import { DbUtil } from "./DbUtil";

export class RigDao {
  private static mapRow(rs: relationalStore.ResultSet): Rig {
    const r: Rig = new Rig();
    r.id = Number(rs.getLong(rs.getColumnIndex("id")));
    r.name = rs.getString(rs.getColumnIndex("name"));
    r.purpose = rs.getString(rs.getColumnIndex("purpose"));
    r.budget = Number(rs.getDouble(rs.getColumnIndex("budget")));
    r.status = rs.getString(rs.getColumnIndex("status"));
    r.notes = rs.getString(rs.getColumnIndex("notes"));
    r.createdAt = Number(rs.getLong(rs.getColumnIndex("created_at")));
    return r;
  }

  static async queryAll(): Promise<Rig[]> {
    const list: Rig[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query("SELECT * FROM rig ORDER BY created_at DESC, id DESC", []);
      while (rs.goToNextRow()) {
        list.push(RigDao.mapRow(rs));
      }
    } catch (e) {
      console.error("RigDao.queryAll failed: " + JSON.stringify(e));
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return list;
  }

  static async queryById(id: number): Promise<Rig | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query("SELECT * FROM rig WHERE id = ?", [id]);
      if (rs.goToNextRow()) {
        return RigDao.mapRow(rs);
      }
      return null;
    } catch (e) {
      console.error("RigDao.queryById failed: " + JSON.stringify(e));
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async insert(r: Rig): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = {
        "name": r.name,
        "purpose": r.purpose,
        "budget": r.budget,
        "status": r.status,
        "notes": r.notes,
        "created_at": r.createdAt
      };
      return await DbUtil.getInstance().insert("rig", values);
    } catch (e) {
      console.error("RigDao.insert failed: " + JSON.stringify(e));
      return -1;
    }
  }

  static async update(r: Rig): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = {
        "name": r.name,
        "purpose": r.purpose,
        "budget": r.budget,
        "status": r.status,
        "notes": r.notes
      };
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates("rig");
      pred.equalTo("id", r.id);
      return await DbUtil.getInstance().update(values, pred);
    } catch (e) {
      console.error("RigDao.update failed: " + JSON.stringify(e));
      return -1;
    }
  }

  static async remove(id: number): Promise<number> {
    try {
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates("rig");
      pred.equalTo("id", id);
      return await DbUtil.getInstance().remove(pred);
    } catch (e) {
      console.error("RigDao.remove failed: " + JSON.stringify(e));
      return -1;
    }
  }

  static async countAll(): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    let count: number = 0;
    try {
      rs = await DbUtil.getInstance().query("SELECT COUNT(*) AS c FROM rig", []);
      if (rs.goToNextRow()) {
        count = Number(rs.getLong(rs.getColumnIndex("c")));
      }
    } catch (e) {
      console.error("RigDao.countAll failed: " + JSON.stringify(e));
      count = 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return count;
  }

  static async search(kw: string): Promise<Rig[]> {
    const list: Rig[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      const like: string = "%" + kw + "%";
      rs = await DbUtil.getInstance().query(
        "SELECT * FROM rig WHERE name LIKE ? OR notes LIKE ? ORDER BY created_at DESC, id DESC",
        [like, like]
      );
      while (rs.goToNextRow()) {
        list.push(RigDao.mapRow(rs));
      }
    } catch (e) {
      console.error("RigDao.search failed: " + JSON.stringify(e));
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return list;
  }

  static async byStatus(status: string): Promise<Rig[]> {
    const list: Rig[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(
        "SELECT * FROM rig WHERE status = ? ORDER BY created_at DESC, id DESC",
        [status]
      );
      while (rs.goToNextRow()) {
        list.push(RigDao.mapRow(rs));
      }
    } catch (e) {
      console.error("RigDao.byStatus failed: " + JSON.stringify(e));
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return list;
  }
}
