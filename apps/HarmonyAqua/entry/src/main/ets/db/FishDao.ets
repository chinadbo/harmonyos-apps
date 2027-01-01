import relationalStore from "@ohos.data.relationalStore";
import { Fish } from '../model/Fish';
import { DateUtil } from '../util/DateUtil';
import { DbUtil } from './DbUtil';

const FISH_COLUMNS: string[] = [
  "id", "tank_id", "species_id", "species_name", "nickname", "count",
  "add_date", "status", "note", "created_at"
];

export class FishDao {
  private static readStr(rs: relationalStore.ResultSet, col: string): string {
    const v = rs.getString(rs.getColumnIndex(col));
    return v ? v : "";
  }

  private static readLong(rs: relationalStore.ResultSet, col: string): number {
    const idx = rs.getColumnIndex(col);
    if (rs.isColumnNull(idx)) {
      return 0;
    }
    return rs.getLong(idx);
  }

  private static readRow(rs: relationalStore.ResultSet): Fish {
    const f = new Fish();
    f.id = FishDao.readLong(rs, "id");
    f.tankId = FishDao.readLong(rs, "tank_id");
    f.speciesId = FishDao.readStr(rs, "species_id");
    f.speciesName = FishDao.readStr(rs, "species_name");
    f.nickname = FishDao.readStr(rs, "nickname");
    f.count = FishDao.readLong(rs, "count");
    f.addDate = FishDao.readStr(rs, "add_date");
    f.status = FishDao.readStr(rs, "status");
    f.note = FishDao.readStr(rs, "note");
    f.createdAt = FishDao.readLong(rs, "created_at");
    return f;
  }

  static async listByTank(tankId: number): Promise<Fish[]> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("fish");
    predicates.equalTo("tank_id", tankId);
    predicates.orderByDesc("created_at");
    const rs = await store.query(predicates, FISH_COLUMNS);
    const result: Fish[] = [];
    try {
      while (rs.goToNextRow()) {
        result.push(FishDao.readRow(rs));
      }
    } finally {
      rs.close();
    }
    return result;
  }

  static async insert(f: Fish): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    if (f.createdAt <= 0) {
      f.createdAt = DateUtil.nowTs();
    }
    const v: relationalStore.ValuesBucket = {
      "tank_id": f.tankId,
      "species_id": f.speciesId,
      "species_name": f.speciesName,
      "nickname": f.nickname,
      "count": f.count,
      "add_date": f.addDate,
      "status": f.status,
      "note": f.note,
      "created_at": f.createdAt
    };
    return await store.insert("fish", v);
  }

  static async update(f: Fish): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const v: relationalStore.ValuesBucket = {
      "tank_id": f.tankId,
      "species_id": f.speciesId,
      "species_name": f.speciesName,
      "nickname": f.nickname,
      "count": f.count,
      "add_date": f.addDate,
      "status": f.status,
      "note": f.note
    };
    const predicates = new relationalStore.RdbPredicates("fish");
    predicates.equalTo("id", f.id);
    return await store.update(v, predicates);
  }

  static async remove(id: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("fish");
    predicates.equalTo("id", id);
    return await store.delete(predicates);
  }

  static async removeByTank(tankId: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("fish");
    predicates.equalTo("tank_id", tankId);
    return await store.delete(predicates);
  }

  static async countInTank(tankId: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const args: relationalStore.ValueType[] = [tankId, "在缸"];
    const rs = await store.querySql("SELECT SUM(count) AS c FROM fish WHERE tank_id = ? AND status = ?", args);
    try {
      if (rs.goToNextRow()) {
        const idx = rs.getColumnIndex("c");
        if (rs.isColumnNull(idx)) {
          return 0;
        }
        return rs.getLong(idx);
      }
    } finally {
      rs.close();
    }
    return 0;
  }
}
