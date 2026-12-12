import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { Guest } from '../model/Guest';

const TABLE: string = 'guest';
const COLUMNS: string[] = ['id', 'name', 'side', 'relation', 'rsvp', 'companions', 'gift', 'table_id', 'phone', 'note'];

export class GuestDao {
  private getStore(): relationalStore.RdbStore {
    return DbHelper.getInstance().getStore();
  }

  private toModel(rs: relationalStore.ResultSet): Guest {
    const g = new Guest();
    g.id = rs.getLong(rs.getColumnIndex('id'));
    g.name = rs.getString(rs.getColumnIndex('name'));
    g.side = rs.getLong(rs.getColumnIndex('side'));
    g.relation = rs.getString(rs.getColumnIndex('relation'));
    g.rsvp = rs.getLong(rs.getColumnIndex('rsvp'));
    g.companions = rs.getLong(rs.getColumnIndex('companions'));
    g.gift = rs.getDouble(rs.getColumnIndex('gift'));
    g.tableId = rs.getLong(rs.getColumnIndex('table_id'));
    g.phone = rs.getString(rs.getColumnIndex('phone'));
    g.note = rs.getString(rs.getColumnIndex('note'));
    return g;
  }

  private toBucket(g: Guest): relationalStore.ValuesBucket {
    const vb: relationalStore.ValuesBucket = {
      name: g.name,
      side: g.side,
      relation: g.relation,
      rsvp: g.rsvp,
      companions: g.companions,
      gift: g.gift,
      table_id: g.tableId,
      phone: g.phone,
      note: g.note
    };
    return vb;
  }

  async queryAll(): Promise<Guest[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: Guest[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryBySide(side: number): Promise<Guest[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('side', side);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: Guest[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryByRsvp(rsvp: number): Promise<Guest[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('rsvp', rsvp);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: Guest[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryByTable(tableId: number): Promise<Guest[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('table_id', tableId);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: Guest[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryById(id: number): Promise<Guest | null> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const rs = await this.getStore().query(p, COLUMNS);
    let result: Guest | null = null;
    if (rs.goToNextRow()) {
      result = this.toModel(rs);
    }
    rs.close();
    return result;
  }

  async insert(g: Guest): Promise<number> {
    const rowId: number = await this.getStore().insert(TABLE, this.toBucket(g));
    if (rowId > 0) {
      g.id = rowId;
    }
    return rowId;
  }

  async update(g: Guest): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', g.id);
    return await this.getStore().update(this.toBucket(g), p);
  }

  async updateTableId(id: number, tableId: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const vb: relationalStore.ValuesBucket = { table_id: tableId };
    return await this.getStore().update(vb, p);
  }

  async delete(id: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    return await this.getStore().delete(p);
  }

  async unassignTable(tableId: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('table_id', tableId);
    const vb: relationalStore.ValuesBucket = { table_id: -1 };
    return await this.getStore().update(vb, p);
  }

  async count(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countBySide(side: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('side', side);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countByRsvp(rsvp: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('rsvp', rsvp);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countByTable(tableId: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('table_id', tableId);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countSeated(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.notEqualTo('table_id', -1);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async sumGift(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['gift']);
    let total: number = 0;
    while (rs.goToNextRow()) {
      total += rs.getDouble(rs.getColumnIndex('gift'));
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
