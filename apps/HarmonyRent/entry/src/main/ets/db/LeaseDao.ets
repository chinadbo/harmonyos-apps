import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Lease } from '../model/Lease';
import { addDays, todayStr } from '../util/DateUtil';

const TABLE: string = 'lease';

function mapLease(resultSet: relationalStore.ResultSet): Lease {
  const l = new Lease();
  l.id = resultSet.getLong(resultSet.getColumnIndex('id'));
  l.roomId = resultSet.getLong(resultSet.getColumnIndex('room_id'));
  l.tenant = resultSet.getString(resultSet.getColumnIndex('tenant'));
  l.phone = resultSet.getString(resultSet.getColumnIndex('phone'));
  l.startDate = resultSet.getString(resultSet.getColumnIndex('start_date'));
  l.endDate = resultSet.getString(resultSet.getColumnIndex('end_date'));
  l.rent = resultSet.getDouble(resultSet.getColumnIndex('rent'));
  l.deposit = resultSet.getDouble(resultSet.getColumnIndex('deposit'));
  l.cycle = resultSet.getLong(resultSet.getColumnIndex('cycle'));
  l.payDay = resultSet.getLong(resultSet.getColumnIndex('pay_day'));
  l.active = resultSet.getLong(resultSet.getColumnIndex('active'));
  l.note = resultSet.getString(resultSet.getColumnIndex('note'));
  return l;
}

export class LeaseDao {
  static async insertLease(l: Lease): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'room_id': l.roomId,
        'tenant': l.tenant,
        'phone': l.phone,
        'start_date': l.startDate,
        'end_date': l.endDate,
        'rent': l.rent,
        'deposit': l.deposit,
        'cycle': l.cycle,
        'pay_day': l.payDay,
        'active': l.active,
        'note': l.note
      };
      return await store.insert(TABLE, values);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.insertLease failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async updateLease(l: Lease): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'room_id': l.roomId,
        'tenant': l.tenant,
        'phone': l.phone,
        'start_date': l.startDate,
        'end_date': l.endDate,
        'rent': l.rent,
        'deposit': l.deposit,
        'cycle': l.cycle,
        'pay_day': l.payDay,
        'active': l.active,
        'note': l.note
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', l.id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.updateLease failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async updateActive(id: number, active: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'active': active
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.updateActive failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async deleteLease(id: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.delete(predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.deleteLease failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryAll(): Promise<Lease[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.orderByDesc('active').orderByAsc('end_date');
      const resultSet = await store.query(predicates);
      const list: Lease[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapLease(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.queryAll failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryById(id: number): Promise<Lease | null> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      const resultSet = await store.query(predicates);
      let result: Lease | null = null;
      try {
        if (resultSet.goToFirstRow()) {
          result = mapLease(resultSet);
        }
      } finally {
        resultSet.close();
      }
      return result;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.queryById failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByRoom(roomId: number): Promise<Lease[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('room_id', roomId).orderByDesc('active').orderByAsc('end_date');
      const resultSet = await store.query(predicates);
      const list: Lease[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapLease(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.queryByRoom failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryActiveByRoom(roomId: number): Promise<Lease | null> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('room_id', roomId).and().equalTo('active', 1).orderByDesc('start_date');
      const resultSet = await store.query(predicates);
      let result: Lease | null = null;
      try {
        if (resultSet.goToFirstRow()) {
          result = mapLease(resultSet);
        }
      } finally {
        resultSet.close();
      }
      return result;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.queryActiveByRoom failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryExpiring(days: number): Promise<Lease[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const today = todayStr();
      const limit = addDays(today, days);
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('active', 1)
        .and()
        .greaterThanOrEqualTo('end_date', today)
        .and()
        .lessThanOrEqualTo('end_date', limit)
        .orderByAsc('end_date');
      const resultSet = await store.query(predicates);
      const list: Lease[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapLease(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.queryExpiring failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async countActive(): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const resultSet = await store.querySql('SELECT COUNT(*) AS c FROM lease WHERE active = 1');
      let count = 0;
      try {
        if (resultSet.goToFirstRow()) {
          count = resultSet.getLong(0);
        }
      } finally {
        resultSet.close();
      }
      return count;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`LeaseDao.countActive failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }
}
