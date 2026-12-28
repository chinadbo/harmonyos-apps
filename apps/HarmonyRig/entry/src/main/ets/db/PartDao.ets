import relationalStore from "@ohos.data.relationalStore";
import { Part } from "../model/Part";
import { DbUtil } from "./DbUtil";

export class PartDao {
  private static mapRow(rs: relationalStore.ResultSet): Part {
    const p: Part = new Part();
    p.id = Number(rs.getLong(rs.getColumnIndex("id")));
    p.rigId = Number(rs.getLong(rs.getColumnIndex("rig_id")));
    p.category = rs.getString(rs.getColumnIndex("category"));
    p.name = rs.getString(rs.getColumnIndex("name"));
    p.brand = rs.getString(rs.getColumnIndex("brand"));
    p.price = Number(rs.getDouble(rs.getColumnIndex("price")));
    p.qty = Number(rs.getLong(rs.getColumnIndex("qty")));
    p.tdp = Number(rs.getDouble(rs.getColumnIndex("tdp")));
    p.socket = rs.getString(rs.getColumnIndex("socket"));
    p.memGen = rs.getString(rs.getColumnIndex("mem_gen"));
    p.formFactor = rs.getString(rs.getColumnIndex("form_factor"));
    p.watt = Number(rs.getDouble(rs.getColumnIndex("watt")));
    p.notes = rs.getString(rs.getColumnIndex("notes"));
    p.createdAt = Number(rs.getLong(rs.getColumnIndex("created_at")));
    return p;
  }

  static async queryAll(): Promise<Part[]> {
    const list: Part[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query("SELECT * FROM part ORDER BY created_at ASC, id ASC", []);
      while (rs.goToNextRow()) {
        list.push(PartDao.mapRow(rs));
      }
    } catch (e) {
      console.error("PartDao.queryAll failed: " + JSON.stringify(e));
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return list;
  }

  static async byRig(rigId: number): Promise<Part[]> {
    const list: Part[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query("SELECT * FROM part WHERE rig_id = ? ORDER BY id ASC", [rigId]);
      while (rs.goToNextRow()) {
        list.push(PartDao.mapRow(rs));
      }
    } catch (e) {
      console.error("PartDao.byRig failed: " + JSON.stringify(e));
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return list;
  }

  static async queryById(id: number): Promise<Part | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query("SELECT * FROM part WHERE id = ?", [id]);
      if (rs.goToNextRow()) {
        return PartDao.mapRow(rs);
      }
      return null;
    } catch (e) {
      console.error("PartDao.queryById failed: " + JSON.stringify(e));
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async insert(p: Part): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = {
        "rig_id": p.rigId,
        "category": p.category,
        "name": p.name,
        "brand": p.brand,
        "price": p.price,
        "qty": p.qty,
        "tdp": p.tdp,
        "socket": p.socket,
        "mem_gen": p.memGen,
        "form_factor": p.formFactor,
        "watt": p.watt,
        "notes": p.notes,
        "created_at": p.createdAt
      };
      return await DbUtil.getInstance().insert("part", values);
    } catch (e) {
      console.error("PartDao.insert failed: " + JSON.stringify(e));
      return -1;
    }
  }

  static async update(p: Part): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = {
        "rig_id": p.rigId,
        "category": p.category,
        "name": p.name,
        "brand": p.brand,
        "price": p.price,
        "qty": p.qty,
        "tdp": p.tdp,
        "socket": p.socket,
        "mem_gen": p.memGen,
        "form_factor": p.formFactor,
        "watt": p.watt,
        "notes": p.notes
      };
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates("part");
      pred.equalTo("id", p.id);
      return await DbUtil.getInstance().update(values, pred);
    } catch (e) {
      console.error("PartDao.update failed: " + JSON.stringify(e));
      return -1;
    }
  }

  static async remove(id: number): Promise<number> {
    try {
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates("part");
      pred.equalTo("id", id);
      return await DbUtil.getInstance().remove(pred);
    } catch (e) {
      console.error("PartDao.remove failed: " + JSON.stringify(e));
      return -1;
    }
  }

  static async removeByRig(rigId: number): Promise<number> {
    try {
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates("part");
      pred.equalTo("rig_id", rigId);
      return await DbUtil.getInstance().remove(pred);
    } catch (e) {
      console.error("PartDao.removeByRig failed: " + JSON.stringify(e));
      return -1;
    }
  }

  static async countAll(): Promise<number> {
    return PartDao.queryCount("SELECT COUNT(*) AS c FROM part", []);
  }

  static async countByRig(rigId: number): Promise<number> {
    return PartDao.queryCount("SELECT COUNT(*) AS c FROM part WHERE rig_id = ?", [rigId]);
  }

  static async countAllByCategory(category: string): Promise<number> {
    return PartDao.queryCount("SELECT COUNT(*) AS c FROM part WHERE category = ?", [category]);
  }

  private static async queryCount(sql: string, args: Array<relationalStore.ValueType>): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    let count: number = 0;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      if (rs.goToNextRow()) {
        count = Number(rs.getLong(rs.getColumnIndex("c")));
      }
    } catch (e) {
      console.error("PartDao.queryCount failed: " + JSON.stringify(e));
      count = 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return count;
  }

  static async search(kw: string): Promise<Part[]> {
    const list: Part[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      const like: string = "%" + kw + "%";
      rs = await DbUtil.getInstance().query(
        "SELECT * FROM part WHERE name LIKE ? OR brand LIKE ? ORDER BY created_at ASC, id ASC",
        [like, like]
      );
      while (rs.goToNextRow()) {
        list.push(PartDao.mapRow(rs));
      }
    } catch (e) {
      console.error("PartDao.search failed: " + JSON.stringify(e));
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return list;
  }
}
