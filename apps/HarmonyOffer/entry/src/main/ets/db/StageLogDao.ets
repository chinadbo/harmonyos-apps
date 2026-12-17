import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { StageLog } from '../model/StageLog';
import { JobStage } from '../model/Enums';

export class StageLogDao {
  private rowToLog(rs: relationalStore.ResultSet): StageLog {
    const log: StageLog = new StageLog();
    log.id = rs.getLong(rs.getColumnIndex('id'));
    log.jobId = rs.getLong(rs.getColumnIndex('job_id'));
    log.fromStage = rs.getLong(rs.getColumnIndex('from_stage')) as JobStage;
    log.toStage = rs.getLong(rs.getColumnIndex('to_stage')) as JobStage;
    log.date = rs.getString(rs.getColumnIndex('date'));
    log.note = rs.getString(rs.getColumnIndex('note'));
    return log;
  }

  async insertLog(log: StageLog): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'job_id': log.jobId,
        'from_stage': log.fromStage,
        'to_stage': log.toStage,
        'date': log.date,
        'note': log.note
      };
      return await store.insert('stage_log', values);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`StageLogDao.insertLog failed: ${err.code} ${err.message}`);
      return -1;
    }
  }

  async queryByJob(jobId: number): Promise<StageLog[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM stage_log WHERE job_id = ? ORDER BY id DESC', [jobId]);
      const list: StageLog[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToLog(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`StageLogDao.queryByJob failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async deleteByJob(jobId: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM stage_log WHERE job_id = ?', [jobId]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`StageLogDao.deleteByJob failed: ${err.code} ${err.message}`);
    }
  }
}
