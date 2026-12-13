import relationalStore from '@ohos.relationalStore'
import { BusinessError } from '@ohos.base'
import { Inspection } from '../model/Inspection'
import { INSPECTION_TEMPLATES } from '../data/InspectionTemplate'

const TABLE: string = 'inspection'

export interface InspectionCount {
  total: number
  checked: number
  failed: number
}

export class InspectionDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  private toValues(i: Inspection): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      stage_id: i.stageId,
      title: i.title,
      checked: i.checked,
      passed: i.passed,
      note: i.note,
      check_date: i.checkDate,
      photo_path: i.photoPath
    }
    return values
  }

  private mapRow(rs: relationalStore.ResultSet): Inspection {
    return new Inspection(
      rs.getLong(rs.getColumnIndex('id')),
      rs.getLong(rs.getColumnIndex('stage_id')),
      rs.getString(rs.getColumnIndex('title')),
      rs.getLong(rs.getColumnIndex('checked')),
      rs.getLong(rs.getColumnIndex('passed')),
      rs.getString(rs.getColumnIndex('note')),
      rs.getString(rs.getColumnIndex('check_date')),
      rs.getString(rs.getColumnIndex('photo_path'))
    )
  }

  private async queryList(sql: string, args?: relationalStore.ValueType[]): Promise<Inspection[]> {
    const result: Inspection[] = []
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

  async insertInspection(i: Inspection): Promise<number> {
    try {
      return await this.store.insert(TABLE, this.toValues(i))
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] insertInspection failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async updateInspection(i: Inspection): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', i.id)
      return await this.store.update(this.toValues(i), predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] updateInspection failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async toggleChecked(id: number, checked: number): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = { checked: checked }
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.update(values, predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] toggleChecked failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async setPassed(id: number, passed: number): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = { passed: passed }
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.update(values, predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] setPassed failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async deleteInspection(id: number): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.delete(predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] deleteInspection failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryByStage(stageId: number): Promise<Inspection[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} WHERE stage_id = ? ORDER BY id ASC`, [stageId])
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] queryByStage failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryAll(): Promise<Inspection[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} ORDER BY stage_id ASC, id ASC`)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] queryAll failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async countByStage(stageId: number): Promise<InspectionCount> {
    try {
      const sql: string =
        `SELECT COUNT(*) AS total, ` +
        `SUM(CASE WHEN checked = 1 THEN 1 ELSE 0 END) AS checked_cnt, ` +
        `SUM(CASE WHEN checked = 1 AND passed = 0 THEN 1 ELSE 0 END) AS failed_cnt ` +
        `FROM ${TABLE} WHERE stage_id = ?`
      const rs = await this.store.querySql(sql, [stageId])
      try {
        const result: InspectionCount = { total: 0, checked: 0, failed: 0 }
        if (rs.goToFirstRow()) {
          result.total = rs.getLong(rs.getColumnIndex('total'))
          const checkedIdx: number = rs.getColumnIndex('checked_cnt')
          result.checked = rs.isColumnNull(checkedIdx) ? 0 : rs.getLong(checkedIdx)
          const failedIdx: number = rs.getColumnIndex('failed_cnt')
          result.failed = rs.isColumnNull(failedIdx) ? 0 : rs.getLong(failedIdx)
        }
        return result
      } finally {
        rs.close()
      }
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] countByStage failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async importTemplatesForStage(stageId: number, stageName: string): Promise<number> {
    try {
      let count: number = 0
      for (let i = 0; i < INSPECTION_TEMPLATES.length; i++) {
        const tpl = INSPECTION_TEMPLATES[i]
        if (tpl.stageName === stageName) {
          const item = new Inspection(0, stageId, tpl.title, 0, 0, '', '', '')
          await this.insertInspection(item)
          count++
        }
      }
      return count
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionDao] importTemplatesForStage failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }
}
