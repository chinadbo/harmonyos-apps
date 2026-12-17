import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Resume } from '../model/Resume';

export class ResumeDao {
  private rowToResume(rs: relationalStore.ResultSet): Resume {
    const resume: Resume = new Resume();
    resume.id = rs.getLong(rs.getColumnIndex('id'));
    resume.version = rs.getString(rs.getColumnIndex('version'));
    resume.title = rs.getString(rs.getColumnIndex('title'));
    resume.updatedDate = rs.getString(rs.getColumnIndex('updated_date'));
    resume.summary = rs.getString(rs.getColumnIndex('summary'));
    resume.usedCount = rs.getLong(rs.getColumnIndex('used_count'));
    return resume;
  }

  async insertResume(r: Resume): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'version': r.version,
        'title': r.title,
        'updated_date': r.updatedDate,
        'summary': r.summary,
        'used_count': r.usedCount
      };
      return await store.insert('resume', values);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`ResumeDao.insertResume failed: ${err.code} ${err.message}`);
      return -1;
    }
  }

  async updateResume(r: Resume): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const sql: string = 'UPDATE resume SET version = ?, title = ?, updated_date = ?, summary = ?, ' +
        'used_count = ? WHERE id = ?';
      const args: Array<relationalStore.ValueType> = [
        r.version, r.title, r.updatedDate, r.summary, r.usedCount, r.id
      ];
      await store.executeSql(sql, args);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`ResumeDao.updateResume failed: ${err.code} ${err.message}`);
    }
  }

  async deleteResume(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM resume WHERE id = ?', [id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`ResumeDao.deleteResume failed: ${err.code} ${err.message}`);
    }
  }

  async queryAll(): Promise<Resume[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM resume ORDER BY id DESC');
      const list: Resume[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToResume(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`ResumeDao.queryAll failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryById(id: number): Promise<Resume | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM resume WHERE id = ?', [id]);
      if (rs.goToNextRow()) {
        return this.rowToResume(rs);
      }
      return null;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`ResumeDao.queryById failed: ${err.code} ${err.message}`);
      return null;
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
      rs = await store.querySql('SELECT COUNT(*) AS c FROM resume');
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`ResumeDao.countAll failed: ${err.code} ${err.message}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }
}
