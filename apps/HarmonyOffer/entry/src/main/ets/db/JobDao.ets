import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Job } from '../model/Job';
import { JobStage, Priority } from '../model/Enums';

export interface StageCountRow {
  stage: number;
  c: number;
}

export class JobDao {
  private rowToJob(rs: relationalStore.ResultSet): Job {
    const job: Job = new Job();
    job.id = rs.getLong(rs.getColumnIndex('id'));
    job.company = rs.getString(rs.getColumnIndex('company'));
    job.title = rs.getString(rs.getColumnIndex('title'));
    job.city = rs.getString(rs.getColumnIndex('city'));
    job.salaryMin = rs.getDouble(rs.getColumnIndex('salary_min'));
    job.salaryMax = rs.getDouble(rs.getColumnIndex('salary_max'));
    job.monthsPerYear = rs.getLong(rs.getColumnIndex('months_per_year'));
    job.source = rs.getString(rs.getColumnIndex('source'));
    job.stage = rs.getLong(rs.getColumnIndex('stage')) as JobStage;
    job.priority = rs.getLong(rs.getColumnIndex('priority')) as Priority;
    job.appliedDate = rs.getString(rs.getColumnIndex('applied_date'));
    job.note = rs.getString(rs.getColumnIndex('note'));
    return job;
  }

  async insertJob(j: Job): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'company': j.company,
        'title': j.title,
        'city': j.city,
        'salary_min': j.salaryMin,
        'salary_max': j.salaryMax,
        'months_per_year': j.monthsPerYear,
        'source': j.source,
        'stage': j.stage,
        'priority': j.priority,
        'applied_date': j.appliedDate,
        'note': j.note
      };
      return await store.insert('job', values);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.insertJob failed: ${err.code} ${err.message}`);
      return -1;
    }
  }

  async updateJob(j: Job): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const sql: string = 'UPDATE job SET company = ?, title = ?, city = ?, salary_min = ?, salary_max = ?, ' +
        'months_per_year = ?, source = ?, stage = ?, priority = ?, applied_date = ?, note = ? WHERE id = ?';
      const args: Array<relationalStore.ValueType> = [
        j.company, j.title, j.city, j.salaryMin, j.salaryMax,
        j.monthsPerYear, j.source, j.stage, j.priority, j.appliedDate, j.note, j.id
      ];
      await store.executeSql(sql, args);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.updateJob failed: ${err.code} ${err.message}`);
    }
  }

  async deleteJob(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM job WHERE id = ?', [id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.deleteJob failed: ${err.code} ${err.message}`);
    }
  }

  async updateStage(id: number, stage: JobStage): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('UPDATE job SET stage = ? WHERE id = ?', [stage, id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.updateStage failed: ${err.code} ${err.message}`);
    }
  }

  async queryAll(): Promise<Job[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM job ORDER BY priority DESC, id DESC');
      const list: Job[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToJob(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.queryAll failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryById(id: number): Promise<Job | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM job WHERE id = ?', [id]);
      if (rs.goToNextRow()) {
        return this.rowToJob(rs);
      }
      return null;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.queryById failed: ${err.code} ${err.message}`);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryByStage(stage: JobStage): Promise<Job[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM job WHERE stage = ? ORDER BY priority DESC, id DESC', [stage]);
      const list: Job[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToJob(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.queryByStage failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async countByStage(stage: JobStage): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT COUNT(*) AS c FROM job WHERE stage = ?', [stage]);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.countByStage failed: ${err.code} ${err.message}`);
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
      rs = await store.querySql('SELECT COUNT(*) AS c FROM job');
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.countAll failed: ${err.code} ${err.message}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async countActive(): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT COUNT(*) AS c FROM job WHERE stage >= 1 AND stage <= 6');
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.countActive failed: ${err.code} ${err.message}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async stageCounts(): Promise<number[]> {
    const counts: number[] = [0, 0, 0, 0, 0, 0, 0, 0];
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT stage, COUNT(*) AS c FROM job GROUP BY stage');
      while (rs.goToNextRow()) {
        const row: StageCountRow = {
          stage: rs.getLong(rs.getColumnIndex('stage')),
          c: rs.getLong(rs.getColumnIndex('c'))
        };
        if (row.stage >= 0 && row.stage < 8) {
          counts[row.stage] = row.c;
        }
      }
      return counts;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`JobDao.stageCounts failed: ${err.code} ${err.message}`);
      return [0, 0, 0, 0, 0, 0, 0, 0];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }
}
