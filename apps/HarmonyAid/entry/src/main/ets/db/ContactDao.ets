import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { Contact } from '../model/Contact';

export class ContactDao {
  async insertContact(c: Contact): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'name': c.name,
        'relation': c.relation,
        'phone': c.phone,
        'primary_flag': c.primaryFlag
      };
      const rowId: number = await store.insert('contact', values);
      return rowId;
    } catch (err) {
      console.error('[ContactDao] insertContact: ' + JSON.stringify(err));
      return 0;
    }
  }

  async updateContact(c: Contact): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'name': c.name,
        'relation': c.relation,
        'phone': c.phone,
        'primary_flag': c.primaryFlag
      };
      const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('contact');
      predicates.equalTo('id', c.id);
      const rows: number = await store.update(values, predicates);
      return rows;
    } catch (err) {
      console.error('[ContactDao] updateContact: ' + JSON.stringify(err));
      return 0;
    }
  }

  async deleteContact(id: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('contact');
      predicates.equalTo('id', id);
      const rows: number = await store.delete(predicates);
      return rows;
    } catch (err) {
      console.error('[ContactDao] deleteContact: ' + JSON.stringify(err));
      return 0;
    }
  }

  async setPrimary(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const clearValues: relationalStore.ValuesBucket = {
        'primary_flag': 0
      };
      const clearPredicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('contact');
      await store.update(clearValues, clearPredicates);

      const setValues: relationalStore.ValuesBucket = {
        'primary_flag': 1
      };
      const setPredicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('contact');
      setPredicates.equalTo('id', id);
      await store.update(setValues, setPredicates);
    } catch (err) {
      console.error('[ContactDao] setPrimary: ' + JSON.stringify(err));
    }
  }

  async queryAll(): Promise<Contact[]> {
    const list: Contact[] = [];
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql(
        'SELECT id, name, relation, phone, primary_flag FROM contact ORDER BY primary_flag DESC, id DESC');
      while (resultSet.goToNextRow()) {
        const c: Contact = new Contact();
        c.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        c.name = resultSet.getString(resultSet.getColumnIndex('name'));
        c.relation = resultSet.getString(resultSet.getColumnIndex('relation'));
        c.phone = resultSet.getString(resultSet.getColumnIndex('phone'));
        c.primaryFlag = resultSet.getLong(resultSet.getColumnIndex('primary_flag'));
        list.push(c);
      }
    } catch (err) {
      console.error('[ContactDao] queryAll: ' + JSON.stringify(err));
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
      resultSet = await store.querySql('SELECT COUNT(*) AS c FROM contact');
      if (resultSet.goToFirstRow()) {
        return resultSet.getLong(resultSet.getColumnIndex('c'));
      }
      return 0;
    } catch (err) {
      console.error('[ContactDao] countAll: ' + JSON.stringify(err));
      return 0;
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
  }
}
