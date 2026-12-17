import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Bill } from '../model/Bill';
import { todayStr } from '../util/DateUtil';

const TABLE: string = 'bill';

export interface SumResult {
  due: number;
  paid: number;
}

function mapBill(resultSet: relationalStore.ResultSet): Bill {
  const b = new Bill();
  b.id = resultSet.getLong(resultSet.getColumnIndex('id'));
  b.leaseId = resultSet.getLong(resultSet.getColumnIndex('lease_id'));
  b.period = resultSet.getString(resultSet.getColumnIndex('period'));
  b.dueDate = resultSet.getString(resultSet.getColumnIndex('due_date'));
  b.amount = resultSet.getDouble(resultSet.getColumnIndex('amount'));
  b.paid = resultSet.getLong(resultSet.getColumnIndex('paid'));
  b.paidDate = resultSet.getString(resultSet.getColumnIndex('paid_date'));
  b.note = resultSet.getString(resultSet.getColumnIndex('note'));
  return b;
}

export class BillDao {
  static async insertBill(b: Bill): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'lease_id': b.leaseId,
        'period': b.period,
        'due_date': b.dueDate,
        'amount': b.amount,
        'paid': b.paid,
        'paid_date': b.paidDate,
        'note': b.note
      };
      return await store.insert(TABLE, values);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.insertBill failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async updateBill(b: Bill): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'lease_id': b.leaseId,
        'period': b.period,
        'due_date': b.dueDate,
        'amount': b.amount,
        'paid': b.paid,
        'paid_date': b.paidDate,
        'note': b.note
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', b.id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.updateBill failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async markPaid(id: number, paidDate: string): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'paid': 1,
        'paid_date': paidDate
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.markPaid failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async deleteBill(id: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.delete(predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.deleteBill failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryAll(): Promise<Bill[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.orderByDesc('due_date');
      const resultSet = await store.query(predicates);
      const list: Bill[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapBill(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.queryAll failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByLease(leaseId: number): Promise<Bill[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('lease_id', leaseId).orderByDesc('due_date');
      const resultSet = await store.query(predicates);
      const list: Bill[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapBill(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.queryByLease failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByPeriod(period: string): Promise<Bill[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('period', period).orderByDesc('due_date');
      const resultSet = await store.query(predicates);
      const list: Bill[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapBill(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.queryByPeriod failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryExists(leaseId: number, period: string): Promise<boolean> {
    try {
      const store = DbHelper.getInstance().getStore();
      const bindArgs: Array<relationalStore.ValueType> = [leaseId, period];
      const resultSet = await store.querySql(
        'SELECT COUNT(*) AS c FROM bill WHERE lease_id = ? AND period = ?', bindArgs);
      let exists = false;
      try {
        if (resultSet.goToFirstRow()) {
          exists = resultSet.getLong(0) > 0;
        }
      } finally {
        resultSet.close();
      }
      return exists;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.queryExists failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async sumByMonth(period: string): Promise<SumResult> {
    try {
      const store = DbHelper.getInstance().getStore();
      const bindArgs: Array<relationalStore.ValueType> = [period];
      const resultSet = await store.querySql(
        'SELECT SUM(amount) AS due, SUM(CASE WHEN paid = 1 THEN amount ELSE 0 END) AS paid FROM bill WHERE period = ?',
        bindArgs);
      let due = 0;
      let paid = 0;
      try {
        if (resultSet.goToFirstRow()) {
          const dueIndex = resultSet.getColumnIndex('due');
          const paidIndex = resultSet.getColumnIndex('paid');
          if (!resultSet.isColumnNull(dueIndex)) {
            due = resultSet.getDouble(dueIndex);
          }
          if (!resultSet.isColumnNull(paidIndex)) {
            paid = resultSet.getDouble(paidIndex);
          }
        }
      } finally {
        resultSet.close();
      }
      const result: SumResult = {
        due: due,
        paid: paid
      };
      return result;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.sumByMonth failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryOverdue(): Promise<Bill[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const today = todayStr();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('paid', 0).and().lessThan('due_date', today).orderByAsc('due_date');
      const resultSet = await store.query(predicates);
      const list: Bill[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapBill(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`BillDao.queryOverdue failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }
}
