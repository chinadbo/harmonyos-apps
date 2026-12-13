import relationalStore from '@ohos.relationalStore'
import { BusinessError } from '@ohos.base'
import { PhotoItem } from '../model/PhotoItem'

const TABLE: string = 'photo'

export class PhotoDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  private toValues(p: PhotoItem): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      stage_id: p.stageId,
      path: p.path,
      taken_at: p.takenAt,
      caption: p.caption
    }
    return values
  }

  private mapRow(rs: relationalStore.ResultSet): PhotoItem {
    return new PhotoItem(
      rs.getLong(rs.getColumnIndex('id')),
      rs.getLong(rs.getColumnIndex('stage_id')),
      rs.getString(rs.getColumnIndex('path')),
      rs.getString(rs.getColumnIndex('taken_at')),
      rs.getString(rs.getColumnIndex('caption'))
    )
  }

  private async queryList(sql: string, args?: relationalStore.ValueType[]): Promise<PhotoItem[]> {
    const result: PhotoItem[] = []
    const rs = await this.store.querySql(sql, args)
    try {
      while (rs.goToNextRow()) {
        result.push(this.mapRow(rs))
      }
    } finally {
      rs.close()
    }
    return result
  }

  async insertPhoto(p: PhotoItem): Promise<number> {
    try {
      return await this.store.insert(TABLE, this.toValues(p))
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[PhotoDao] insertPhoto failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async deletePhoto(id: number): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.delete(predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[PhotoDao] deletePhoto failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryAll(): Promise<PhotoItem[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} ORDER BY taken_at DESC`)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[PhotoDao] queryAll failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryByStage(stageId: number): Promise<PhotoItem[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} WHERE stage_id = ? ORDER BY taken_at DESC`, [stageId])
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[PhotoDao] queryByStage failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async count(): Promise<number> {
    try {
      const rs = await this.store.querySql(`SELECT COUNT(*) AS cnt FROM ${TABLE}`)
      try {
        if (rs.goToFirstRow()) {
          return rs.getLong(rs.getColumnIndex('cnt'))
        }
        return 0
      } finally {
        rs.close()
      }
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[PhotoDao] count failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }
}
