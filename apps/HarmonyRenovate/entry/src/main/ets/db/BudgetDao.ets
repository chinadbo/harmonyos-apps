import relationalStore from '@ohos.relationalStore'
import { BusinessError } from '@ohos.base'
import { BudgetItem } from '../model/BudgetItem'
import { BUDGET_PRESETS } from '../data/BudgetPreset'

const TABLE: string = 'budget_item'

export class BudgetDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  private toValues(b: BudgetItem): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      space: b.space,
      category: b.category,
      name: b.name,
      planned: b.planned,
      actual: b.actual,
      paid: b.paid,
      pay_node: b.payNode,
      date: b.date
    }
    return values
  }

  private mapRow(rs: relationalStore.ResultSet): BudgetItem {
    return new BudgetItem(
      rs.getLong(rs.getColumnIndex('id')),
      rs.getString(rs.getColumnIndex('space')),
      rs.getString(rs.getColumnIndex('category')),
      rs.getString(rs.getColumnIndex('name')),
      rs.getDouble(rs.getColumnIndex('planned')),
      rs.getDouble(rs.getColumnIndex('actual')),
      rs.getLong(rs.getColumnIndex('paid')),
      rs.getString(rs.getColumnIndex('pay_node')),
      rs.getString(rs.getColumnIndex('date'))
    )
  }

  private async queryList(sql: string, args?: relationalStore.ValueType[]): Promise<BudgetItem[]> {
    const result: BudgetItem[] = []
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

  private async sumColumn(column: string): Promise<number> {
    // column 与 TABLE 均为内部常量白名单调用，非用户输入，可安全拼接
    const rs = await this.store.querySql(`SELECT COALESCE(SUM(${column}), 0) AS total FROM ${TABLE}`)
    try {
      if (rs.goToFirstRow()) {
        const idx: number = rs.getColumnIndex('total')
        if (rs.isColumnNull(idx)) {
          return 0
        }
        const total: number = rs.getDouble(idx)
        if (Number.isNaN(total)) {
          return 0
        }
        return total
      }
      return 0
    } finally {
      rs.close()
    }
  }

  async insertBudget(b: BudgetItem): Promise<number> {
    try {
      return await this.store.insert(TABLE, this.toValues(b))
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] insertBudget failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async updateBudget(b: BudgetItem): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', b.id)
      return await this.store.update(this.toValues(b), predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] updateBudget failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async deleteBudget(id: number): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.delete(predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] deleteBudget failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryAll(): Promise<BudgetItem[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} ORDER BY space, category`)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] queryAll failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryBySpace(space: string): Promise<BudgetItem[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} WHERE space = ? ORDER BY category`, [space])
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] queryBySpace failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async sumPlanned(): Promise<number> {
    try {
      return await this.sumColumn('planned')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] sumPlanned failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async sumActual(): Promise<number> {
    try {
      return await this.sumColumn('actual')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] sumActual failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryOverBudget(): Promise<BudgetItem[]> {
    try {
      return await this.queryList(
        `SELECT * FROM ${TABLE} WHERE actual > planned AND planned > 0 ORDER BY space, category`)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] queryOverBudget failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async importPresets(): Promise<number> {
    try {
      let count: number = 0
      for (let i = 0; i < BUDGET_PRESETS.length; i++) {
        const preset = BUDGET_PRESETS[i]
        const item = new BudgetItem(0, preset.space, preset.category, preset.name, 0, 0, 0, '', '')
        await this.insertBudget(item)
        count++
      }
      return count
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetDao] importPresets failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }
}
