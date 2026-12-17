import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Repair } from '../model/Repair';
import { RepairStatus } from '../model/Enums';

const TABLE: string = 'repair';

function mapRepair(resultSet: relationalStore.ResultSet): Repair {
  const r = new Repair();
  r.id = resultSet.getLong(resultSet.getColumnIndex('id'));
  r.roomId = resultSet.getLong(resultSet.getColumnIndex('room_id'));
  r.title = resultSet.getString(resultSet.getColumnIndex('title'));
  r.status = resultSet.getLong(resultSet.getColumnIndex('status'));
  r.cost = resultSet.getDouble(resultSet.getColumnIndex('cost'));
  r.reportDate = resultSet.getString(resultSet.getColumnIndex('report_date'));
  r.doneDate = resultSet.getString(resultSet.getColumnIndex('done_date'));
  r.note = resultSet.getString(resultSet.getColumnIndex('note'));
  return r;
}

export class RepairDao {
  static async insertRepair(r: Repair): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'room_id': r.roomId,
        'title': r.title,
        'status': r.status,
        'cost': r.cost,
        'report_date': r.reportDate,
        'done_date': r.doneDate,
        'note': r.note
      };
      return await store.insert(TABLE, values);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RepairDao.insertRepair failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async updateRepair(r: Repair): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'room_id': r.roomId,
        'title': r.title,
        'status': r.status,
        'cost': r.cost,
        'report_date': r.reportDate,
        'done_date': r.doneDate,
        'note': r.note
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', r.id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RepairDao.updateRepair failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async updateStatus(id: number, status: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'status': status
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RepairDao.updateStatus failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async deleteRepair(id: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.delete(predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RepairDao.deleteRepair failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryAll(): Promise<Repair[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.orderByDesc('report_date').orderByDesc('id');
      const resultSet = await store.query(predicates);
      const list: Repair[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapRepair(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RepairDao.queryAll failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByRoom(roomId: number): Promise<Repair[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('room_id', roomId).orderByDesc('report_date').orderByDesc('id');
      const resultSet = await store.query(predicates);
      const list: Repair[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapRepair(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RepairDao.queryByRoom failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async countByStatus(status: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const bindArgs: Array<relationalStore.ValueType> = [status];
      const resultSet = await store.querySql('SELECT COUNT(*) AS c FROM repair WHERE status = ?', bindArgs);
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
      console.error(`RepairDao.countByStatus failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async finishRepair(id: number, cost: number, doneDate: string): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'status': RepairStatus.DONE,
        'cost': cost,
        'done_date': doneDate
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RepairDao.finishRepair failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }
}
