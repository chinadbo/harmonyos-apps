import relationalStore from '@ohos.data.relationalStore';
import { Player } from '../model/Player';
import { DbHelper } from './DbHelper';
import { todayStr } from '../util/DateUtil';

export class PlayerDao {
  static async queryAll(): Promise<Player[]> {
    const res: Player[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT id, name, created_at FROM player ORDER BY id ASC');
      try {
        while (rs.goToNextRow()) {
          const p: Player = new Player();
          p.id = rs.getLong(rs.getColumnIndex('id'));
          p.name = rs.getString(rs.getColumnIndex('name'));
          p.createdAt = rs.getString(rs.getColumnIndex('created_at'));
          res.push(p);
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('PlayerDao queryAll failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }

  static async ensurePlayer(name: string): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      let foundId: number = 0;
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT id FROM player WHERE name = ?', [name]);
      try {
        if (rs.goToNextRow()) {
          foundId = rs.getLong(rs.getColumnIndex('id'));
        }
      } finally {
        rs.close();
      }
      if (foundId > 0) {
        return foundId;
      }
      const vb: relationalStore.ValuesBucket = {
        'name': name,
        'created_at': todayStr()
      };
      const rowId: number = await store.insert('player', vb);
      return rowId;
    } catch (e) {
      console.error('PlayerDao ensurePlayer failed: ' + JSON.stringify(e));
      return 0;
    }
  }

  static async insertPlayer(name: string): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      let exists: boolean = false;
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT id FROM player WHERE name = ?', [name]);
      try {
        exists = rs.goToNextRow();
      } finally {
        rs.close();
      }
      if (exists) {
        return 0;
      }
      const vb: relationalStore.ValuesBucket = {
        'name': name,
        'created_at': todayStr()
      };
      const rowId: number = await store.insert('player', vb);
      return rowId;
    } catch (e) {
      console.error('PlayerDao insertPlayer failed: ' + JSON.stringify(e));
      return 0;
    }
  }

  static async deleteByName(name: string): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('player');
      pred.equalTo('name', name);
      const rows: number = await store.delete(pred);
      return rows;
    } catch (e) {
      console.error('PlayerDao deleteByName failed: ' + JSON.stringify(e));
      return 0;
    }
  }

  static async countAll(): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT COUNT(*) AS c FROM player');
      let count: number = 0;
      try {
        if (rs.goToNextRow()) {
          count = rs.getLong(rs.getColumnIndex('c'));
        }
      } finally {
        rs.close();
      }
      return count;
    } catch (e) {
      console.error('PlayerDao countAll failed: ' + JSON.stringify(e));
      return 0;
    }
  }

  static async names(): Promise<string[]> {
    const res: string[] = [];
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const rs: relationalStore.ResultSet = await store.querySql(
        'SELECT name FROM player ORDER BY id ASC');
      try {
        while (rs.goToNextRow()) {
          res.push(rs.getString(rs.getColumnIndex('name')));
        }
      } finally {
        rs.close();
      }
    } catch (e) {
      console.error('PlayerDao names failed: ' + JSON.stringify(e));
      return [];
    }
    return res;
  }
}
