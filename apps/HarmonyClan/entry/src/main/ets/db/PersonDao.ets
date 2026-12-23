import relationalStore from '@ohos.data.relationalStore';
import { Person } from '../model/Person';
import { DbUtil } from './DbUtil';
import { EventDao } from './EventDao';
import { nowTs } from '../util/DateUtil';

const TABLE: string = 'person';

function rowToPerson(rs: relationalStore.ResultSet): Person {
  const p: Person = new Person();
  p.id = rs.getLong(rs.getColumnIndex('id'));
  p.name = rs.getString(rs.getColumnIndex('name'));
  p.gender = rs.getLong(rs.getColumnIndex('gender'));
  p.generation = rs.getLong(rs.getColumnIndex('generation'));
  p.title = rs.getString(rs.getColumnIndex('title'));
  p.birth = rs.getString(rs.getColumnIndex('birth'));
  p.death = rs.getString(rs.getColumnIndex('death'));
  p.hometown = rs.getString(rs.getColumnIndex('hometown'));
  p.photo = rs.getString(rs.getColumnIndex('photo'));
  p.note = rs.getString(rs.getColumnIndex('note'));
  p.fatherId = rs.getLong(rs.getColumnIndex('father_id'));
  p.motherId = rs.getLong(rs.getColumnIndex('mother_id'));
  p.spouseId = rs.getLong(rs.getColumnIndex('spouse_id'));
  p.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
  return p;
}

function personToBucket(p: Person): relationalStore.ValuesBucket {
  const vals: relationalStore.ValuesBucket = {
    'name': p.name,
    'gender': p.gender,
    'generation': p.generation,
    'title': p.title,
    'birth': p.birth,
    'death': p.death,
    'hometown': p.hometown,
    'photo': p.photo,
    'note': p.note,
    'father_id': p.fatherId,
    'mother_id': p.motherId,
    'spouse_id': p.spouseId
  };
  return vals;
}

async function queryPersons(sql: string, args: Array<relationalStore.ValueType>): Promise<Person[]> {
  const list: Person[] = [];
  let rs: relationalStore.ResultSet | null = null;
  try {
    rs = await DbUtil.getInstance().query(sql, args);
    while (rs.goToNextRow()) {
      list.push(rowToPerson(rs));
    }
  } catch (e) {
    console.error(`PersonDao query failed: ${sql} error=${JSON.stringify(e)}`);
    return [];
  } finally {
    if (rs !== null) {
      rs.close();
    }
  }
  return list;
}

export class PersonDao {
  static async queryAll(): Promise<Person[]> {
    return queryPersons(`SELECT * FROM ${TABLE} ORDER BY generation ASC, id ASC`, []);
  }

  static async queryById(id: number): Promise<Person | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(`SELECT * FROM ${TABLE} WHERE id = ?`, [id]);
      if (rs.goToNextRow()) {
        return rowToPerson(rs);
      }
      return null;
    } catch (e) {
      console.error(`PersonDao queryById failed id=${id} error=${JSON.stringify(e)}`);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async insert(p: Person): Promise<number> {
    const vals: relationalStore.ValuesBucket = personToBucket(p);
    vals['created_at'] = nowTs();
    return DbUtil.getInstance().insert(TABLE, vals);
  }

  static async update(p: Person): Promise<number> {
    const vals: relationalStore.ValuesBucket = personToBucket(p);
    return DbUtil.getInstance().update(vals, `${TABLE} WHERE id = ?`, [p.id]);
  }

  static async remove(id: number): Promise<number> {
    const db: DbUtil = DbUtil.getInstance();
    await db.update({ 'father_id': 0 }, `${TABLE} WHERE father_id = ?`, [id]);
    await db.update({ 'mother_id': 0 }, `${TABLE} WHERE mother_id = ?`, [id]);
    await db.update({ 'spouse_id': 0 }, `${TABLE} WHERE spouse_id = ?`, [id]);
    await EventDao.deleteByPerson(id);
    return db.delete(`${TABLE} WHERE id = ?`, [id]);
  }

  static async countAll(): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(`SELECT COUNT(*) AS c FROM ${TABLE}`, []);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      console.error(`PersonDao countAll failed error=${JSON.stringify(e)}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async search(kw: string): Promise<Person[]> {
    const like: string = '%' + kw + '%';
    return queryPersons(
      `SELECT * FROM ${TABLE} WHERE name LIKE ? OR title LIKE ? OR hometown LIKE ? ORDER BY generation ASC, id ASC`,
      [like, like, like]
    );
  }

  static async byGeneration(): Promise<Person[]> {
    return queryPersons(`SELECT * FROM ${TABLE} ORDER BY generation ASC, birth ASC`, []);
  }

  static async hasChildren(id: number): Promise<boolean> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(
        `SELECT COUNT(*) AS c FROM ${TABLE} WHERE father_id = ? OR mother_id = ?`,
        [id, id]
      );
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c')) > 0;
      }
      return false;
    } catch (e) {
      console.error(`PersonDao hasChildren failed id=${id} error=${JSON.stringify(e)}`);
      return false;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async spouseOf(id: number): Promise<Person | null> {
    let rs: relationalStore.ResultSet | null = null;
    let spouseId: number = 0;
    try {
      rs = await DbUtil.getInstance().query(`SELECT spouse_id FROM ${TABLE} WHERE id = ?`, [id]);
      if (rs.goToNextRow()) {
        spouseId = rs.getLong(rs.getColumnIndex('spouse_id'));
      }
    } catch (e) {
      console.error(`PersonDao spouseOf failed id=${id} error=${JSON.stringify(e)}`);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    if (spouseId <= 0) {
      return null;
    }
    return PersonDao.queryById(spouseId);
  }
}
