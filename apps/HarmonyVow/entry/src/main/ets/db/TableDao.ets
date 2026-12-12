import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { SeatTable } from '../model/SeatTable';

const TABLE: string = 'seat_table';
const COLUMNS: string[] = ['id', 'name', 'capacity', 'kind'];

export class TableDao {
  private getStore(): relationalStore.RdbStore {
    return DbHelper.getInstance().getStore();
  }

  private toModel(rs: relationalStore.ResultSet): SeatTable {
    const t = new SeatTable();
    t.id = rs.getLong(rs.getColumnIndex('id'));
    t.name = rs.getString(rs.getColumnIndex('name'));
    t.capacity = rs.getLong(rs.getColumnIndex('capacity'));
    t.kind = rs.getLong(rs.getColumnIndex('kind'));
    return t;
  }

  private toBucket(t: SeatTable): relationalStore.ValuesBucket {
    const vb: relationalStore.ValuesBucket = {
      name: t.name,
      capacity: t.capacity,
      kind: t.kind
    };
    return vb;
  }

  async queryAll(): Promise<SeatTable[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: SeatTable[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryByKind(kind: number): Promise<SeatTable[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('kind', kind);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: SeatTable[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryById(id: number): Promise<SeatTable | null> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const rs = await this.getStore().query(p, COLUMNS);
    let result: SeatTable | null = null;
    if (rs.goToNextRow()) {
      result = this.toModel(rs);
    }
    rs.close();
    return result;
  }

  async insert(t: SeatTable): Promise<number> {
    const rowId: number = await this.getStore().insert(TABLE, this.toBucket(t));
    if (rowId > 0) {
      t.id = rowId;
    }
    return rowId;
  }

  async update(t: SeatTable): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', t.id);
    return await this.getStore().update(this.toBucket(t), p);
  }

  async delete(id: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    return await this.getStore().delete(p);
  }

  async count(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countByKind(kind: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('kind', kind);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async totalCapacity(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['capacity']);
    let total: number = 0;
    while (rs.goToNextRow()) {
      total += rs.getLong(rs.getColumnIndex('capacity'));
    }
    rs.close();
    return total;
  }

  async clearAll(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.notEqualTo('id', -1);
    return await this.getStore().delete(p);
  }
}
