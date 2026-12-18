import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { DrillLog } from '../model/DrillLog';
import { lastNDays } from '../util/DateUtil';

export interface DateCountRow {
  date: string;
  c: number;
}

export class DrillDao {
  async insertLog(log: DrillLog): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'target': log.target,
        'bpm': log.bpm,
        'duration_sec': log.durationSec,
        'press_count': log.pressCount,
        'cycles': log.cycles,
        'date': log.date,
        'time': log.time
      };
      const rowId: number = await store.insert('drill_log', values);
      return rowId;
    } catch (err) {
      console.error('[DrillDao] insertLog: ' + JSON.stringify(err));
      return 0;
    }
  }

  async deleteLog(id: number): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('drill_log');
      predicates.equalTo('id', id);
      const rows: number = await store.delete(predicates);
      return rows;
    } catch (err) {
      console.error('[DrillDao] deleteLog: ' + JSON.stringify(err));
      return 0;
    }
  }

  async queryAll(): Promise<DrillLog[]> {
    const list: DrillLog[] = [];
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql(
        'SELECT id, target, bpm, duration_sec, press_count, cycles, date, time FROM drill_log ORDER BY id DESC');
      while (resultSet.goToNextRow()) {
        const log: DrillLog = new DrillLog();
        log.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        log.target = resultSet.getLong(resultSet.getColumnIndex('target'));
        log.bpm = resultSet.getLong(resultSet.getColumnIndex('bpm'));
        log.durationSec = resultSet.getLong(resultSet.getColumnIndex('duration_sec'));
        log.pressCount = resultSet.getLong(resultSet.getColumnIndex('press_count'));
        log.cycles = resultSet.getLong(resultSet.getColumnIndex('cycles'));
        log.date = resultSet.getString(resultSet.getColumnIndex('date'));
        log.time = resultSet.getString(resultSet.getColumnIndex('time'));
        list.push(log);
      }
    } catch (err) {
      console.error('[DrillDao] queryAll: ' + JSON.stringify(err));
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
      resultSet = await store.querySql('SELECT COUNT(*) AS c FROM drill_log');
      if (resultSet.goToFirstRow()) {
        return resultSet.getLong(resultSet.getColumnIndex('c'));
      }
      return 0;
    } catch (err) {
      console.error('[DrillDao] countAll: ' + JSON.stringify(err));
      return 0;
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
  }

  async countByDate(): Promise<Record<string, number>> {
    const map: Record<string, number> = {};
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql('SELECT date, COUNT(*) AS c FROM drill_log GROUP BY date');
      while (resultSet.goToNextRow()) {
        const date: string = resultSet.getString(resultSet.getColumnIndex('date'));
        const c: number = resultSet.getLong(resultSet.getColumnIndex('c'));
        map[date] = c;
      }
    } catch (err) {
      console.error('[DrillDao] countByDate: ' + JSON.stringify(err));
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
    return map;
  }

  async last7Counts(): Promise<number[]> {
    const counts: number[] = [];
    try {
      const days: string[] = lastNDays(7);
      const byDate: Record<string, number> = await this.countByDate();
      for (let i: number = 0; i < days.length; i++) {
        const d: string = days[i];
        const v: number | undefined = byDate[d];
        counts.push(v === undefined ? 0 : v);
      }
    } catch (err) {
      console.error('[DrillDao] last7Counts: ' + JSON.stringify(err));
    }
    return counts;
  }
}
