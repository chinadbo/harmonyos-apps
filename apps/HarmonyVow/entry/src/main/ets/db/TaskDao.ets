import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { PrepTask } from '../model/PrepTask';

const TABLE: string = 'prep_task';
const COLUMNS: string[] = ['id', 'title', 'stage', 'done', 'due_date', 'note', 'custom'];

export class TaskDao {
  private getStore(): relationalStore.RdbStore {
    return DbHelper.getInstance().getStore();
  }

  private toModel(rs: relationalStore.ResultSet): PrepTask {
    const t = new PrepTask();
    t.id = rs.getLong(rs.getColumnIndex('id'));
    t.title = rs.getString(rs.getColumnIndex('title'));
    t.stage = rs.getLong(rs.getColumnIndex('stage'));
    t.done = rs.getLong(rs.getColumnIndex('done'));
    t.dueDate = rs.getString(rs.getColumnIndex('due_date'));
    t.note = rs.getString(rs.getColumnIndex('note'));
    t.custom = rs.getLong(rs.getColumnIndex('custom'));
    return t;
  }

  private toBucket(t: PrepTask): relationalStore.ValuesBucket {
    const vb: relationalStore.ValuesBucket = {
      title: t.title,
      stage: t.stage,
      done: t.done,
      due_date: t.dueDate,
      note: t.note,
      custom: t.custom
    };
    return vb;
  }

  async queryAll(): Promise<PrepTask[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.orderByAsc('stage');
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: PrepTask[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryByStage(stage: number): Promise<PrepTask[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('stage', stage);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: PrepTask[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryByDone(done: number): Promise<PrepTask[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('done', done);
    p.orderByAsc('stage');
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: PrepTask[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryById(id: number): Promise<PrepTask | null> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const rs = await this.getStore().query(p, COLUMNS);
    let result: PrepTask | null = null;
    if (rs.goToNextRow()) {
      result = this.toModel(rs);
    }
    rs.close();
    return result;
  }

  async insert(t: PrepTask): Promise<number> {
    const rowId: number = await this.getStore().insert(TABLE, this.toBucket(t));
    if (rowId > 0) {
      t.id = rowId;
    }
    return rowId;
  }

  async batchInsert(list: PrepTask[]): Promise<number> {
    let inserted: number = 0;
    for (let i = 0; i < list.length; i++) {
      const rowId: number = await this.insert(list[i]);
      if (rowId > 0) {
        inserted++;
      }
    }
    return inserted;
  }

  async update(t: PrepTask): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', t.id);
    return await this.getStore().update(this.toBucket(t), p);
  }

  async updateDone(id: number, done: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const vb: relationalStore.ValuesBucket = { done: done };
    return await this.getStore().update(vb, p);
  }

  async delete(id: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    return await this.getStore().delete(p);
  }

  async deleteByStage(stage: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('stage', stage);
    return await this.getStore().delete(p);
  }

  async count(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countDone(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('done', 1);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countByStage(stage: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('stage', stage);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countByStageAndDone(stage: number, done: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('stage', stage);
    p.and();
    p.equalTo('done', done);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countCustom(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('custom', 1);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async clearAll(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.notEqualTo('id', -1);
    return await this.getStore().delete(p);
  }
}
