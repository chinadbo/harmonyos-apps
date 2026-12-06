/**
 * LocationService —— 定位封装
 *
 * 最小化权限：模糊定位 + 精确定位（动态申请）。
 * 定位失败 / 用户拒绝时由调用方降级为默认城市（北京）。
 */

import { abilityAccessCtrl, Permissions } from '@ohos.abilityAccessCtrl'
import geoLocationManager from '@ohos.geoLocationManager'
import common from '@ohos.app.ability.common'
import { BusinessError } from '@ohos.base'
import { SavedLocation } from '../model/SolarTypes'
import { CityLibrary } from '../core/CityLibrary'
import { AppConst } from '../model/Constants'

const TAG: string = 'HarmonyGolden/Location'

export interface LocateResult {
  ok: boolean
  message: string
  location: SavedLocation | null
}

export class LocationService {
  /** 动态申请定位权限，任一授权即视为可用 */
  static async requestPermission(context: common.UIAbilityContext): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager()
      const permissions: Permissions[] = [
        'ohos.permission.APPROXIMATELY_LOCATION',
        'ohos.permission.LOCATION'
      ]
      const result = await atManager.requestPermissionsFromUser(context, permissions)
      let granted = false
      for (let i = 0; i < result.authResults.length; i++) {
        if (result.authResults[i] === 0) {
          granted = true
        }
      }
      return granted
    } catch (error) {
      const err = error as BusinessError
      console.error(`${TAG}: requestPermission failed ${err.code} ${err.message}`)
      return false
    }
  }

  static async isLocationEnabled(): Promise<boolean> {
    try {
      return await geoLocationManager.isLocationEnabled()
    } catch (error) {
      return false
    }
  }

  /** 获取当前位置并反查最近城市名；失败返回 ok=false */
  static async locate(context: common.UIAbilityContext): Promise<LocateResult> {
    const granted = await LocationService.requestPermission(context)
    if (!granted) {
      const denied: LocateResult = {
        ok: false,
        message: '未获得定位权限，继续使用默认城市北京',
        location: null
      }
      return denied
    }
    const enabled = await LocationService.isLocationEnabled()
    if (!enabled) {
      const disabled: LocateResult = {
        ok: false,
        message: '系统定位已关闭，继续使用默认城市北京',
        location: null
      }
      return disabled
    }
    try {
      const location = await geoLocationManager.getCurrentLocation({
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        scenario: geoLocationManager.LocationRequestScenario.UNSET,
        timeoutMs: 10000
      })
      const lat = location.latitude
      const lon = location.longitude
      const nearest = CityLibrary.nearest(lat, lon)
      const distance = CityLibrary.distanceToCityKm(lat, lon, nearest)
      const deviceTz = -new Date().getTimezoneOffset()
      const name = distance < 45 ? `${nearest.name}附近` : '当前位置'
      const region = distance < 45 ? `${nearest.region} · 定位` : '设备定位'
      const saved: SavedLocation = {
        id: `gps_${Date.now()}`,
        name: name,
        region: region,
        lat: lat,
        lon: lon,
        tzOffsetMin: deviceTz
      }
      const ok: LocateResult = {
        ok: true,
        message: `已定位：${name}`,
        location: saved
      }
      return ok
    } catch (error) {
      const err = error as BusinessError
      console.error(`${TAG}: locate failed ${err.code} ${err.message}`)
      const failed: LocateResult = {
        ok: false,
        message: '定位失败，继续使用当前城市',
        location: null
      }
      return failed
    }
  }

  static defaultLocation(): SavedLocation {
    return CityLibrary.defaultSaved()
  }

  /** 时区文案，如 UTC+08:00 */
  static tzLabel(tzOffsetMin: number): string {
    const sign = tzOffsetMin < 0 ? '-' : '+'
    const abs = Math.abs(tzOffsetMin)
    const h = Math.floor(abs / 60)
    const m = abs % 60
    const hh = h < 10 ? `0${h}` : `${h}`
    const mm = m < 10 ? `0${m}` : `${m}`
    return `UTC${sign}${hh}:${mm}`
  }

  static defaultLabel(): string {
    return AppConst.DEFAULT_CITY_NAME
  }
}
