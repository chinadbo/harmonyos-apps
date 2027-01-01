import relationalStore from "@ohos.data.relationalStore";
import { Tank } from '../model/Tank';
import { DateUtil } from '../util/DateUtil';
import { DbUtil } from './DbUtil';

const TANK_COLUMNS: string[] = [
  "id", "name", "type", "capacity_l", "setup_date", "filter_type", "substrate",
  "co2", "light_hours", "target_temp", "change_cycle", "notes", "created_at"
];

export class TankDao {
  private static readStr(rs: relationalStore.ResultSet, col: string): string {
    const v = rs.getString(rs.getColumnIndex(col));
    return v ? v : "";
  }

  private static readNum(rs: relationalStore.ResultSet, col: string): number {
    const idx = rs.getColumnIndex(col);
    if (rs.isColumnNull(idx)) {
      return 0;
    }
    return rs.getDouble(idx);
  }

  private static readLong(rs: relationalStore.ResultSet, col: string): number {
    const idx = rs.getColumnIndex(col);
    if (rs.isColumnNull(idx)) {
      return 0;
    }
    return rs.getLong(idx);
  }

  private static readRow(rs: relationalStore.ResultSet): Tank {
    const t = new Tank();
    t.id = TankDao.readLong(rs, "id");
    t.name = TankDao.readStr(rs, "name");
    t.type = TankDao.readStr(rs, "type");
    t.capacityL = TankDao.readNum(rs, "capacity_l");
    t.setupDate = TankDao.readStr(rs, "setup_date");
    t.filterType = TankDao.readStr(rs, "filter_type");
    t.substrate = TankDao.readStr(rs, "substrate");
    t.co2 = TankDao.readLong(rs, "co2");
    t.lightHours = TankDao.readNum(rs, "light_hours");
    t.targetTemp = TankDao.readNum(rs, "target_temp");
    t.changeCycle = TankDao.readLong(rs, "change_cycle");
    t.notes = TankDao.readStr(rs, "notes");
    t.createdAt = TankDao.readLong(rs, "created_at");
    return t;
  }

  static async list(): Promise<Tank[]> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("tank");
    predicates.orderByDesc("created_at");
    const rs = await store.query(predicates, TANK_COLUMNS);
    const result: Tank[] = [];
    try {
      while (rs.goToNextRow()) {
        result.push(TankDao.readRow(rs));
      }
    } finally {
      rs.close();
    }
    return result;
  }

  static async byId(id: number): Promise<Tank | null> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("tank");
    predicates.equalTo("id", id);
    const rs = await store.query(predicates, TANK_COLUMNS);
    try {
      if (rs.goToNextRow()) {
        return TankDao.readRow(rs);
      }
    } finally {
      rs.close();
    }
    return null;
  }

  static async insert(t: Tank): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    if (t.createdAt <= 0) {
      t.createdAt = DateUtil.nowTs();
    }
    const v: relationalStore.ValuesBucket = {
      "name": t.name,
      "type": t.type,
      "capacity_l": t.capacityL,
      "setup_date": t.setupDate,
      "filter_type": t.filterType,
      "substrate": t.substrate,
      "co2": t.co2,
      "light_hours": t.lightHours,
      "target_temp": t.targetTemp,
      "change_cycle": t.changeCycle,
      "notes": t.notes,
      "created_at": t.createdAt
    };
    return await store.insert("tank", v);
  }

  static async update(t: Tank): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const v: relationalStore.ValuesBucket = {
      "name": t.name,
      "type": t.type,
      "capacity_l": t.capacityL,
      "setup_date": t.setupDate,
      "filter_type": t.filterType,
      "substrate": t.substrate,
      "co2": t.co2,
      "light_hours": t.lightHours,
      "target_temp": t.targetTemp,
      "change_cycle": t.changeCycle,
      "notes": t.notes
    };
    const predicates = new relationalStore.RdbPredicates("tank");
    predicates.equalTo("id", t.id);
    return await store.update(v, predicates);
  }

  static async remove(id: number): Promise<number> {
    const store = DbUtil.getInstance().getStore();
    const predicates = new relationalStore.RdbPredicates("tank");
    predicates.equalTo("id", id);
    return await store.delete(predicates);
  }

  static async countByType(): Promise<Map<string, number>> {
    const store = DbUtil.getInstance().getStore();
    const rs = await store.querySql("SELECT type, COUNT(*) AS c FROM tank GROUP BY type");
    const result: Map<string, number> = new Map<string, number>();
    try {
      while (rs.goToNextRow()) {
        const type = TankDao.readStr(rs, "type");
        const c = TankDao.readLong(rs, "c");
        const prev = result.get(type);
        result.set(type, (prev === undefined ? 0 : prev) + c);
      }
    } finally {
      rs.close();
    }
    return result;
  }
}
