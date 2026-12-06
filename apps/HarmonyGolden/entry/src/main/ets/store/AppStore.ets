/**
 * AppStore —— Preferences 持久化封装
 *
 * 负责：当前地点、收藏地点、提醒配置、时间制、主题。
 * 所有关键状态同步到 AppStorage，页面通过 @StorageProp 实时响应。
 */

import preferences from '@ohos.data.preferences'
import common from '@ohos.app.ability.common'
import { SavedLocation, ReminderConfig } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'
import { CityLibrary } from '../core/CityLibrary'

const PREFS_NAME: string = 'harmonygolden_settings'

export class PrefKeys {
  static readonly CURRENT_LOCATION: string = 'currentLocation'
  static readonly FAVORITES: string = 'favorites'
  static readonly FAVORITES_SEEDED: string = 'favoritesSeeded'
  static readonly REMINDER_ENABLED: string = 'reminderEnabled'
  static readonly REMINDER_LEAD: string = 'reminderLead'
  static readonly REMINDER_TARGET: string = 'reminderTarget'
  static readonly REMINDER_ID: string = 'reminderId'
  static readonly TIME_FORMAT: string = 'timeFormat'
  static readonly THEME: string = 'theme'
}

export class AppStore {
  private static pref: preferences.Preferences | null = null
  private static initPromise: Promise<void> | null = null
  private static initialized: boolean = false

  static async init(context: common.UIAbilityContext): Promise<void> {
    if (AppStore.initialized) {
      return
    }
    if (AppStore.initPromise !== null) {
      return AppStore.initPromise
    }
    AppStore.initPromise = AppStore.doInit(context)
    try {
      await AppStore.initPromise
      AppStore.initialized = true
    } finally {
      AppStore.initPromise = null
    }
  }

  private static async doInit(context: common.UIAbilityContext): Promise<void> {
    const pref = await preferences.getPreferences(context, PREFS_NAME)
    AppStore.pref = pref

    // 当前地点
    const currentText = (await pref.get(PrefKeys.CURRENT_LOCATION, '')) as string
    let current = AppStore.parseLocation(currentText)
    if (current === null) {
      current = CityLibrary.defaultSaved()
    }
    AppStore.applyLocation(current)

    // 收藏地点
    const seeded = (await pref.get(PrefKeys.FAVORITES_SEEDED, false)) as boolean
    let favoritesText = (await pref.get(PrefKeys.FAVORITES, '')) as string
    if (!seeded || favoritesText.length === 0) {
      const seeds = CityLibrary.seedFavorites()
      favoritesText = JSON.stringify(seeds)
      await pref.put(PrefKeys.FAVORITES, favoritesText)
      await pref.put(PrefKeys.FAVORITES_SEEDED, true)
      await pref.flush()
    }
    AppStorage.setOrCreate('favoritesJson', favoritesText)

    // 提醒
    const reminderEnabled = (await pref.get(PrefKeys.REMINDER_ENABLED, false)) as boolean
    const reminderLead = (await pref.get(PrefKeys.REMINDER_LEAD, 30)) as number
    const reminderTarget = (await pref.get(PrefKeys.REMINDER_TARGET, AppConst.TARGET_GOLDEN)) as string
    AppStorage.setOrCreate('reminderEnabled', reminderEnabled)
    AppStorage.setOrCreate('reminderLead', reminderLead)
    AppStorage.setOrCreate('reminderTarget', reminderTarget)

    // 显示设置
    const timeFormat = (await pref.get(PrefKeys.TIME_FORMAT, AppConst.TIME_FORMAT_24)) as string
    const theme = (await pref.get(PrefKeys.THEME, 'dark')) as string
    AppStorage.setOrCreate('timeFormat', timeFormat)
    AppStorage.setOrCreate('theme', theme)
  }

  private static async ensure(context: common.UIAbilityContext): Promise<preferences.Preferences> {
    if (AppStore.pref !== null) {
      return AppStore.pref
    }
    const pref = await preferences.getPreferences(context, PREFS_NAME)
    AppStore.pref = pref
    return pref
  }

  // ------------------------------------------------------------- 当前地点

  private static parseLocation(text: string): SavedLocation | null {
    if (text === null || text.length === 0) {
      return null
    }
    try {
      return JSON.parse(text) as SavedLocation
    } catch (error) {
      return null
    }
  }

  static applyLocation(location: SavedLocation): void {
    AppStorage.setOrCreate('currentCityName', location.name)
    AppStorage.setOrCreate('currentCityRegion', location.region)
    AppStorage.setOrCreate('currentCityLat', location.lat)
    AppStorage.setOrCreate('currentCityLon', location.lon)
    AppStorage.setOrCreate('currentCityTz', location.tzOffsetMin)
  }

  static getCurrentLocation(): SavedLocation {
    const name = AppStorage.get<string>('currentCityName')
    const region = AppStorage.get<string>('currentCityRegion')
    const lat = AppStorage.get<number>('currentCityLat')
    const lon = AppStorage.get<number>('currentCityLon')
    const tz = AppStorage.get<number>('currentCityTz')
    const location: SavedLocation = {
      id: 'current',
      name: name === undefined ? AppConst.DEFAULT_CITY_NAME : name,
      region: region === undefined ? AppConst.DEFAULT_CITY_REGION : region,
      lat: lat === undefined ? AppConst.DEFAULT_LAT : lat,
      lon: lon === undefined ? AppConst.DEFAULT_LON : lon,
      tzOffsetMin: tz === undefined ? AppConst.DEFAULT_TZ : tz
    }
    return location
  }

  static async setCurrentLocation(context: common.UIAbilityContext, location: SavedLocation): Promise<void> {
    const pref = await AppStore.ensure(context)
    await pref.put(PrefKeys.CURRENT_LOCATION, JSON.stringify(location))
    await pref.flush()
    AppStore.applyLocation(location)
  }

  // ------------------------------------------------------------- 收藏地点

  private static parseFavorites(text: string): SavedLocation[] {
    if (text === null || text.length === 0) {
      return []
    }
    try {
      return JSON.parse(text) as SavedLocation[]
    } catch (error) {
      return []
    }
  }

  static getFavorites(): SavedLocation[] {
    const text = AppStorage.get<string>('favoritesJson')
    if (text === undefined) {
      return []
    }
    return AppStore.parseFavorites(text)
  }

  static isFavorite(id: string): boolean {
    const list = AppStore.getFavorites()
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id) {
        return true
      }
    }
    return false
  }

  static async addFavorite(context: common.UIAbilityContext, location: SavedLocation): Promise<boolean> {
    const list = AppStore.getFavorites()
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === location.id) {
        return false
      }
    }
    list.push(location)
    const text = JSON.stringify(list)
    const pref = await AppStore.ensure(context)
    await pref.put(PrefKeys.FAVORITES, text)
    await pref.flush()
    AppStorage.setOrCreate('favoritesJson', text)
    return true
  }

  static async removeFavorite(context: common.UIAbilityContext, id: string): Promise<void> {
    const list = AppStore.getFavorites()
    const next: SavedLocation[] = []
    for (let i = 0; i < list.length; i++) {
      if (list[i].id !== id) {
        next.push(list[i])
      }
    }
    const text = JSON.stringify(next)
    const pref = await AppStore.ensure(context)
    await pref.put(PrefKeys.FAVORITES, text)
    await pref.flush()
    AppStorage.setOrCreate('favoritesJson', text)
  }

  // ------------------------------------------------------------- 提醒配置

  static getReminderConfig(): ReminderConfig {
    const enabled = AppStorage.get<boolean>('reminderEnabled')
    const lead = AppStorage.get<number>('reminderLead')
    const target = AppStorage.get<string>('reminderTarget')
    const config: ReminderConfig = {
      enabled: enabled === undefined ? false : enabled,
      leadMinutes: lead === undefined ? 30 : lead,
      targetEvent: target === undefined ? AppConst.TARGET_GOLDEN : target
    }
    return config
  }

  static async saveReminderConfig(context: common.UIAbilityContext, config: ReminderConfig): Promise<void> {
    const pref = await AppStore.ensure(context)
    await pref.put(PrefKeys.REMINDER_ENABLED, config.enabled)
    await pref.put(PrefKeys.REMINDER_LEAD, config.leadMinutes)
    await pref.put(PrefKeys.REMINDER_TARGET, config.targetEvent)
    await pref.flush()
    AppStorage.setOrCreate('reminderEnabled', config.enabled)
    AppStorage.setOrCreate('reminderLead', config.leadMinutes)
    AppStorage.setOrCreate('reminderTarget', config.targetEvent)
  }

  static async getReminderId(context: common.UIAbilityContext): Promise<number> {
    const pref = await AppStore.ensure(context)
    return (await pref.get(PrefKeys.REMINDER_ID, 0)) as number
  }

  static async setReminderId(context: common.UIAbilityContext, id: number): Promise<void> {
    const pref = await AppStore.ensure(context)
    await pref.put(PrefKeys.REMINDER_ID, id)
    await pref.flush()
  }

  // ------------------------------------------------------------- 显示设置

  static async setTimeFormat(context: common.UIAbilityContext, timeFormat: string): Promise<void> {
    const pref = await AppStore.ensure(context)
    await pref.put(PrefKeys.TIME_FORMAT, timeFormat)
    await pref.flush()
    AppStorage.setOrCreate('timeFormat', timeFormat)
  }

  static async setTheme(context: common.UIAbilityContext, theme: string): Promise<void> {
    const pref = await AppStore.ensure(context)
    await pref.put(PrefKeys.THEME, theme)
    await pref.flush()
    AppStorage.setOrCreate('theme', theme)
  }
}
