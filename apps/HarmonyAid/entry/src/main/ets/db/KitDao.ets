import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { KitItem } from '../model/KitItem';
import { todayStr, addDays } from '../util/DateUtil';

export class KitDao {
  async insertItem(item: KitItem): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'name': item.name,
        'quantity': item.quantity,
        'unit': item.unit,
        'expire_date': item.expireDate,
        'location': item.location,
        'checked': item.checked
      };
      const rowId: number = await store.insert('kit_item', values);
      return rowId;
    } catch (err) {
      console.error('[KitDao] insertItem: ' + JSON.stringify(err));
      return 0;
    }
  }

  async updateItem(item: KitItem): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'name': item.name,
        'quantity': item.quantity,
        'unit': item.unit,
        'expire_date': item.expireDate,
        'location': item.location,
        'checked': item.checked
      };
      const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('kit_item');
      predicates.equalTo('id', item.id);
      const rows: number = await store.update(values, predicates);
      return rows;
    } catch (err) {
      console.error('[KitDao] updateItem: ' + JSON.stringify(err));
      return 0;
    }
  }

  async deleteItem(id: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('kit_item');
      predicates.equalTo('id', id);
      const rows: number = await store.delete(predicates);
      return rows;
    } catch (err) {
      console.error('[KitDao] deleteItem: ' + JSON.stringify(err));
      return 0;
    }
  }

  async updateChecked(id: number, checked: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'checked': checked
      };
      const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('kit_item');
      predicates.equalTo('id', id);
      const rows: number = await store.update(values, predicates);
      return rows;
    } catch (err) {
      console.error('[KitDao] updateChecked: ' + JSON.stringify(err));
      return 0;
    }
  }

  async queryAll(): Promise<KitItem[]> {
    const list: KitItem[] = [];
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql(
        'SELECT id, name, quantity, unit, expire_date, location, checked FROM kit_item ORDER BY id DESC');
      while (resultSet.goToNextRow()) {
        const item: KitItem = new KitItem();
        item.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        item.name = resultSet.getString(resultSet.getColumnIndex('name'));
        item.quantity = resultSet.getDouble(resultSet.getColumnIndex('quantity'));
        item.unit = resultSet.getString(resultSet.getColumnIndex('unit'));
        item.expireDate = resultSet.getString(resultSet.getColumnIndex('expire_date'));
        item.location = resultSet.getString(resultSet.getColumnIndex('location'));
        item.checked = resultSet.getLong(resultSet.getColumnIndex('checked'));
        list.push(item);
      }
    } catch (err) {
      console.error('[KitDao] queryAll: ' + JSON.stringify(err));
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
    return list;
  }

  async countAll(): Promise<number> {
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql('SELECT COUNT(*) AS c FROM kit_item');
      if (resultSet.goToFirstRow()) {
        return resultSet.getLong(resultSet.getColumnIndex('c'));
      }
      return 0;
    } catch (err) {
      console.error('[KitDao] countAll: ' + JSON.stringify(err));
      return 0;
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
  }

  async countExpired(): Promise<number> {
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const today: string = todayStr();
      const args: Array<relationalStore.ValueType> = [today];
      resultSet = await store.querySql(
        "SELECT COUNT(*) AS c FROM kit_item WHERE expire_date <> '' AND expire_date < ?", args);
      if (resultSet.goToFirstRow()) {
        return resultSet.getLong(resultSet.getColumnIndex('c'));
      }
      return 0;
    } catch (err) {
      console.error('[KitDao] countExpired: ' + JSON.stringify(err));
      return 0;
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
  }

  async countExpiring(days: number): Promise<number> {
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const today: string = todayStr();
      const end: string = addDays(today, days);
      const args: Array<relationalStore.ValueType> = [today, end];
      resultSet = await store.querySql(
        "SELECT COUNT(*) AS c FROM kit_item WHERE expire_date <> '' AND expire_date >= ? AND expire_date <= ?", args);
      if (resultSet.goToFirstRow()) {
        return resultSet.getLong(resultSet.getColumnIndex('c'));
      }
      return 0;
    } catch (err) {
      console.error('[KitDao] countExpiring: ' + JSON.stringify(err));
      return 0;
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
  }
}
