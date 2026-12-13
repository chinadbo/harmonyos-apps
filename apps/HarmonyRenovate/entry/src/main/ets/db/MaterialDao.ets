import relationalStore from '@ohos.relationalStore'
import { BusinessError } from '@ohos.base'
import { Material } from '../model/Material'

const TABLE: string = 'material'

export class MaterialDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  private toValues(m: Material): relationalStore.ValuesBucket {
    const values: relationalStore.ValuesBucket = {
      name: m.name,
      brand: m.brand,
      spec: m.spec,
      space: m.space,
      qty: m.qty,
      unit: m.unit,
      unit_price: m.unitPrice,
      total_price: m.totalPrice,
      status: m.status,
      arrive_date: m.arriveDate,
      note: m.note
    }
    return values
  }

  private mapRow(rs: relationalStore.ResultSet): Material {
    return new Material(
      rs.getLong(rs.getColumnIndex('id')),
      rs.getString(rs.getColumnIndex('name')),
      rs.getString(rs.getColumnIndex('brand')),
      rs.getString(rs.getColumnIndex('spec')),
      rs.getString(rs.getColumnIndex('space')),
      rs.getDouble(rs.getColumnIndex('qty')),
      rs.getString(rs.getColumnIndex('unit')),
      rs.getDouble(rs.getColumnIndex('unit_price')),
      rs.getDouble(rs.getColumnIndex('total_price')),
      rs.getLong(rs.getColumnIndex('status')),
      rs.getString(rs.getColumnIndex('arrive_date')),
      rs.getString(rs.getColumnIndex('note'))
    )
  }

  private async queryList(sql: string, args?: relationalStore.ValueType[]): Promise<Material[]> {
    const result: Material[] = []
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

  async insertMaterial(m: Material): Promise<number> {
    try {
      return await this.store.insert(TABLE, this.toValues(m))
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialDao] insertMaterial failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async updateMaterial(m: Material): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', m.id)
      return await this.store.update(this.toValues(m), predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialDao] updateMaterial failed: code=${e.code} message=${e.message}`)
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
      console.error(`[MaterialDao] updateStatus failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async deleteMaterial(id: number): Promise<number> {
    try {
      const predicates = new relationalStore.RdbPredicates(TABLE)
      predicates.equalTo('id', id)
      return await this.store.delete(predicates)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialDao] deleteMaterial failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryAll(): Promise<Material[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} ORDER BY id ASC`)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialDao] queryAll failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryByStatus(status: number): Promise<Material[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} WHERE status = ? ORDER BY id ASC`, [status])
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialDao] queryByStatus failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async queryBySpace(space: string): Promise<Material[]> {
    try {
      return await this.queryList(`SELECT * FROM ${TABLE} WHERE space = ? ORDER BY id ASC`, [space])
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialDao] queryBySpace failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  async countByStatus(status: number): Promise<number> {
    try {
      const rs = await this.store.querySql(`SELECT COUNT(*) AS cnt FROM ${TABLE} WHERE status = ?`, [status])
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
      console.error(`[MaterialDao] countByStatus failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }
}
