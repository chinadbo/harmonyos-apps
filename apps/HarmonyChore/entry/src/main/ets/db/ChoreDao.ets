import relationalStore from '@ohos.data.relationalStore';
import { DbUtil } from './DbUtil';
import { Chore } from '../model/Chore';

const TABLE: string = 'chore';
const COLUMNS: string[] = ['id', 'title', 'icon', 'frequency', 'times', 'per_days', 'category', 'active', 'created_at'];

export class ChoreDao {
  private getStore(): relationalStore.RdbStore {
    return DbUtil.getStore();
  }

  private toModel(rs: relationalStore.ResultSet): Chore {
    const c: Chore = new Chore();
    c.id = rs.getLong(rs.getColumnIndex('id'));
    c.title = rs.getString(rs.getColumnIndex('title'));
    c.icon = rs.getString(rs.getColumnIndex('icon'));
    c.frequency = rs.getString(rs.getColumnIndex('frequency'));
    c.times = rs.getLong(rs.getColumnIndex('times'));
    c.perDays = rs.getLong(rs.getColumnIndex('per_days'));
    c.category = rs.getString(rs.getColumnIndex('category'));
    c.active = rs.getLong(rs.getColumnIndex('active')) === 1;
    c.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
    return c;
  }

  private toBucket(c: Chore): relationalStore.ValuesBucket {
    const vb: relationalStore.ValuesBucket = {
      title: c.title,
      icon: c.icon,
      frequency: c.frequency,
      times: c.times,
      per_days: c.perDays,
      category: c.category,
      active: c.active ? 1 : 0,
      created_at: c.createdAt
    };
    return vb;
  }

  async queryAll(): Promise<Chore[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.orderByAsc('id');
    const rs: relationalStore.ResultSet = await this.getStore().query(p, COLUMNS);
    const list: Chore[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryActive(): Promise<Chore[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('active', 1);
    p.orderByAsc('id');
    const rs: relationalStore.ResultSet = await this.getStore().query(p, COLUMNS);
    const list: Chore[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryById(id: number): Promise<Chore | null> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const rs: relationalStore.ResultSet = await this.getStore().query(p, COLUMNS);
    let result: Chore | null = null;
    if (rs.goToNextRow()) {
      result = this.toModel(rs);
    }
    rs.close();
    return result;
  }

  async insert(c: Chore): Promise<number> {
    const rowId: number = await this.getStore().insert(TABLE, this.toBucket(c));
    if (rowId > 0) {
      c.id = rowId;
    }
    return rowId;
  }

  async update(c: Chore): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', c.id);
    const vb: relationalStore.ValuesBucket = {
      title: c.title,
      icon: c.icon,
      frequency: c.frequency,
      times: c.times,
      per_days: c.perDays,
      category: c.category,
      active: c.active ? 1 : 0
    };
    return await this.getStore().update(vb, p);
  }

  async setActive(id: number, active: boolean): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const vb: relationalStore.ValuesBucket = { active: active ? 1 : 0 };
    return await this.getStore().update(vb, p);
  }

  async delete(id: number): Promise<number> {
    await DbUtil.execute('DELETE FROM chore_log WHERE chore_id = ?', [id]);
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    return await this.getStore().delete(p);
  }

  async count(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs: relationalStore.ResultSet = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countLogs(choreId: number): Promise<number> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT COUNT(*) AS cnt FROM chore_log WHERE chore_id = ?', [choreId]);
    let total: number = 0;
    if (rs.goToNextRow()) {
      total = rs.getLong(rs.getColumnIndex('cnt'));
    }
    rs.close();
    return total;
  }

  async batchInsert(list: Chore[]): Promise<number> {
    let inserted: number = 0;
    for (let i = 0; i < list.length; i++) {
      const rowId: number = await this.insert(list[i]);
      if (rowId > 0) {
        inserted++;
      }
    }
    return inserted;
  }
}
