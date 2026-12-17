import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Room } from '../model/Room';

const TABLE: string = 'room';

function mapRoom(resultSet: relationalStore.ResultSet): Room {
  const r = new Room();
  r.id = resultSet.getLong(resultSet.getColumnIndex('id'));
  r.propertyId = resultSet.getLong(resultSet.getColumnIndex('property_id'));
  r.name = resultSet.getString(resultSet.getColumnIndex('name'));
  r.area = resultSet.getDouble(resultSet.getColumnIndex('area'));
  r.rent = resultSet.getDouble(resultSet.getColumnIndex('rent'));
  r.status = resultSet.getLong(resultSet.getColumnIndex('status'));
  r.note = resultSet.getString(resultSet.getColumnIndex('note'));
  return r;
}

export class RoomDao {
  static async insertRoom(r: Room): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'property_id': r.propertyId,
        'name': r.name,
        'area': r.area,
        'rent': r.rent,
        'status': r.status,
        'note': r.note
      };
      return await store.insert(TABLE, values);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RoomDao.insertRoom failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async updateRoom(r: Room): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'property_id': r.propertyId,
        'name': r.name,
        'area': r.area,
        'rent': r.rent,
        'status': r.status,
        'note': r.note
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', r.id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RoomDao.updateRoom failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async deleteRoom(id: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.delete(predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RoomDao.deleteRoom failed. code=${err.code}, message=${err.message}`);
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
      console.error(`RoomDao.updateStatus failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryAll(): Promise<Room[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.orderByAsc('property_id').orderByAsc('id');
      const resultSet = await store.query(predicates);
      const list: Room[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapRoom(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RoomDao.queryAll failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryByProperty(propertyId: number): Promise<Room[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('property_id', propertyId).orderByAsc('id');
      const resultSet = await store.query(predicates);
      const list: Room[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapRoom(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RoomDao.queryByProperty failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryById(id: number): Promise<Room | null> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      const resultSet = await store.query(predicates);
      let result: Room | null = null;
      try {
        if (resultSet.goToFirstRow()) {
          result = mapRoom(resultSet);
        }
      } finally {
        resultSet.close();
      }
      return result;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`RoomDao.queryById failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async countByProperty(propertyId: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const bindArgs: Array<relationalStore.ValueType> = [propertyId];
      const resultSet = await store.querySql('SELECT COUNT(*) AS c FROM room WHERE property_id = ?', bindArgs);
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
      console.error(`RoomDao.countByProperty failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async countByStatus(status: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const bindArgs: Array<relationalStore.ValueType> = [status];
      const resultSet = await store.querySql('SELECT COUNT(*) AS c FROM room WHERE status = ?', bindArgs);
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
      console.error(`RoomDao.countByStatus failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }
}
