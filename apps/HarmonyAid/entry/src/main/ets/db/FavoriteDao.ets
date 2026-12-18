import relationalStore from '@ohos.data.relationalStore';
import { DbHelper } from './DbHelper';
import { Favorite } from '../model/Favorite';

export class FavoriteDao {
  async insertFavorite(sceneId: string, date: string): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const values: relationalStore.ValuesBucket = {
        'scene_id': sceneId,
        'date': date
      };
      const rowId: number = await store.insert('favorite', values);
      return rowId;
    } catch (err) {
      console.error('[FavoriteDao] insertFavorite: ' + JSON.stringify(err));
      return 0;
    }
  }

  async deleteFavorite(sceneId: string): Promise<number> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('favorite');
      predicates.equalTo('scene_id', sceneId);
      const rows: number = await store.delete(predicates);
      return rows;
    } catch (err) {
      console.error('[FavoriteDao] deleteFavorite: ' + JSON.stringify(err));
      return 0;
    }
  }

  async queryAll(): Promise<Favorite[]> {
    const list: Favorite[] = [];
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql('SELECT id, scene_id, date FROM favorite');
      while (resultSet.goToNextRow()) {
        const item: Favorite = new Favorite();
        item.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        item.sceneId = resultSet.getString(resultSet.getColumnIndex('scene_id'));
        item.date = resultSet.getString(resultSet.getColumnIndex('date'));
        list.push(item);
      }
    } catch (err) {
      console.error('[FavoriteDao] queryAll: ' + JSON.stringify(err));
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
    return list;
  }

  async querySceneIds(): Promise<Record<string, boolean>> {
    const map: Record<string, boolean> = {};
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql('SELECT scene_id FROM favorite');
      while (resultSet.goToNextRow()) {
        const sceneId: string = resultSet.getString(resultSet.getColumnIndex('scene_id'));
        map[sceneId] = true;
      }
    } catch (err) {
      console.error('[FavoriteDao] querySceneIds: ' + JSON.stringify(err));
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
    return map;
  }

  async countAll(): Promise<number> {
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      resultSet = await store.querySql('SELECT COUNT(*) AS c FROM favorite');
      if (resultSet.goToFirstRow()) {
        return resultSet.getLong(resultSet.getColumnIndex('c'));
      }
      return 0;
    } catch (err) {
      console.error('[FavoriteDao] countAll: ' + JSON.stringify(err));
      return 0;
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
  }
}
