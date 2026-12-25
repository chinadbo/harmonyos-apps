import relationalStore from "@ohos.data.relationalStore";
import { Gear } from "../model/Gear";
import { DateUtil } from "../util/DateUtil";
import { DbUtil } from "./DbUtil";

export class GearDao {
  private static mapRow(rs: relationalStore.ResultSet): Gear {
    const g = new Gear();
    g.id = Number(rs.getLong(rs.getColumnIndex('id')));
    g.name = rs.getString(rs.getColumnIndex('name'));
    g.category = rs.getString(rs.getColumnIndex('category'));
    g.brand = rs.getString(rs.getColumnIndex('brand'));
    g.purchaseDate = rs.getString(rs.getColumnIndex('purchase_date'));
    g.serviceInterval = Number(rs.getLong(rs.getColumnIndex('service_interval')));
    g.lastService = rs.getString(rs.getColumnIndex('last_service'));
    g.note = rs.getString(rs.getColumnIndex('note'));
    g.createdAt = Number(rs.getLong(rs.getColumnIndex('created_at')));
    return g;
  }

  private static toValues(g: Gear): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      'name': g.name,
      'category': g.category,
      'brand': g.brand,
      'purchase_date': g.purchaseDate,
      'service_interval': g.serviceInterval,
      'last_service': g.lastService,
      'note': g.note
    };
    return values;
  }

  static async queryAll(): Promise<Gear[]> {
    const result: Gear[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM gear ORDER BY category ASC, created_at DESC', []);
      try {
        while (rs.goToNextRow()) {
          result.push(GearDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('GearDao.queryAll failed', e);
      return [];
    }
    return result;
  }

  static async queryById(id: number): Promise<Gear | null> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM gear WHERE id = ? LIMIT 1', [id]);
      try {
        if (rs.goToNextRow()) {
          return GearDao.mapRow(rs);
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('GearDao.queryById failed', e);
      return null;
    }
    return null;
  }

  static async insert(g: Gear): Promise<number> {
    try {
      const values = GearDao.toValues(g);
      values['created_at'] = DateUtil.nowTs();
      return await DbUtil.getInstance().insert('gear', values);
    } catch (e) {
      console.error('GearDao.insert failed', e);
      return -1;
    }
  }

  static async update(g: Gear): Promise<number> {
    try {
      const values = GearDao.toValues(g);
      return await DbUtil.getInstance().update(values, 'gear', 'id = ?', [g.id]);
    } catch (e) {
      console.error('GearDao.update failed', e);
      return 0;
    }
  }

  static async remove(id: number): Promise<number> {
    try {
      return await DbUtil.getInstance().remove('gear', 'id = ?', [id]);
    } catch (e) {
      console.error('GearDao.remove failed', e);
      return 0;
    }
  }

  static async countAll(): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query('SELECT COUNT(*) AS c FROM gear', []);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getLong(rs.getColumnIndex('c')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('GearDao.countAll failed', e);
      return 0;
    }
    return 0;
  }

  static async byCategory(category: string): Promise<Gear[]> {
    const result: Gear[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM gear WHERE category = ? ORDER BY created_at DESC', [category]);
      try {
        while (rs.goToNextRow()) {
          result.push(GearDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('GearDao.byCategory failed', e);
      return [];
    }
    return result;
  }

  static async search(kw: string): Promise<Gear[]> {
    const result: Gear[] = [];
    try {
      const like = '%' + kw + '%';
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM gear WHERE name LIKE ? OR brand LIKE ? ORDER BY category ASC, created_at DESC',
        [like, like]);
      try {
        while (rs.goToNextRow()) {
          result.push(GearDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('GearDao.search failed', e);
      return [];
    }
    return result;
  }
}
