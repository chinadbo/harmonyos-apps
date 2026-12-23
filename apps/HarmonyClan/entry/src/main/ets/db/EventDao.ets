import relationalStore from '@ohos.data.relationalStore';
import { FamilyEvent } from '../model/FamilyEvent';
import { DbUtil } from './DbUtil';
import { fmtYear, nowTs } from '../util/DateUtil';

const TABLE: string = 'family_event';

function rowToEvent(rs: relationalStore.ResultSet): FamilyEvent {
  const e: FamilyEvent = new FamilyEvent();
  e.id = rs.getLong(rs.getColumnIndex('id'));
  e.personId = rs.getLong(rs.getColumnIndex('person_id'));
  e.title = rs.getString(rs.getColumnIndex('title'));
  e.type = rs.getString(rs.getColumnIndex('type'));
  e.dateStr = rs.getString(rs.getColumnIndex('date_str'));
  e.year = rs.getLong(rs.getColumnIndex('year'));
  e.note = rs.getString(rs.getColumnIndex('note'));
  e.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
  return e;
}

function parseYear(dateStr: string): number {
  const s: string = fmtYear(dateStr);
  if (!s) {
    return 0;
  }
  const n: number = parseInt(s, 10);
  return isNaN(n) ? 0 : n;
}

function eventToBucket(e: FamilyEvent): relationalStore.ValuesBucket {
  const vals: relationalStore.ValuesBucket = {
    'person_id': e.personId,
    'title': e.title,
    'type': e.type,
    'date_str': e.dateStr,
    'year': parseYear(e.dateStr),
    'note': e.note
  };
  return vals;
}

async function queryEvents(sql: string, args: Array<relationalStore.ValueType>): Promise<FamilyEvent[]> {
  const list: FamilyEvent[] = [];
  let rs: relationalStore.ResultSet | null = null;
  try {
    rs = await DbUtil.getInstance().query(sql, args);
    while (rs.goToNextRow()) {
      list.push(rowToEvent(rs));
    }
  } catch (e) {
    console.error(`EventDao query failed: ${sql} error=${JSON.stringify(e)}`);
    return [];
  } finally {
    if (rs !== null) {
      rs.close();
    }
  }
  return list;
}

export class EventDao {
  static async insert(e: FamilyEvent): Promise<number> {
    const vals: relationalStore.ValuesBucket = eventToBucket(e);
    vals['created_at'] = e.createdAt > 0 ? e.createdAt : nowTs();
    return DbUtil.getInstance().insert(TABLE, vals);
  }

  static async update(e: FamilyEvent): Promise<number> {
    const vals: relationalStore.ValuesBucket = eventToBucket(e);
    return DbUtil.getInstance().update(vals, `${TABLE} WHERE id = ?`, [e.id]);
  }

  static async remove(id: number): Promise<number> {
    return DbUtil.getInstance().delete(`${TABLE} WHERE id = ?`, [id]);
  }

  static async queryAll(): Promise<FamilyEvent[]> {
    return queryEvents(`SELECT * FROM ${TABLE} ORDER BY year DESC, date_str DESC`, []);
  }

  static async byYear(year: number): Promise<FamilyEvent[]> {
    return queryEvents(`SELECT * FROM ${TABLE} WHERE year = ? ORDER BY date_str DESC`, [year]);
  }

  static async ofPerson(personId: number): Promise<FamilyEvent[]> {
    return queryEvents(
      `SELECT * FROM ${TABLE} WHERE person_id = ? ORDER BY year DESC, date_str DESC`,
      [personId]
    );
  }

  static async years(): Promise<number[]> {
    const list: number[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(
        `SELECT DISTINCT year FROM ${TABLE} ORDER BY year DESC`,
        []
      );
      while (rs.goToNextRow()) {
        list.push(rs.getLong(rs.getColumnIndex('year')));
      }
    } catch (e) {
      console.error(`EventDao years failed error=${JSON.stringify(e)}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return list;
  }

  static async search(kw: string): Promise<FamilyEvent[]> {
    const like: string = '%' + kw + '%';
    return queryEvents(
      `SELECT * FROM ${TABLE} WHERE title LIKE ? OR note LIKE ? OR type LIKE ? ORDER BY year DESC, date_str DESC`,
      [like, like, like]
    );
  }

  static async deleteByPerson(personId: number): Promise<number> {
    return DbUtil.getInstance().delete(`${TABLE} WHERE person_id = ?`, [personId]);
  }

  static async deleteById(id: number): Promise<number> {
    return DbUtil.getInstance().delete(`${TABLE} WHERE id = ?`, [id]);
  }
}
