/**
 * HarmonyGolden 数据模型
 * 纯类型定义，不依赖任何 UI / 系统能力。
 */

/** 经纬度点 */
export interface GeoPoint {
  lat: number
  lon: number
}

/** 内置城市（含标准时区偏移，单位：分钟，东八区=480） */
export interface City {
  id: string
  name: string
  region: string
  lat: number
  lon: number
  tzOffsetMin: number
}

/** 收藏 / 当前地点（内置城市或自定义坐标） */
export interface SavedLocation {
  id: string
  name: string
  region: string
  lat: number
  lon: number
  tzOffsetMin: number
}

/** 单个光照时刻 */
export interface SolarEvent {
  type: string          // blue | golden | sunrise | sunset | noon
  label: string
  timeMinutes: number | null  // 当天本地分钟数（0-1439）
  azimuth: number       // 该时刻太阳方位角（0-360，正北顺时针）
}

/** 一天的光照时刻表（所有时间均为当天本地分钟数） */
export interface SolarDay {
  date: string                       // YYYY-MM-DD
  sunrise: number | null
  sunset: number | null
  solarNoon: number | null
  goldenMorningStart: number | null  // 日出前 -4° 开始
  goldenMorningEnd: number | null    // 日出后 +6° 结束
  goldenEveningStart: number | null  // 日落前 +6° 开始
  goldenEveningEnd: number | null    // 日落后 -4° 结束
  blueMorning: [number, number] | null
  blueEvening: [number, number] | null
  civilDawn: number | null
  civilDusk: number | null
  dayLengthMinutes: number | null
  sunEvents: SolarEvent[]
  noonAltitude: number               // 正午太阳高度角（度）
  polar: string                      // '' | 'day' | 'night'
}

/** 提醒配置 */
export interface ReminderConfig {
  enabled: boolean
  leadMinutes: number
  targetEvent: string   // golden | sunrise | sunset
}

/** 太阳位置 */
export interface SunPosition {
  azimuth: number   // 0-360，正北顺时针
  altitude: number  // -90 ~ 90
}

/** 首页光照状态（黄金/蓝调倒计时） */
export interface LightMomentStatus {
  state: string          // golden-active | blue-active | before-golden | none
  title: string
  detail: string
  remainMinutes: number  // 进行中=剩余；未开始=距离开始
  startMinutes: number | null
  endMinutes: number | null
  isTomorrow: boolean
  accent: string         // golden | blue | muted
}

/** 提醒待触发时刻 */
export interface TriggerCandidate {
  eventMs: number
  triggerMs: number
  label: string
  eventMinutes: number
}
