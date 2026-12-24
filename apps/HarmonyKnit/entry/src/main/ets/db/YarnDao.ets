import relationalStore from "@ohos.data.relationalStore";
import { Yarn } from "../model/Yarn";
import { DbUtil } from "./DbUtil";
import { nowTs } from "../util/DateUtil";

const TABLE: string = "yarn";

export interface MaterialStat {
  material: string;
  count: number;
  weightG: number;
}

export class YarnDao {
  private static mapRow(rs: relationalStore.ResultSet): Yarn {
    const y: Yarn = new Yarn();
    y.id = rs.getLong(rs.getColumnIndex("id"));
    y.brand = rs.getString(rs.getColumnIndex("brand"));
    y.colorCode = rs.getString(rs.getColumnIndex("color_code"));
    y.colorName = rs.getString(rs.getColumnIndex("color_name"));
    y.material = rs.getString(rs.getColumnIndex("material"));
    y.weightG = rs.getDouble(rs.getColumnIndex("weight_g"));
    y.lengthM = rs.getDouble(rs.getColumnIndex("length_m"));
    y.remainingG = rs.getDouble(rs.getColumnIndex("remaining_g"));
    y.needleSuggest = rs.getString(rs.getColumnIndex("needle_suggest"));
    y.price = rs.getDouble(rs.getColumnIndex("price"));
    y.purchaseDate = rs.getString(rs.getColumnIndex("purchase_date"));
    y.swatchColor = rs.getString(rs.getColumnIndex("swatch_color"));
    y.note = rs.getString(rs.getColumnIndex("note"));
    y.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return y;
  }

  private static async queryList(sql: string, args: Array<relationalStore.ValueType>): Promise<Yarn[]> {
    const result: Yarn[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      while (rs.goToNextRow()) {
        result.push(YarnDao.mapRow(rs));
      }
    } catch (e) {
      const err = e as Error;
      console.error("[YarnDao] queryList failed: " + err.message);
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return result;
  }

  private static async queryOne(sql: string, args: Array<relationalStore.ValueType>): Promise<Yarn | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      if (rs.goToNextRow()) {
        return YarnDao.mapRow(rs);
      }
      return null;
    } catch (e) {
      const err = e as Error;
      console.error("[YarnDao] queryOne failed: " + err.message);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  private static async queryNumber(sql: string, args: Array<relationalStore.ValueType>, column: string): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex(column));
      }
      return 0;
    } catch (e) {
      const err = e as Error;
      console.error("[YarnDao] queryNumber failed: " + err.message);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async queryAll(): Promise<Yarn[]> {
    return await YarnDao.queryList(
      "SELECT * FROM yarn ORDER BY created_at DESC", []);
  }

  static async queryById(id: number): Promise<Yarn | null> {
    return await YarnDao.queryOne(
      "SELECT * FROM yarn WHERE id = ? LIMIT 1", [id]);
  }

  static async insert(y: Yarn): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      "brand": y.brand,
      "color_code": y.colorCode,
      "color_name": y.colorName,
      "material": y.material,
      "weight_g": y.weightG,
      "length_m": y.lengthM,
      "remaining_g": y.remainingG,
      "needle_suggest": y.needleSuggest,
      "price": y.price,
      "purchase_date": y.purchaseDate,
      "swatch_color": y.swatchColor,
      "note": y.note,
      "created_at": nowTs()
    };
    const rowId: number = await DbUtil.getInstance().insert(TABLE, vb);
    if (rowId > 0) {
      y.id = rowId;
    }
    return rowId;
  }

  static async update(y: Yarn): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      "brand": y.brand,
      "color_code": y.colorCode,
      "color_name": y.colorName,
      "material": y.material,
      "weight_g": y.weightG,
      "length_m": y.lengthM,
      "remaining_g": y.remainingG,
      "needle_suggest": y.needleSuggest,
      "price": y.price,
      "purchase_date": y.purchaseDate,
      "swatch_color": y.swatchColor,
      "note": y.note
    };
    return await DbUtil.getInstance().update(vb, TABLE, "id = ?", [y.id]);
  }

  static async remove(id: number): Promise<number> {
    const removed: number = await DbUtil.getInstance().remove(TABLE, "id = ?", [id]);
    await DbUtil.getInstance().exec("UPDATE project SET yarn_id = 0 WHERE yarn_id = ?", [id]);
    return removed;
  }

  static async countAll(): Promise<number> {
    return await YarnDao.queryNumber("SELECT COUNT(*) AS c FROM yarn", [], "c");
  }

  static async totalWeight(): Promise<number> {
    return await YarnDao.queryNumber(
      "SELECT COALESCE(SUM(weight_g),0) AS g FROM yarn", [], "g");
  }

  static async totalRemaining(): Promise<number> {
    return await YarnDao.queryNumber(
      "SELECT COALESCE(SUM(remaining_g),0) AS g FROM yarn", [], "g");
  }

  static async totalLength(): Promise<number> {
    return await YarnDao.queryNumber(
      "SELECT COALESCE(SUM(length_m),0) AS m FROM yarn", [], "m");
  }

  static async byMaterial(material: string): Promise<Yarn[]> {
    return await YarnDao.queryList(
      "SELECT * FROM yarn WHERE material = ? ORDER BY created_at DESC", [material]);
  }

  static async search(kw: string): Promise<Yarn[]> {
    const pattern: string = "%" + kw + "%";
    return await YarnDao.queryList(
      "SELECT * FROM yarn WHERE brand LIKE ? OR color_name LIKE ? OR color_code LIKE ? ORDER BY created_at DESC",
      [pattern, pattern, pattern]);
  }

  static async materialStats(): Promise<MaterialStat[]> {
    const result: MaterialStat[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(
        "SELECT material, COUNT(*) AS c, COALESCE(SUM(weight_g),0) AS g FROM yarn GROUP BY material ORDER BY c DESC",
        []);
      while (rs.goToNextRow()) {
        const stat: MaterialStat = {
          material: rs.getString(rs.getColumnIndex("material")),
          count: rs.getLong(rs.getColumnIndex("c")),
          weightG: rs.getDouble(rs.getColumnIndex("g"))
        };
        result.push(stat);
      }
    } catch (e) {
      const err = e as Error;
      console.error("[YarnDao] materialStats failed: " + err.message);
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return result;
  }
}
