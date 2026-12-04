/**
 * Preferences 设置持久化
 *
 * 所有键同时暴露到 AppStorage，页面通过 @StorageProp / @StorageLink 实时响应。
 */

import preferences from '@ohos.data.preferences'
import common from '@ohos.app.ability.common'
import { DEFAULT_SCALE } from '../core/coordinate'
import { ViewState } from '../model/ViewState'

export class PrefKeys {
  static readonly ANGLE_MODE: string = 'angleMode'
  static readonly GRID_DENSITY: string = 'gridDensity'
  static readonly LINE_WIDTH: string = 'lineWidth'
  static readonly SHOW_GRID: string = 'showGrid'
  static readonly SHOW_AXES: string = 'showAxes'
  static readonly SHOW_LABELS: string = 'showLabels'
  static readonly THEME: string = 'theme'
  static readonly VIEW_CENTER_X: string = 'viewCenterX'
  static readonly VIEW_CENTER_Y: string = 'viewCenterY'
  static readonly VIEW_SCALE_X: string = 'viewScaleX'
  static readonly VIEW_SCALE_Y: string = 'viewScaleY'
  static readonly SEEDED: string = 'seeded'
}

const PREFS_NAME: string = 'harmonygraph_settings'

export class PrefsStore {
  private static pref: preferences.Preferences | null = null
  private static ensurePromise: Promise<preferences.Preferences> | null = null

  private static async ensure(context: common.UIAbilityContext): Promise<preferences.Preferences> {
    if (PrefsStore.pref !== null) {
      return PrefsStore.pref
    }
    if (PrefsStore.ensurePromise !== null) {
      return PrefsStore.ensurePromise
    }
    PrefsStore.ensurePromise = preferences.getPreferences(context, PREFS_NAME)
    try {
      const instance = await PrefsStore.ensurePromise
      PrefsStore.pref = instance
      return instance
    } catch (error) {
      PrefsStore.ensurePromise = null
      throw error
    }
  }

  static async loadIntoAppStorage(context: common.UIAbilityContext): Promise<void> {
    const pref = await PrefsStore.ensure(context)
    const angleMode = (await pref.get(PrefKeys.ANGLE_MODE, 'rad')) as string
    const gridDensity = (await pref.get(PrefKeys.GRID_DENSITY, 1.0)) as number
    const lineWidth = (await pref.get(PrefKeys.LINE_WIDTH, 2.0)) as number
    const showGrid = (await pref.get(PrefKeys.SHOW_GRID, true)) as boolean
    const showAxes = (await pref.get(PrefKeys.SHOW_AXES, true)) as boolean
    const showLabels = (await pref.get(PrefKeys.SHOW_LABELS, true)) as boolean
    const theme = (await pref.get(PrefKeys.THEME, 'dark')) as string

    AppStorage.setOrCreate('angleMode', angleMode)
    AppStorage.setOrCreate('gridDensity', gridDensity)
    AppStorage.setOrCreate('lineWidth', lineWidth)
    AppStorage.setOrCreate('showGrid', showGrid)
    AppStorage.setOrCreate('showAxes', showAxes)
    AppStorage.setOrCreate('showLabels', showLabels)
    AppStorage.setOrCreate('theme', theme)
  }

  static async loadView(context: common.UIAbilityContext): Promise<ViewState> {
    const pref = await PrefsStore.ensure(context)
    const centerX = (await pref.get(PrefKeys.VIEW_CENTER_X, 0)) as number
    const centerY = (await pref.get(PrefKeys.VIEW_CENTER_Y, 0)) as number
    const scaleX = (await pref.get(PrefKeys.VIEW_SCALE_X, DEFAULT_SCALE)) as number
    const scaleY = (await pref.get(PrefKeys.VIEW_SCALE_Y, DEFAULT_SCALE)) as number
    return new ViewState(centerX, centerY, scaleX, scaleY)
  }

  static async saveView(context: common.UIAbilityContext, view: ViewState): Promise<void> {
    const pref = await PrefsStore.ensure(context)
    await pref.put(PrefKeys.VIEW_CENTER_X, view.centerX)
    await pref.put(PrefKeys.VIEW_CENTER_Y, view.centerY)
    await pref.put(PrefKeys.VIEW_SCALE_X, view.scaleX)
    await pref.put(PrefKeys.VIEW_SCALE_Y, view.scaleY)
    await pref.flush()
  }

  static async saveString(context: common.UIAbilityContext, key: string, value: string): Promise<void> {
    const pref = await PrefsStore.ensure(context)
    await pref.put(key, value)
    await pref.flush()
  }

  static async saveNumber(context: common.UIAbilityContext, key: string, value: number): Promise<void> {
    const pref = await PrefsStore.ensure(context)
    await pref.put(key, value)
    await pref.flush()
  }

  static async saveBoolean(context: common.UIAbilityContext, key: string, value: boolean): Promise<void> {
    const pref = await PrefsStore.ensure(context)
    await pref.put(key, value)
    await pref.flush()
  }

  static async getFlag(context: common.UIAbilityContext, key: string): Promise<boolean> {
    const pref = await PrefsStore.ensure(context)
    return (await pref.get(key, false)) as boolean
  }

  static async setFlag(context: common.UIAbilityContext, key: string, value: boolean): Promise<void> {
    const pref = await PrefsStore.ensure(context)
    await pref.put(key, value)
    await pref.flush()
  }

  static async resetSettings(context: common.UIAbilityContext): Promise<void> {
    const pref = await PrefsStore.ensure(context)
    await pref.put(PrefKeys.ANGLE_MODE, 'rad')
    await pref.put(PrefKeys.GRID_DENSITY, 1.0)
    await pref.put(PrefKeys.LINE_WIDTH, 2.0)
    await pref.put(PrefKeys.SHOW_GRID, true)
    await pref.put(PrefKeys.SHOW_AXES, true)
    await pref.put(PrefKeys.SHOW_LABELS, true)
    await pref.put(PrefKeys.THEME, 'dark')
    await pref.flush()

    AppStorage.setOrCreate('angleMode', 'rad')
    AppStorage.setOrCreate('gridDensity', 1.0)
    AppStorage.setOrCreate('lineWidth', 2.0)
    AppStorage.setOrCreate('showGrid', true)
    AppStorage.setOrCreate('showAxes', true)
    AppStorage.setOrCreate('showLabels', true)
    AppStorage.setOrCreate('theme', 'dark')
  }
}
