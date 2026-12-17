import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { DbHelper } from './DbHelper';
import { Task } from '../model/Task';
import { todayStr, addDays } from '../util/DateUtil';

export class TaskDao {
  private rowToTask(rs: relationalStore.ResultSet): Task {
    const task: Task = new Task();
    task.id = rs.getLong(rs.getColumnIndex('id'));
    task.jobId = rs.getLong(rs.getColumnIndex('job_id'));
    task.title = rs.getString(rs.getColumnIndex('title'));
    task.dueDate = rs.getString(rs.getColumnIndex('due_date'));
    task.done = rs.getLong(rs.getColumnIndex('done')) === 1;
    task.note = rs.getString(rs.getColumnIndex('note'));
    return task;
  }

  async insertTask(t: Task): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'job_id': t.jobId,
        'title': t.title,
        'due_date': t.dueDate,
        'done': t.done ? 1 : 0,
        'note': t.note
      };
      return await store.insert('task', values);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.insertTask failed: ${err.code} ${err.message}`);
      return -1;
    }
  }

  async updateTask(t: Task): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const sql: string = 'UPDATE task SET job_id = ?, title = ?, due_date = ?, done = ?, note = ? WHERE id = ?';
      const args: Array<relationalStore.ValueType> = [
        t.jobId, t.title, t.dueDate, t.done ? 1 : 0, t.note, t.id
      ];
      await store.executeSql(sql, args);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.updateTask failed: ${err.code} ${err.message}`);
    }
  }

  async updateDone(id: number, done: boolean): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('UPDATE task SET done = ? WHERE id = ?', [done ? 1 : 0, id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.updateDone failed: ${err.code} ${err.message}`);
    }
  }

  async deleteTask(id: number): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM task WHERE id = ?', [id]);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.deleteTask failed: ${err.code} ${err.message}`);
    }
  }

  async queryAll(): Promise<Task[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM task ORDER BY done ASC, due_date ASC');
      const list: Task[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToTask(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.queryAll failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryByJob(jobId: number): Promise<Task[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM task WHERE job_id = ? ORDER BY done ASC, due_date ASC', [jobId]);
      const list: Task[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToTask(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.queryByJob failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryOpen(): Promise<Task[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      rs = await store.querySql('SELECT * FROM task WHERE done = 0 ORDER BY due_date ASC');
      const list: Task[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToTask(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.queryOpen failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async countOpen(): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const limit: string = addDays(todayStr(), 3);
      rs = await store.querySql('SELECT COUNT(*) AS c FROM task WHERE done = 0 AND due_date <= ?', [limit]);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex('c'));
      }
      return 0;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.countOpen failed: ${err.code} ${err.message}`);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  async queryDueSoon(days: number): Promise<Task[]> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const limit: string = addDays(todayStr(), days);
      rs = await store.querySql(
        'SELECT * FROM task WHERE done = 0 AND due_date <= ? ORDER BY due_date ASC', [limit]);
      const list: Task[] = [];
      while (rs.goToNextRow()) {
        list.push(this.rowToTask(rs));
      }
      return list;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error(`TaskDao.queryDueSoon failed: ${err.code} ${err.message}`);
      return [];
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }
}
