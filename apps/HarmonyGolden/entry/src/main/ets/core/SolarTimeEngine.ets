/**
 * SolarTimeEngine —— 把 SolarCalculator 的原始 UTC 时刻组装成可供 UI 使用的
 * 一天 / 多天光照时刻表，并提供时区换算、格式化、倒计时状态计算。
 *
 * 时间约定：SolarDay 中所有时间均为“该地点当地标准时”的分钟数（0-1439）。
 */

import { SolarDay, SolarEvent, LightMomentStatus } from '../model/SolarTypes'
import { SolarAngles, AppConst } from '../model/Constants'
import { SolarCalculator, RawSolarTimes } from './SolarCalculator'

interface MomentWindow {
  start: number
  end: number
  kind: string
  name: string
}

function pad2(v: number): string {
  return v < 10 ? `0${v}` : `${v}`
}

function localMinute(ms: number | null, dayStartUtcMs: number): number | null {
  if (ms === null) {
    return null
  }
  const minute = Math.round((ms - dayStartUtcMs) / 60000)
  if (minute < 0 || minute >= AppConst.MINUTES_PER_DAY) {
    return null
  }
  return minute
}

export class SolarTimeEngine {
  /** 当地 00:00 对应的 UTC 毫秒 */
  static dayStartUtcMs(year: number, month0: number, day: number, tzOffsetMin: number): number {
    return Date.UTC(year, month0, day, 0, 0, 0) - tzOffsetMin * 60000
  }

  static dayStartUtcForDate(date: Date, tzOffsetMin: number): number {
    return SolarTimeEngine.dayStartUtcMs(
      date.getFullYear(), date.getMonth(), date.getDate(), tzOffsetMin)
  }

  /** 某地当天某本地分钟对应的 UTC 毫秒 */
  static epochMsForMinute(date: Date, minute: number, tzOffsetMin: number): number {
    return SolarTimeEngine.dayStartUtcForDate(date, tzOffsetMin) + minute * 60000
  }

  static addDays(date: Date, days: number): Date {
    return new Date(date.getFullYear(), date.getMonth(), date.getDate() + days, 12, 0, 0)
  }

  static dateKey(date: Date): string {
    return `${date.getFullYear()}-${pad2(date.getMonth() + 1)}-${pad2(date.getDate())}`
  }

  static emptyDay(dateStr: string): SolarDay {
    const day: SolarDay = {
      date: dateStr,
      sunrise: null,
      sunset: null,
      solarNoon: null,
      goldenMorningStart: null,
      goldenMorningEnd: null,
      goldenEveningStart: null,
      goldenEveningEnd: null,
      blueMorning: null,
      blueEvening: null,
      civilDawn: null,
      civilDusk: null,
      dayLengthMinutes: null,
      sunEvents: [],
      noonAltitude: 0,
      polar: ''
    }
    return day
  }

  /** 根据日期对象（取其本地年月日）计算一天光照时刻 */
  static buildDay(date: Date, lat: number, lon: number, tzOffsetMin: number): SolarDay {
    return SolarTimeEngine.buildDayFor(
      date.getFullYear(), date.getMonth(), date.getDate(), lat, lon, tzOffsetMin)
  }

  static buildDayFor(year: number, month0: number, day: number,
    lat: number, lon: number, tzOffsetMin: number): SolarDay {
    const dayStart = SolarTimeEngine.dayStartUtcMs(year, month0, day, tzOffsetMin)
    // 当地 12:00 对应的 UTC 时刻 = 当地 00:00 UTC + 12 小时
    const utcNoon = new Date(dayStart + 12 * 60 * 60000)
    const raw: RawSolarTimes = SolarCalculator.computeRaw(utcNoon, lat, lon)

    const sunrise = localMinute(raw.sunriseMs, dayStart)
    const sunset = localMinute(raw.sunsetMs, dayStart)
    const solarNoon = localMinute(raw.solarNoonMs, dayStart)
    const civilDawn = localMinute(raw.civilDawnMs, dayStart)
    const civilDusk = localMinute(raw.civilDuskMs, dayStart)
    const goldenMorningStart = localMinute(raw.goldenMorningStartMs, dayStart)
    let goldenMorningEnd = localMinute(raw.goldenMorningEndMs, dayStart)
    let goldenEveningStart = localMinute(raw.goldenEveningStartMs, dayStart)
    const goldenEveningEnd = localMinute(raw.goldenEveningEndMs, dayStart)
    // 高纬冬季：太阳进入黄金区间但始终达不到 +6°，以正午作为黄金时刻的转折点
    if (goldenMorningStart !== null && raw.goldenMorningEndMs === null && solarNoon !== null &&
      raw.noonAltitude >= SolarAngles.GOLDEN_LOW) {
      goldenMorningEnd = solarNoon
    }
    if (goldenEveningEnd !== null && raw.goldenEveningStartMs === null && solarNoon !== null &&
      raw.noonAltitude >= SolarAngles.GOLDEN_LOW) {
      goldenEveningStart = solarNoon
    }
    const blueMorningStart = localMinute(raw.blueMorningStartMs, dayStart)
    const blueMorningEnd = localMinute(raw.blueMorningEndMs, dayStart)
    const blueEveningStart = localMinute(raw.blueEveningStartMs, dayStart)
    const blueEveningEnd = localMinute(raw.blueEveningEndMs, dayStart)

    let blueMorning: [number, number] | null = null
    if (blueMorningStart !== null && blueMorningEnd !== null) {
      blueMorning = [blueMorningStart, blueMorningEnd] as [number, number]
    }
    let blueEvening: [number, number] | null = null
    if (blueEveningStart !== null && blueEveningEnd !== null) {
      blueEvening = [blueEveningStart, blueEveningEnd] as [number, number]
    }

    let dayLength: number | null = null
    if (sunrise !== null && sunset !== null && sunset > sunrise) {
      dayLength = sunset - sunrise
    }

    let polar: string = ''
    if (raw.sunriseMs === null && raw.sunsetMs === null) {
      polar = raw.noonAltitude > 0 ? AppConst.POLAR_DAY : AppConst.POLAR_NIGHT
    }

    const events: SolarEvent[] = []
    SolarTimeEngine.addEvent(events, AppConst.EVENT_BLUE, '蓝调时刻开始',
      civilDawn, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_GOLDEN, '黄金时刻开始',
      goldenMorningStart, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_SUNRISE, '日出',
      sunrise, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_GOLDEN, '黄金时刻结束',
      goldenMorningEnd, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_NOON, '太阳正午',
      solarNoon, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_GOLDEN, '黄金时刻开始',
      goldenEveningStart, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_SUNSET, '日落',
      sunset, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_GOLDEN, '黄金时刻结束',
      goldenEveningEnd, dayStart, lat, lon)
    SolarTimeEngine.addEvent(events, AppConst.EVENT_BLUE, '蓝调时刻结束',
      civilDusk, dayStart, lat, lon)

    events.sort((a: SolarEvent, b: SolarEvent): number => {
      const ta = a.timeMinutes === null ? 0 : a.timeMinutes
      const tb = b.timeMinutes === null ? 0 : b.timeMinutes
      return ta - tb
    })

    const result: SolarDay = {
      date: SolarTimeEngine.dateKey(new Date(year, month0, day, 12, 0, 0)),
      sunrise: sunrise,
      sunset: sunset,
      solarNoon: solarNoon,
      goldenMorningStart: goldenMorningStart,
      goldenMorningEnd: goldenMorningEnd,
      goldenEveningStart: goldenEveningStart,
      goldenEveningEnd: goldenEveningEnd,
      blueMorning: blueMorning,
      blueEvening: blueEvening,
      civilDawn: civilDawn,
      civilDusk: civilDusk,
      dayLengthMinutes: dayLength,
      sunEvents: events,
      noonAltitude: raw.noonAltitude,
      polar: polar
    }
    return result
  }

  private static addEvent(events: SolarEvent[], type: string, label: string,
    minute: number | null, dayStart: number, lat: number, lon: number): void {
    if (minute === null) {
      return
    }
    const ms = dayStart + minute * 60000
    const pos = SolarCalculator.getSunPositionByMs(ms, lat, lon)
    const event: SolarEvent = {
      type: type,
      label: label,
      timeMinutes: minute,
      azimuth: pos.azimuth
    }
    events.push(event)
  }

  /** 连续多天预报 */
  static buildDays(date: Date, lat: number, lon: number, tzOffsetMin: number, count: number): SolarDay[] {
    const list: SolarDay[] = []
    for (let i = 0; i < count; i++) {
      const d = SolarTimeEngine.addDays(date, i)
      list.push(SolarTimeEngine.buildDay(d, lat, lon, tzOffsetMin))
    }
    return list
  }

  // ------------------------------------------------------------------ 格式化

  static formatTime(minutes: number | null, timeFormat: string): string {
    if (minutes === null) {
      return '--:--'
    }
    let m = Math.round(minutes)
    m = ((m % AppConst.MINUTES_PER_DAY) + AppConst.MINUTES_PER_DAY) % AppConst.MINUTES_PER_DAY
    const h = Math.floor(m / 60)
    const mm = m % 60
    if (timeFormat === AppConst.TIME_FORMAT_12) {
      const suffix = h < 12 ? ' AM' : ' PM'
      let h12 = h % 12
      if (h12 === 0) {
        h12 = 12
      }
      return `${h12}:${pad2(mm)}${suffix}`
    }
    return `${pad2(h)}:${pad2(mm)}`
  }

  static formatRange(start: number | null, end: number | null, timeFormat: string): string {
    if (start === null || end === null) {
      return '--:--'
    }
    return `${SolarTimeEngine.formatTime(start, timeFormat)} – ${SolarTimeEngine.formatTime(end, timeFormat)}`
  }

  static formatDuration(minutes: number | null): string {
    if (minutes === null) {
      return '--'
    }
    const total = Math.max(0, Math.round(minutes))
    const h = Math.floor(total / 60)
    const m = total % 60
    if (h <= 0) {
      return `${m} 分钟`
    }
    if (m === 0) {
      return `${h} 小时`
    }
    return `${h} 小时 ${m} 分`
  }

  static formatCountdown(minutes: number): string {
    const total = Math.max(0, Math.round(minutes))
    const h = Math.floor(total / 60)
    const m = total % 60
    if (h <= 0) {
      return `${m} 分钟`
    }
    if (m === 0) {
      return `${h} 小时`
    }
    return `${h} 小时 ${m} 分`
  }

  static compassDirection(azimuth: number): string {
    const labels: string[] = ['北', '东北', '东', '东南', '南', '西南', '西', '西北']
    let az = ((azimuth % 360) + 360) % 360
    const index = Math.round(az / 45) % 8
    return labels[index]
  }

  static formatAzimuth(azimuth: number): string {
    return `${Math.round(azimuth)}° ${SolarTimeEngine.compassDirection(azimuth)}`
  }

  static weekdayLabel(date: Date): string {
    const labels: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']
    return labels[date.getDay()]
  }

  static monthDayLabel(date: Date): string {
    return `${date.getMonth() + 1}月${date.getDate()}日`
  }

  static polarNote(day: SolarDay): string {
    if (day.polar === AppConst.POLAR_DAY) {
      return '极昼：太阳整日不落'
    }
    if (day.polar === AppConst.POLAR_NIGHT) {
      return '极夜：太阳整日不升'
    }
    return ''
  }

  // ------------------------------------------------------------- 黄金时刻状态

  private static momentWindows(day: SolarDay): MomentWindow[] {
    const windows: MomentWindow[] = []
    if (day.goldenMorningStart !== null && day.goldenMorningEnd !== null &&
      day.goldenMorningEnd > day.goldenMorningStart) {
      const w: MomentWindow = {
        start: day.goldenMorningStart,
        end: day.goldenMorningEnd,
        kind: 'golden',
        name: '晨光黄金时刻'
      }
      windows.push(w)
    }
    if (day.goldenEveningStart !== null && day.goldenEveningEnd !== null &&
      day.goldenEveningEnd > day.goldenEveningStart) {
      const w: MomentWindow = {
        start: day.goldenEveningStart,
        end: day.goldenEveningEnd,
        kind: 'golden',
        name: '暮光黄金时刻'
      }
      windows.push(w)
    }
    const blueMorning = day.blueMorning
    if (blueMorning !== null && blueMorning[1] > blueMorning[0]) {
      const w: MomentWindow = {
        start: blueMorning[0],
        end: blueMorning[1],
        kind: 'blue',
        name: '晨光蓝调时刻'
      }
      windows.push(w)
    }
    const blueEvening = day.blueEvening
    if (blueEvening !== null && blueEvening[1] > blueEvening[0]) {
      const w: MomentWindow = {
        start: blueEvening[0],
        end: blueEvening[1],
        kind: 'blue',
        name: '暮光蓝调时刻'
      }
      windows.push(w)
    }
    return windows
  }

  /** 计算首页倒计时卡状态：优先进行中的黄金 → 进行中的蓝调 → 下一段黄金 */
  static lightStatus(today: SolarDay, tomorrow: SolarDay,
    nowMinutes: number, timeFormat: string): LightMomentStatus {
    const windows = SolarTimeEngine.momentWindows(today)

    let active: MomentWindow | null = null
    for (let i = 0; i < windows.length; i++) {
      const w = windows[i]
      if (w.kind === 'golden' && nowMinutes >= w.start && nowMinutes < w.end) {
        active = w
        break
      }
    }
    if (active === null) {
      for (let i = 0; i < windows.length; i++) {
        const w = windows[i]
        if (w.kind === 'blue' && nowMinutes >= w.start && nowMinutes < w.end) {
          active = w
          break
        }
      }
    }
    if (active !== null) {
      const isGolden = active.kind === 'golden'
      const status: LightMomentStatus = {
        state: isGolden ? 'golden-active' : 'blue-active',
        title: isGolden ? '黄金时刻进行中' : '蓝调时刻进行中',
        detail: `${active.name} · 至 ${SolarTimeEngine.formatTime(active.end, timeFormat)}`,
        remainMinutes: active.end - nowMinutes,
        startMinutes: active.start,
        endMinutes: active.end,
        isTomorrow: false,
        accent: active.kind
      }
      return status
    }

    let nextGolden: MomentWindow | null = null
    for (let i = 0; i < windows.length; i++) {
      const w = windows[i]
      if (w.kind === 'golden' && w.start > nowMinutes) {
        if (nextGolden === null || w.start < nextGolden.start) {
          nextGolden = w
        }
      }
    }
    if (nextGolden !== null) {
      const status: LightMomentStatus = {
        state: 'before-golden',
        title: '距离黄金时刻',
        detail: `${nextGolden.name} · ${SolarTimeEngine.formatTime(nextGolden.start, timeFormat)} 开始`,
        remainMinutes: nextGolden.start - nowMinutes,
        startMinutes: nextGolden.start,
        endMinutes: nextGolden.end,
        isTomorrow: false,
        accent: 'golden'
      }
      return status
    }

    const tomorrowWindows = SolarTimeEngine.momentWindows(tomorrow)
    let tomorrowGolden: MomentWindow | null = null
    for (let i = 0; i < tomorrowWindows.length; i++) {
      const w = tomorrowWindows[i]
      if (w.kind === 'golden') {
        if (tomorrowGolden === null || w.start < tomorrowGolden.start) {
          tomorrowGolden = w
        }
      }
    }
    if (tomorrowGolden !== null) {
      const status: LightMomentStatus = {
        state: 'before-golden',
        title: '距离明天黄金时刻',
        detail: `${tomorrowGolden.name} · ${SolarTimeEngine.formatTime(tomorrowGolden.start, timeFormat)} 开始`,
        remainMinutes: (AppConst.MINUTES_PER_DAY - nowMinutes) + tomorrowGolden.start,
        startMinutes: tomorrowGolden.start,
        endMinutes: tomorrowGolden.end,
        isTomorrow: true,
        accent: 'golden'
      }
      return status
    }

    const none: LightMomentStatus = {
      state: 'none',
      title: '今日无黄金时刻',
      detail: '高纬度地区可能处于极昼或极夜，光照持续特征不同',
      remainMinutes: 0,
      startMinutes: null,
      endMinutes: null,
      isTomorrow: false,
      accent: 'muted'
    }
    return none
  }

  /** 当前时刻是否处于黄金时刻内 */
  static isGoldenNow(day: SolarDay, nowMinutes: number): boolean {
    const windows = SolarTimeEngine.momentWindows(day)
    for (let i = 0; i < windows.length; i++) {
      const w = windows[i]
      if (w.kind === 'golden' && nowMinutes >= w.start && nowMinutes < w.end) {
        return true
      }
    }
    return false
  }

  /** 当前时刻的太阳高度角阈值说明（供知识/调试使用） */
  static altitudeBandLabel(altitude: number): string {
    if (altitude > SolarAngles.GOLDEN_HIGH) {
      return '日光充足'
    }
    if (altitude >= SolarAngles.GOLDEN_LOW) {
      return '黄金时刻'
    }
    if (altitude >= SolarAngles.BLUE_LOW) {
      return '蓝调时刻'
    }
    if (altitude >= SolarAngles.CIVIL) {
      return '民用暮光'
    }
    if (altitude >= SolarAngles.NAUTICAL) {
      return '航海暮光'
    }
    if (altitude >= SolarAngles.ASTRONOMICAL) {
      return '天文暮光'
    }
    return '夜空'
  }
}
