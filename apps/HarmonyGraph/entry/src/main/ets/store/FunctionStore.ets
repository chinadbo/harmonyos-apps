/**
 * 全局函数列表 Store
 *
 * 数据流：
 *   RDB  <->  FunctionStore  <->  AppStorage('functionList')  <->  @StorageLink 页面
 *
 * 任何写操作完成后都会重新查询数据库并整体替换 AppStorage 中的数组，
 * 保证各 Tab 的 @StorageLink 同步刷新。
 */

import common from '@ohos.app.ability.common'
import { FunctionItem } from '../model/FunctionItem'
import { Presets } from '../model/Presets'
import { Database } from './Database'
import { PrefKeys, PrefsStore } from './PrefsStore'

export class FunctionStore {
  static readonly STORAGE_KEY: string = 'functionList'

  static async load(context: common.UIAbilityContext): Promise<void> {
    await Database.getInstance().init(context)
    let items = await Database.getInstance().queryAll()
    if (items.length === 0) {
      const seeded = await PrefsStore.getFlag(context, PrefKeys.SEEDED)
      if (!seeded) {
        await FunctionStore.seedDefaults(context)
        items = await Database.getInstance().queryAll()
      }
    }
    AppStorage.setOrCreate(FunctionStore.STORAGE_KEY, items)
  }

  static async refresh(context: common.UIAbilityContext): Promise<void> {
    const items = await Database.getInstance().queryAll()
    AppStorage.setOrCreate(FunctionStore.STORAGE_KEY, items)
  }

  static getList(): FunctionItem[] {
    const list = AppStorage.get<FunctionItem[]>(FunctionStore.STORAGE_KEY)
    if (list === undefined) {
      return []
    }
    return list
  }

  static async add(context: common.UIAbilityContext, item: FunctionItem): Promise<void> {
    await Database.getInstance().insert(item)
    await FunctionStore.refresh(context)
  }

  static async update(context: common.UIAbilityContext, item: FunctionItem): Promise<void> {
    await Database.getInstance().update(item)
    await FunctionStore.refresh(context)
  }

  static async remove(context: common.UIAbilityContext, id: string): Promise<void> {
    await Database.getInstance().deleteById(id)
    await FunctionStore.refresh(context)
  }

  static async setEnabled(context: common.UIAbilityContext, id: string, enabled: boolean): Promise<void> {
    const list = FunctionStore.getList()
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id) {
        const next = list[i].clone()
        next.enabled = enabled
        await FunctionStore.update(context, next)
        return
      }
    }
  }

  static async clearAll(context: common.UIAbilityContext): Promise<void> {
    await Database.getInstance().deleteAll()
    await PrefsStore.setFlag(context, PrefKeys.SEEDED, true)
    await FunctionStore.refresh(context)
  }

  static nextSort(current: FunctionItem[]): number {
    let max = -1
    for (let i = 0; i < current.length; i++) {
      if (current[i].sort > max) {
        max = current[i].sort
      }
    }
    return max + 1
  }

  private static async seedDefaults(context: common.UIAbilityContext): Promise<void> {
    const defaults = Presets.defaults()
    for (let i = 0; i < defaults.length; i++) {
      defaults[i].sort = i
      await Database.getInstance().insert(defaults[i])
    }
    await PrefsStore.setFlag(context, PrefKeys.SEEDED, true)
  }
}
