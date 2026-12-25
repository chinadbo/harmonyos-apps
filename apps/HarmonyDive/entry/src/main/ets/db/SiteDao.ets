import relationalStore from "@ohos.data.relationalStore";
import { Site } from "../model/Site";
import { DateUtil } from "../util/DateUtil";
import { DbUtil } from "./DbUtil";

export class SiteDao {
  private static mapRow(rs: relationalStore.ResultSet): Site {
    const s = new Site();
    s.id = Number(rs.getLong(rs.getColumnIndex('id')));
    s.name = rs.getString(rs.getColumnIndex('name'));
    s.region = rs.getString(rs.getColumnIndex('region'));
    s.siteType = rs.getString(rs.getColumnIndex('site_type'));
    s.maxDepth = Number(rs.getDouble(rs.getColumnIndex('max_depth')));
    s.difficulty = rs.getString(rs.getColumnIndex('difficulty'));
    s.bestSeason = rs.getString(rs.getColumnIndex('best_season'));
    s.hazards = rs.getString(rs.getColumnIndex('hazards'));
    s.access = rs.getString(rs.getColumnIndex('access'));
    s.notes = rs.getString(rs.getColumnIndex('notes'));
    s.createdAt = Number(rs.getLong(rs.getColumnIndex('created_at')));
    return s;
  }

  private static toValues(s: Site): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      'name': s.name,
      'region': s.region,
      'site_type': s.siteType,
      'max_depth': s.maxDepth,
      'difficulty': s.difficulty,
      'best_season': s.bestSeason,
      'hazards': s.hazards,
      'access': s.access,
      'notes': s.notes
    };
    return values;
  }

  static async queryAll(): Promise<Site[]> {
    const result: Site[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM site ORDER BY region ASC, name ASC', []);
      try {
        while (rs.goToNextRow()) {
          result.push(SiteDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SiteDao.queryAll failed', e);
      return [];
    }
    return result;
  }

  static async queryById(id: number): Promise<Site | null> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM site WHERE id = ? LIMIT 1', [id]);
      try {
        if (rs.goToNextRow()) {
          return SiteDao.mapRow(rs);
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SiteDao.queryById failed', e);
      return null;
    }
    return null;
  }

  static async insert(s: Site): Promise<number> {
    try {
      const values = SiteDao.toValues(s);
      values['created_at'] = DateUtil.nowTs();
      return await DbUtil.getInstance().insert('site', values);
    } catch (e) {
      console.error('SiteDao.insert failed', e);
      return -1;
    }
  }

  static async update(s: Site): Promise<number> {
    try {
      const values = SiteDao.toValues(s);
      return await DbUtil.getInstance().update(values, 'site', 'id = ?', [s.id]);
    } catch (e) {
      console.error('SiteDao.update failed', e);
      return 0;
    }
  }

  static async remove(id: number): Promise<number> {
    try {
      const db = DbUtil.getInstance();
      await db.exec('UPDATE dive SET site_id = 0 WHERE site_id = ?', [id]);
      return await db.remove('site', 'id = ?', [id]);
    } catch (e) {
      console.error('SiteDao.remove failed', e);
      return 0;
    }
  }

  static async countAll(): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query('SELECT COUNT(*) AS c FROM site', []);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getLong(rs.getColumnIndex('c')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SiteDao.countAll failed', e);
      return 0;
    }
    return 0;
  }

  static async byType(siteType: string): Promise<Site[]> {
    const result: Site[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM site WHERE site_type = ? ORDER BY region ASC, name ASC', [siteType]);
      try {
        while (rs.goToNextRow()) {
          result.push(SiteDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SiteDao.byType failed', e);
      return [];
    }
    return result;
  }

  static async search(kw: string): Promise<Site[]> {
    const result: Site[] = [];
    try {
      const like = '%' + kw + '%';
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM site WHERE name LIKE ? OR region LIKE ? ORDER BY region ASC, name ASC',
        [like, like]);
      try {
        while (rs.goToNextRow()) {
          result.push(SiteDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SiteDao.search failed', e);
      return [];
    }
    return result;
  }

  static async diveCount(siteId: number): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT COUNT(*) AS c FROM dive WHERE site_id = ?', [siteId]);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getLong(rs.getColumnIndex('c')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('SiteDao.diveCount failed', e);
      return 0;
    }
    return 0;
  }
}
