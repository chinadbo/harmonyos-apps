import relationalStore from "@ohos.data.relationalStore";
import { Dive } from "../model/Dive";
import { DateUtil } from "../util/DateUtil";
import { DbUtil } from "./DbUtil";

export class DiveDao {
  private static mapRow(rs: relationalStore.ResultSet): Dive {
    const d = new Dive();
    d.id = Number(rs.getLong(rs.getColumnIndex('id')));
    d.diveDate = rs.getString(rs.getColumnIndex('dive_date'));
    d.siteId = Number(rs.getLong(rs.getColumnIndex('site_id')));
    d.siteName = rs.getString(rs.getColumnIndex('site_name'));
    d.entryType = rs.getString(rs.getColumnIndex('entry_type'));
    d.diveType = rs.getString(rs.getColumnIndex('dive_type'));
    d.maxDepth = Number(rs.getDouble(rs.getColumnIndex('max_depth')));
    d.avgDepth = Number(rs.getDouble(rs.getColumnIndex('avg_depth')));
    d.durationMin = Number(rs.getLong(rs.getColumnIndex('duration_min')));
    d.waterTemp = Number(rs.getDouble(rs.getColumnIndex('water_temp')));
    d.visibility = Number(rs.getDouble(rs.getColumnIndex('visibility')));
    d.startBar = Number(rs.getDouble(rs.getColumnIndex('start_bar')));
    d.endBar = Number(rs.getDouble(rs.getColumnIndex('end_bar')));
    d.tankSizeL = Number(rs.getDouble(rs.getColumnIndex('tank_size_l')));
    d.gasType = rs.getString(rs.getColumnIndex('gas_type'));
    d.o2Percent = Number(rs.getLong(rs.getColumnIndex('o2_percent')));
    d.suitMm = Number(rs.getDouble(rs.getColumnIndex('suit_mm')));
    d.weightKg = Number(rs.getDouble(rs.getColumnIndex('weight_kg')));
    d.buddy = rs.getString(rs.getColumnIndex('buddy'));
    d.rating = Number(rs.getLong(rs.getColumnIndex('rating')));
    d.notes = rs.getString(rs.getColumnIndex('notes'));
    d.createdAt = Number(rs.getLong(rs.getColumnIndex('created_at')));
    return d;
  }

  private static toValues(d: Dive): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      'dive_date': d.diveDate,
      'site_id': d.siteId,
      'site_name': d.siteName,
      'entry_type': d.entryType,
      'dive_type': d.diveType,
      'max_depth': d.maxDepth,
      'avg_depth': d.avgDepth,
      'duration_min': d.durationMin,
      'water_temp': d.waterTemp,
      'visibility': d.visibility,
      'start_bar': d.startBar,
      'end_bar': d.endBar,
      'tank_size_l': d.tankSizeL,
      'gas_type': d.gasType,
      'o2_percent': d.o2Percent,
      'suit_mm': d.suitMm,
      'weight_kg': d.weightKg,
      'buddy': d.buddy,
      'rating': d.rating,
      'notes': d.notes
    };
    return values;
  }

  static async queryAll(): Promise<Dive[]> {
    const result: Dive[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM dive ORDER BY dive_date DESC, id DESC', []);
      try {
        while (rs.goToNextRow()) {
          result.push(DiveDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.queryAll failed', e);
      return [];
    }
    return result;
  }

  static async queryById(id: number): Promise<Dive | null> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM dive WHERE id = ? LIMIT 1', [id]);
      try {
        if (rs.goToNextRow()) {
          return DiveDao.mapRow(rs);
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.queryById failed', e);
      return null;
    }
    return null;
  }

  static async insert(d: Dive): Promise<number> {
    try {
      const values = DiveDao.toValues(d);
      values['created_at'] = DateUtil.nowTs();
      return await DbUtil.getInstance().insert('dive', values);
    } catch (e) {
      console.error('DiveDao.insert failed', e);
      return -1;
    }
  }

  static async update(d: Dive): Promise<number> {
    try {
      const values = DiveDao.toValues(d);
      return await DbUtil.getInstance().update(values, 'dive', 'id = ?', [d.id]);
    } catch (e) {
      console.error('DiveDao.update failed', e);
      return 0;
    }
  }

  static async remove(id: number): Promise<number> {
    try {
      return await DbUtil.getInstance().remove('dive', 'id = ?', [id]);
    } catch (e) {
      console.error('DiveDao.remove failed', e);
      return 0;
    }
  }

  static async countAll(): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query('SELECT COUNT(*) AS c FROM dive', []);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getLong(rs.getColumnIndex('c')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.countAll failed', e);
      return 0;
    }
    return 0;
  }

  static async countByYear(year: number): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT COUNT(*) AS c FROM dive WHERE dive_date LIKE ?', [year + '-%']);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getLong(rs.getColumnIndex('c')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.countByYear failed', e);
      return 0;
    }
    return 0;
  }

  static async maxDepthAll(): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT COALESCE(MAX(max_depth), 0) AS m FROM dive', []);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getDouble(rs.getColumnIndex('m')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.maxDepthAll failed', e);
      return 0;
    }
    return 0;
  }

  static async avgDepthAll(): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT COALESCE(AVG(max_depth), 0) AS m FROM dive', []);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getDouble(rs.getColumnIndex('m')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.avgDepthAll failed', e);
      return 0;
    }
    return 0;
  }

  static async totalDuration(): Promise<number> {
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT COALESCE(SUM(duration_min), 0) AS s FROM dive', []);
      try {
        if (rs.goToNextRow()) {
          return Number(rs.getDouble(rs.getColumnIndex('s')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.totalDuration failed', e);
      return 0;
    }
    return 0;
  }

  static async bySite(siteId: number): Promise<Dive[]> {
    const result: Dive[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM dive WHERE site_id = ? ORDER BY dive_date DESC, id DESC', [siteId]);
      try {
        while (rs.goToNextRow()) {
          result.push(DiveDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.bySite failed', e);
      return [];
    }
    return result;
  }

  static async search(kw: string): Promise<Dive[]> {
    const result: Dive[] = [];
    try {
      const like = '%' + kw + '%';
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM dive WHERE site_name LIKE ? OR notes LIKE ? OR buddy LIKE ? ORDER BY dive_date DESC, id DESC',
        [like, like, like]);
      try {
        while (rs.goToNextRow()) {
          result.push(DiveDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.search failed', e);
      return [];
    }
    return result;
  }

  static async byYearPrefix(prefix: string): Promise<Dive[]> {
    const result: Dive[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT * FROM dive WHERE dive_date LIKE ? ORDER BY dive_date DESC, id DESC', [prefix + '%']);
      try {
        while (rs.goToNextRow()) {
          result.push(DiveDao.mapRow(rs));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.byYearPrefix failed', e);
      return [];
    }
    return result;
  }

  static async allSiteNames(): Promise<string[]> {
    const result: string[] = [];
    try {
      const rs = await DbUtil.getInstance().query(
        'SELECT DISTINCT site_name FROM dive WHERE site_name <> \'\' ORDER BY site_name ASC', []);
      try {
        while (rs.goToNextRow()) {
          result.push(rs.getString(rs.getColumnIndex('site_name')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('DiveDao.allSiteNames failed', e);
      return [];
    }
    return result;
  }
}
