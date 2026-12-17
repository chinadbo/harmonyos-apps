import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Offer } from '../model/Offer';
import { OfferStatus } from '../model/Enums';

export class OfferDao {
  private rowToOffer(rs: relationalStore.ResultSet): Offer {
    const offer: Offer = new Offer();
    offer.id = rs.getLong(rs.getColumnIndex('id'));
    offer.jobId = rs.getLong(rs.getColumnIndex('job_id'));
    offer.salaryMonth = rs.getDouble(rs.getColumnIndex('salary_month'));
    offer.monthsPerYear = rs.getLong(rs.getColumnIndex('months_per_year'));
    offer.bonus = rs.getDouble(rs.getColumnIndex('bonus'));
    offer.stockPerYear = rs.getDouble(rs.getColumnIndex('stock_per_year'));
    offer.city = rs.getString(rs.getColumnIndex('city'));
    offer.cityFactor = rs.getDouble(rs.getColumnIndex('city_factor'));
    offer.scoreGrowth = rs.getLong(rs.getColumnIndex('score_growth'));
    offer.scoreStable = rs.getLong(rs.getColumnIndex('score_stable'));
    offer.deadline = rs.getString(rs.getColumnIndex('deadline'));
    offer.status = rs.getLong(rs.getColumnIndex('status')) as OfferStatus;
    offer.note = rs.getString(rs.getColumnIndex('note'));
    return offer;
  }

  async insertOffer(o: Offer): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'job_id': o.jobId,
        'salary_month': o.salaryMonth,
        'months_per_year': o.monthsPerYear,
        'bonus': o.bonus,
        'stock_per_year': o.stockPerYear,
        'city': o.city,
        'city_factor': o.cityFactor,
        'score_growth': o.scoreGrowth,
        'score_stable': o.scoreStable,
        'deadline': o.deadline,
        'status': o.status,
        'note': o.note
      };
      return await store.insert('offer', values);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.insertOffer failed: ${err.code} ${err.message}`);
      return -1;
    }
  }

  async updateOffer(o: Offer): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const sql: string = 'UPDATE offer SET job_id = ?, salary_month = ?, months_per_year = ?, bonus = ?, ' +
        'stock_per_year = ?, city = ?, city_factor = ?, score_growth = ?, score_stable = ?, deadline = ?, ' +
        'status = ?, note = ? WHERE id = ?';
      const args: Array<relationalStore.ValueType> = [
        o.jobId, o.salaryMonth, o.monthsPerYear, o.bonus, o.stockPerYear,
        o.city, o.cityFactor, o.scoreGrowth, o.scoreStable, o.deadline, o.status, o.note, o.id
      ];
      await store.executeSql(sql, args);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.updateOffer failed: ${err.code} ${err.message}`);
    }
  }

  async updateStatus(id: number, status: OfferStatus): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('UPDATE offer SET status = ? WHERE id = ?', [status, id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.updateStatus failed: ${err.code} ${err.message}`);
    }
  }

  async deleteOffer(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM offer WHERE id = ?', [id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.deleteOffer failed: ${err.code} ${err.message}`);
    }
  }

  async queryAll(): Promise<Offer[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM offer ORDER BY id DESC');
      const list: Offer[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToOffer(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.queryAll failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryById(id: number): Promise<Offer | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM offer WHERE id = ?', [id]);
      if (rs.goToNextRow()) {
        return this.rowToOffer(rs);
      }
      return null;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.queryById failed: ${err.code} ${err.message}`);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async countByStatus(status: OfferStatus): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT COUNT(*) AS c FROM offer WHERE status = ?', [status]);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.countByStatus failed: ${err.code} ${err.message}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async countAll(): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT COUNT(*) AS c FROM offer');
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`OfferDao.countAll failed: ${err.code} ${err.message}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }
}
