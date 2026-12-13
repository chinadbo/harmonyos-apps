import relationalStore from '@ohos.relationalStore'
import { BusinessError } from '@ohos.base'
import { Stage } from '../model/Stage'
import { STAGE_TEMPLATES } from '../data/StageTemplate'
import { addDays } from '../util/DateUtil'

const TABLE: string = 'stage'

export class StageDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  private toValues(s: Stage): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      name: s.name,
      seq: s.seq,
      plan_start: s.planStart,
      plan_end: s.planEnd,
      actual_end: s.actualEnd,
      progress: s.progress,
      status: s.status,
      budget_est: s.budgetEst,
      note: s.note
    }
    return values
  }

  private mapRow(rs: relationalStore.ResultSet): Stage {
    return new Stage(
      rs.getLong(rs.getColumnIndex('id')),
      rs.getString(rs.getColumnIndex('name')),
      rs.getLong(rs.getColumnIndex('seq')),
      rs.getString(rs.getColumnIndex('plan_start')),
      rs.getString(rs.getColumnIndex('plan_end')),
      rs.getString(rs.getColumnIndex('actual_end')),
      rs.getLong(rs.getColumnIndex('progress')),
      rs.getLong(rs.getColumnIndex('status')),
      rs.getDouble(rs.getColumnIndex('budget_est')),
      rs.getString(rs.getColumnIndex('note'))
    )
  }

  async insertStage(s: Stage): Promise<number> {
    try {
      return await this.store.insert(TABLE, this.toValues(s))
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] insertStage failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async updateStage(s: Stage): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', s.id)
      return await this.store.update(this.toValues(s), predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] updateStage failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async updateProgress(id: number, progress: number): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = { progress: progress }
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.update(values, predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] updateProgress failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async updateStatus(id: number, status: number): Promise<number> {
    try {
      const values: relationalStore.ValuesBucket = { status: status }
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.update(values, predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] updateStatus failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async deleteStage(id: number): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.delete(predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] deleteStage failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryAll(): Promise<Stage[]> {
    try {
      const result: Stage[] = []
      const rs = await this.store.querySql(`SELECT * FROM ${TABLE} ORDER BY seq ASC`)
      try {
        while (rs.goToNextRow()) {
          result.push(this.mapRow(rs))
        }
      } finally {
        rs.close()
      }
      return result
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] queryAll failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryById(id: number): Promise<Stage | null> {
    try {
      const rs = await this.store.querySql(`SELECT * FROM ${TABLE} WHERE id = ?`, [id])
      try {
        if (rs.goToFirstRow()) {
          return this.mapRow(rs)
        }
        return null
      } finally {
        rs.close()
      }
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] queryById failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async importTemplates(projectStart: string, projectEnd: string, totalBudget: number): Promise<number> {
    try {
      let cursor: string = projectStart.length > 0 ? projectStart : projectEnd
      let seq: number = 1
      let count: number = 0
      for (let i = 0; i < STAGE_TEMPLATES.length; i++) {
        const tpl = STAGE_TEMPLATES[i]
        const planStart: string = cursor
        const planEnd: string = addDays(cursor, tpl.days)
        const stage = new Stage(0, tpl.name, seq, planStart, planEnd, '', 0, 0,
          totalBudget * tpl.budgetRatio, '')
        await this.insertStage(stage)
        cursor = planEnd
        seq++
        count++
      }
      return count
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageDao] importTemplates failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }
}
