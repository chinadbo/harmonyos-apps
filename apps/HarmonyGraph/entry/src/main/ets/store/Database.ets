/**
 * RDB 持久化封装
 *
 * 表 functions：
 *   id          TEXT PRIMARY KEY
 *   expr        TEXT     表达式
 *   name        TEXT     显示名称
 *   color       TEXT     曲线颜色 #RRGGBB
 *   enabled     INTEGER  是否启用 0/1
 *   type        TEXT     cartesian / polar / parametric
 *   param_expr  TEXT     参数方程的 y(t)
 *   sort        INTEGER  排序
 */

import relationalStore from '@ohos.data.relationalStore'
import common from '@ohos.app.ability.common'
import { FunctionItem } from '../model/FunctionItem'

const TABLE_NAME: string = 'functions'
const DB_NAME: string = 'harmonygraph.db'

const CREATE_TABLE_SQL: string = 'CREATE TABLE IF NOT EXISTS functions (' +
  'id TEXT PRIMARY KEY, ' +
  'expr TEXT NOT NULL, ' +
  'name TEXT NOT NULL, ' +
  'color TEXT NOT NULL, ' +
  'enabled INTEGER NOT NULL DEFAULT 1, ' +
  'type TEXT NOT NULL DEFAULT \'cartesian\', ' +
  'param_expr TEXT NOT NULL DEFAULT \'\', ' +
  'sort INTEGER NOT NULL DEFAULT 0)'

const COLUMNS: string[] = ['id', 'expr', 'name', 'color', 'enabled', 'type', 'param_expr', 'sort']

export class Database {
  private static readonly INSTANCE: Database = new Database()
  private store: relationalStore.RdbStore | null = null
  private initPromise: Promise<void> | null = null
  private initialized: boolean = false

  static getInstance(): Database {
    return Database.INSTANCE
  }

  init(context: common.UIAbilityContext): Promise<void> {
    if (this.initialized) {
      return Promise.resolve()
    }
    if (this.initPromise !== null) {
      return this.initPromise
    }
    this.initPromise = this.doInit(context)
    return this.initPromise
  }

  private async doInit(context: common.UIAbilityContext): Promise<void> {
    try {
      const config: relationalStore.StoreConfig = {
        name: DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      }
      const store = await relationalStore.getRdbStore(context, config)
      await store.executeSql(CREATE_TABLE_SQL)
      this.store = store
      this.initialized = true
    } catch (error) {
      this.initPromise = null
      const err = error as Error
      throw new Error('打开数据库失败：' + err.message)
    }
  }

  isReady(): boolean {
    return this.initialized && this.store !== null
  }

  private requireStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('数据库尚未初始化')
    }
    return this.store
  }

  async insert(item: FunctionItem): Promise<void> {
    const store = this.requireStore()
    await store.insert(TABLE_NAME, Database.toBucket(item))
  }

  async update(item: FunctionItem): Promise<void> {
    const store = this.requireStore()
    const predicates = new relationalStore.RdbPredicates(TABLE_NAME)
    predicates.equalTo('id', item.id)
    await store.update(Database.toBucket(item), predicates)
  }

  async deleteById(id: string): Promise<void> {
    const store = this.requireStore()
    const predicates = new relationalStore.RdbPredicates(TABLE_NAME)
    predicates.equalTo('id', id)
    await store.delete(predicates)
  }

  async deleteAll(): Promise<void> {
    const store = this.requireStore()
    const predicates = new relationalStore.RdbPredicates(TABLE_NAME)
    predicates.isNotNull('id')
    await store.delete(predicates)
  }

  async queryAll(): Promise<FunctionItem[]> {
    const store = this.requireStore()
    const predicates = new relationalStore.RdbPredicates(TABLE_NAME)
    predicates.orderByAsc('sort')
    const resultSet = await store.query(predicates, COLUMNS)
    const items: FunctionItem[] = []
    try {
      const idIndex = resultSet.getColumnIndex('id')
      const exprIndex = resultSet.getColumnIndex('expr')
      const nameIndex = resultSet.getColumnIndex('name')
      const colorIndex = resultSet.getColumnIndex('color')
      const enabledIndex = resultSet.getColumnIndex('enabled')
      const typeIndex = resultSet.getColumnIndex('type')
      const paramIndex = resultSet.getColumnIndex('param_expr')
      const sortIndex = resultSet.getColumnIndex('sort')
      while (resultSet.goToNextRow()) {
        const enabledValue = resultSet.getLong(enabledIndex) === 1
        const item = new FunctionItem(
          resultSet.getString(idIndex),
          resultSet.getString(exprIndex),
          resultSet.getString(nameIndex),
          resultSet.getString(colorIndex),
          enabledValue,
          resultSet.getString(typeIndex),
          resultSet.getString(paramIndex),
          resultSet.getLong(sortIndex)
        )
        items.push(item)
      }
    } finally {
      resultSet.close()
    }
    return items
  }

  private static toBucket(item: FunctionItem): relationalStore.ValuesBucket {
    const bucket: relationalStore.ValuesBucket = {
      'id': item.id,
      'expr': item.expr,
      'name': item.name,
      'color': item.color,
      'enabled': item.enabled ? 1 : 0,
      'type': item.type,
      'param_expr': item.paramExpr,
      'sort': item.sort
    }
    return bucket
  }
}
