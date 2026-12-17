import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Meter } from '../model/Meter';

const TABLE: string = 'meter';

function mapMeter(resultSet: relationalStore.ResultSet): Meter {
  const m = new Meter();
  m.id = resultSet.getLong(resultSet.getColumnIndex('id'));
  m.roomId = resultSet.getLong(resultSet.getColumnIndex('room_id'));
  m.kind = resultSet.getLong(resultSet.getColumnIndex('kind'));
  m.period = resultSet.getString(resultSet.getColumnIndex('period'));
  m.prev = resultSet.getDouble(resultSet.getColumnIndex('prev'));
  m.curr = resultSet.getDouble(resultSet.getColumnIndex('curr'));
  m.usage = resultSet.getDouble(resultSet.getColumnIndex('usage'));
  m.price = resultSet.getDouble(resultSet.getColumnIndex('price'));
  m.cost = resultSet.getDouble(resultSet.getColumnIndex('cost'));
  m.date = resultSet.getString(resultSet.getColumnIndex('date'));
  return m;
}

export class MeterDao {
  static async insertMeter(m: Meter): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'room_id': m.roomId,
        'kind': m.kind,
        'period': m.period,
        'prev': m.prev,
        'curr': m.curr,
        'usage': m.usage,
        'price': m.price,
        'cost': m.cost,
        'date': m.date
      };
      return await store.insert(TABLE, values);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`MeterDao.insertMeter failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async deleteMeter(id: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.delete(predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`MeterDao.deleteMeter failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryAll(): Promise<Meter[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.orderByDesc('date').orderByDesc('id');
      const resultSet = await store.query(predicates);
      const list: Meter[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapMeter(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`MeterDao.queryAll failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByRoom(roomId: number): Promise<Meter[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('room_id', roomId).orderByDesc('date').orderByDesc('id');
      const resultSet = await store.query(predicates);
      const list: Meter[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapMeter(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`MeterDao.queryByRoom failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByKind(kind: number): Promise<Meter[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('kind', kind).orderByDesc('date').orderByDesc('id');
      const resultSet = await store.query(predicates);
      const list: Meter[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapMeter(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`MeterDao.queryByKind failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async latestByRoomKind(roomId: number, kind: number): Promise<Meter | null> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('room_id', roomId)
        .and()
        .equalTo('kind', kind)
        .orderByDesc('date')
        .orderByDesc('id')
        .limitAs(1);
      const resultSet = await store.query(predicates);
      let result: Meter | null = null;
      try {
        if (resultSet.goToFirstRow()) {
          result = mapMeter(resultSet);
        }
      } finally {
        resultSet.close();
      }
      return result;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`MeterDao.latestByRoomKind failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByPeriod(period: string): Promise<Meter[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('period', period).orderByAsc('room_id').orderByAsc('kind');
      const resultSet = await store.query(predicates);
      const list: Meter[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapMeter(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`MeterDao.queryByPeriod failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }
}
