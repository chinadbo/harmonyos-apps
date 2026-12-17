import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Interview } from '../model/Interview';
import { InterviewMode, InterviewRound } from '../model/Enums';
import { todayStr } from '../util/DateUtil';

export class InterviewDao {
  private rowToInterview(rs: relationalStore.ResultSet): Interview {
    const itv: Interview = new Interview();
    itv.id = rs.getLong(rs.getColumnIndex('id'));
    itv.jobId = rs.getLong(rs.getColumnIndex('job_id'));
    itv.round = rs.getLong(rs.getColumnIndex('round')) as InterviewRound;
    itv.date = rs.getString(rs.getColumnIndex('date'));
    itv.time = rs.getString(rs.getColumnIndex('time'));
    itv.mode = rs.getLong(rs.getColumnIndex('mode')) as InterviewMode;
    itv.interviewer = rs.getString(rs.getColumnIndex('interviewer'));
    itv.durationMin = rs.getLong(rs.getColumnIndex('duration_min'));
    itv.rating = rs.getLong(rs.getColumnIndex('rating'));
    itv.feedback = rs.getString(rs.getColumnIndex('feedback'));
    return itv;
  }

  async insertInterview(itv: Interview): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'job_id': itv.jobId,
        'round': itv.round,
        'date': itv.date,
        'time': itv.time,
        'mode': itv.mode,
        'interviewer': itv.interviewer,
        'duration_min': itv.durationMin,
        'rating': itv.rating,
        'feedback': itv.feedback
      };
      return await store.insert('interview', values);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.insertInterview failed: ${err.code} ${err.message}`);
      return -1;
    }
  }

  async updateInterview(itv: Interview): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const sql: string = 'UPDATE interview SET job_id = ?, round = ?, date = ?, time = ?, mode = ?, ' +
        'interviewer = ?, duration_min = ?, rating = ?, feedback = ? WHERE id = ?';
      const args: Array<relationalStore.ValueType> = [
        itv.jobId, itv.round, itv.date, itv.time, itv.mode,
        itv.interviewer, itv.durationMin, itv.rating, itv.feedback, itv.id
      ];
      await store.executeSql(sql, args);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.updateInterview failed: ${err.code} ${err.message}`);
    }
  }

  async updateRating(id: number, rating: number, feedback: string): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('UPDATE interview SET rating = ?, feedback = ? WHERE id = ?', [rating, feedback, id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.updateRating failed: ${err.code} ${err.message}`);
    }
  }

  async deleteInterview(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM interview WHERE id = ?', [id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.deleteInterview failed: ${err.code} ${err.message}`);
    }
  }

  async queryAll(): Promise<Interview[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM interview ORDER BY date ASC, time ASC');
      const list: Interview[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToInterview(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.queryAll failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryByJob(jobId: number): Promise<Interview[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM interview WHERE job_id = ? ORDER BY date ASC, time ASC', [jobId]);
      const list: Interview[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToInterview(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.queryByJob failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryUpcoming(): Promise<Interview[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const today: string = todayStr();
      rs = await store.querySql(
        'SELECT * FROM interview WHERE date >= ? AND rating = 0 ORDER BY date ASC, time ASC', [today]);
      const list: Interview[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToInterview(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.queryUpcoming failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryByDate(date: string): Promise<Interview[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM interview WHERE date = ? ORDER BY time ASC', [date]);
      const list: Interview[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToInterview(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.queryByDate failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async countPending(): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT COUNT(*) AS c FROM interview WHERE rating = 0 AND date >= ?', [todayStr()]);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.countPending failed: ${err.code} ${err.message}`);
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
      rs = await store.querySql('SELECT COUNT(*) AS c FROM interview');
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.countAll failed: ${err.code} ${err.message}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryInterviewsBetween(start: string, end: string): Promise<Interview[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql(
        'SELECT * FROM interview WHERE date >= ? AND date <= ? ORDER BY date ASC, time ASC', [start, end]);
      const list: Interview[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToInterview(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`InterviewDao.queryInterviewsBetween failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }
}
