import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Property } from '../model/Property';

const TABLE: string = 'property';

function mapProperty(resultSet: relationalStore.ResultSet): Property {
  const p = new Property();
  p.id = resultSet.getLong(resultSet.getColumnIndex('id'));
  p.name = resultSet.getString(resultSet.getColumnIndex('name'));
  p.address = resultSet.getString(resultSet.getColumnIndex('address'));
  p.type = resultSet.getString(resultSet.getColumnIndex('type'));
  p.note = resultSet.getString(resultSet.getColumnIndex('note'));
  return p;
}

export class PropertyDao {
  static async insertProperty(p: Property): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'name': p.name,
        'address': p.address,
        'type': p.type,
        'note': p.note
      };
      return await store.insert(TABLE, values);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`PropertyDao.insertProperty failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async updateProperty(p: Property): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'name': p.name,
        'address': p.address,
        'type': p.type,
        'note': p.note
      };
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', p.id);
      return await store.update(values, predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`PropertyDao.updateProperty failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async deleteProperty(id: number): Promise<number> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      return await store.delete(predicates);
    } catch (e) {
      const err = e as BusinessError;
      console.error(`PropertyDao.deleteProperty failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryAll(): Promise<Property[]> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.orderByAsc('id');
      const resultSet = await store.query(predicates);
      const list: Property[] = [];
      try {
        while (resultSet.goToNextRow()) {
          list.push(mapProperty(resultSet));
        }
      } finally {
        resultSet.close();
      }
      return list;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`PropertyDao.queryAll failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }

  static async queryById(id: number): Promise<Property | null> {
    try {
      const store = DbHelper.getInstance().getStore();
      const predicates = new relationalStore.RdbPredicates(TABLE);
      predicates.equalTo('id', id);
      const resultSet = await store.query(predicates);
      let result: Property | null = null;
      try {
        if (resultSet.goToFirstRow()) {
          result = mapProperty(resultSet);
        }
      } finally {
        resultSet.close();
      }
      return result;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`PropertyDao.queryById failed. code=${err.code}, message=${err.message}`);
      throw err;
    }
  }
}
