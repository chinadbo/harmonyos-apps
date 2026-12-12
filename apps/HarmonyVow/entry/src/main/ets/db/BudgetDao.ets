import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { BudgetItem } from '../model/BudgetItem';

const TABLE: string = 'budget_item';
const COLUMNS: string[] = ['id', 'category', 'name', 'planned', 'actual', 'paid', 'vendor', 'note'];

export class BudgetDao {
  private getStore(): relationalStore.RdbStore {
    return DbHelper.getInstance().getStore();
  }

  private toModel(rs: relationalStore.ResultSet): BudgetItem {
    const b = new BudgetItem();
    b.id = rs.getLong(rs.getColumnIndex('id'));
    b.category = rs.getString(rs.getColumnIndex('category'));
    b.name = rs.getString(rs.getColumnIndex('name'));
    b.planned = rs.getDouble(rs.getColumnIndex('planned'));
    b.actual = rs.getDouble(rs.getColumnIndex('actual'));
    b.paid = rs.getLong(rs.getColumnIndex('paid'));
    b.vendor = rs.getString(rs.getColumnIndex('vendor'));
    b.note = rs.getString(rs.getColumnIndex('note'));
    return b;
  }

  private toBucket(b: BudgetItem): relationalStore.ValuesBucket {
    const vb: relationalStore.ValuesBucket = {
      category: b.category,
      name: b.name,
      planned: b.planned,
      actual: b.actual,
      paid: b.paid,
      vendor: b.vendor,
      note: b.note
    };
    return vb;
  }

  async queryAll(): Promise<BudgetItem[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: BudgetItem[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryByCategory(category: string): Promise<BudgetItem[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('category', category);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: BudgetItem[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryByPaid(paid: number): Promise<BudgetItem[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('paid', paid);
    p.orderByAsc('id');
    const rs = await this.getStore().query(p, COLUMNS);
    const list: BudgetItem[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryById(id: number): Promise<BudgetItem | null> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const rs = await this.getStore().query(p, COLUMNS);
    let result: BudgetItem | null = null;
    if (rs.goToNextRow()) {
      result = this.toModel(rs);
    }
    rs.close();
    return result;
  }

  async insert(b: BudgetItem): Promise<number> {
    const rowId: number = await this.getStore().insert(TABLE, this.toBucket(b));
    if (rowId > 0) {
      b.id = rowId;
    }
    return rowId;
  }

  async update(b: BudgetItem): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', b.id);
    return await this.getStore().update(this.toBucket(b), p);
  }

  async updatePaid(id: number, paid: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const vb: relationalStore.ValuesBucket = { paid: paid };
    return await this.getStore().update(vb, p);
  }

  async delete(id: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    return await this.getStore().delete(p);
  }

  async deleteByCategory(category: string): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('category', category);
    return await this.getStore().delete(p);
  }

  async count(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countByCategory(category: string): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('category', category);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countByPaid(paid: number): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('paid', paid);
    const rs = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async sumPlanned(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['planned']);
    let total: number = 0;
    while (rs.goToNextRow()) {
      total += rs.getDouble(rs.getColumnIndex('planned'));
    }
    rs.close();
    return total;
  }

  async sumActual(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs = await this.getStore().query(p, ['actual']);
    let total: number = 0;
    while (rs.goToNextRow()) {
      total += rs.getDouble(rs.getColumnIndex('actual'));
    }
    rs.close();
    return total;
  }

  async sumPaidActual(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('paid', 1);
    const rs = await this.getStore().query(p, ['actual']);
    let total: number = 0;
    while (rs.goToNextRow()) {
      total += rs.getDouble(rs.getColumnIndex('actual'));
    }
    rs.close();
    return total;
  }

  async sumPlannedByCategory(category: string): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('category', category);
    const rs = await this.getStore().query(p, ['planned']);
    let total: number = 0;
    while (rs.goToNextRow()) {
      total += rs.getDouble(rs.getColumnIndex('planned'));
    }
    rs.close();
    return total;
  }

  async sumActualByCategory(category: string): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('category', category);
    const rs = await this.getStore().query(p, ['actual']);
    let total: number = 0;
    while (rs.goToNextRow()) {
      total += rs.getDouble(rs.getColumnIndex('actual'));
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
