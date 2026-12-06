/**
 * SolarCalculator —— 纯本地太阳位置算法
 *
 * 基于 NOAA / SunCalc 的经典低精度展开式：
 *   儒略日 → 太阳平近点角 → 黄经 → 赤纬 / 赤经 → 时差修正 → 事件时刻
 * 典型精度：中低纬度 ±1 分钟，全年可用；高纬度自动返回 null 表示极昼/极夜。
 *
 * 本文件完全自包含：除模型类型外不 import 任何 UI / 系统能力，可独立单测。
 */

import { SunPosition } from '../model/SolarTypes'

const DAY_MS: number = 86400000
const J1970: number = 2440588
const J2000: number = 2451545
const J0: number = 0.0009
const PI: number = Math.PI
const TWO_PI: number = Math.PI * 2
const RAD: number = Math.PI / 180
const OBLIQUITY: number = 23.4397 * RAD

/** 原生事件时刻（UTC 毫秒） */
export interface RawSolarTimes {
  solarNoonMs: number
  sunriseMs: number | null
  sunsetMs: number | null
  civilDawnMs: number | null
  civilDuskMs: number | null
  goldenMorningStartMs: number | null
  goldenMorningEndMs: number | null
  goldenEveningStartMs: number | null
  goldenEveningEndMs: number | null
  blueMorningStartMs: number | null
  blueMorningEndMs: number | null
  blueEveningStartMs: number | null
  blueEveningEndMs: number | null
  nauticalDawnMs: number | null
  nauticalDuskMs: number | null
  astroDawnMs: number | null
  astroDuskMs: number | null
  noonAltitude: number
}

interface EventPair {
  riseMs: number | null
  setMs: number | null
}

interface SunCoords {
  dec: number
  ra: number
}

function deg2rad(deg: number): number {
  return deg * RAD
}

function rad2deg(rad: number): number {
  return rad / RAD
}

function clamp(v: number, min: number, max: number): number {
  if (v < min) {
    return min
  }
  if (v > max) {
    return max
  }
  return v
}

function toDays(date: Date): number {
  return date.getTime() / DAY_MS - 0.5 + J1970 - J2000
}

function fromJulian(j: number): Date {
  return new Date((j + 0.5 - J1970) * DAY_MS)
}

function solarMeanAnomaly(d: number): number {
  return deg2rad(357.5291 + 0.98560028 * d)
}

function eclipticLongitude(m: number): number {
  const c = deg2rad(1.9148 * Math.sin(m) + 0.02 * Math.sin(2 * m) + 0.0003 * Math.sin(3 * m))
  const p = deg2rad(102.9372)
  return m + c + p + PI
}

function declination(l: number, b: number): number {
  return Math.asin(clamp(
    Math.sin(b) * Math.cos(OBLIQUITY) + Math.cos(b) * Math.sin(OBLIQUITY) * Math.sin(l),
    -1, 1))
}

function rightAscension(l: number, b: number): number {
  return Math.atan2(
    Math.sin(l) * Math.cos(OBLIQUITY) - Math.tan(b) * Math.sin(OBLIQUITY),
    Math.cos(l))
}

function siderealTime(d: number, lw: number): number {
  return deg2rad(280.16 + 360.9856235 * d) - lw
}

function sunCoords(d: number): SunCoords {
  const m = solarMeanAnomaly(d)
  const l = eclipticLongitude(m)
  const coords: SunCoords = {
    dec: declination(l, 0),
    ra: rightAscension(l, 0)
  }
  return coords
}

function julianCycle(d: number, lw: number): number {
  return Math.round(d - J0 - lw / TWO_PI)
}

function approxTransit(hourAngleRad: number, lw: number, n: number): number {
  return J0 + (hourAngleRad + lw) / TWO_PI + n
}

function solarTransitJ(ds: number, m: number, l: number): number {
  return J2000 + ds + 0.0053 * Math.sin(m) - 0.0069 * Math.sin(2 * l)
}

/** 给定太阳高度角阈值求时角；极昼/极夜返回 null */
function hourAngle(h: number, phi: number, dec: number): number | null {
  const cosH = (Math.sin(h) - Math.sin(phi) * Math.sin(dec)) /
    (Math.cos(phi) * Math.cos(dec))
  if (cosH > 1 || cosH < -1) {
    return null
  }
  return Math.acos(cosH)
}

function setJulian(h: number, lw: number, phi: number, dec: number,
  n: number, m: number, l: number): number | null {
  const w = hourAngle(h, phi, dec)
  if (w === null) {
    return null
  }
  const a = approxTransit(w, lw, n)
  return solarTransitJ(a, m, l)
}

export class SolarCalculator {
  /**
   * 计算某一天的全部光照事件。
   * @param utcNoon 该地“本地正午”对应的 UTC 时刻（推荐这么做以获得最高精度）
   */
  static computeRaw(utcNoon: Date, lat: number, lon: number): RawSolarTimes {
    const lw = deg2rad(-lon)
    const phi = deg2rad(lat)
    const d = toDays(utcNoon)
    const n = julianCycle(d, lw)
    const ds = approxTransit(0, lw, n)
    const m = solarMeanAnomaly(ds)
    const l = eclipticLongitude(m)
    const dec = declination(l, 0)
    const jNoon = solarTransitJ(ds, m, l)

    const horizon = SolarCalculator.pair(-0.833, jNoon, lw, phi, dec, n, m, l)
    const civil = SolarCalculator.pair(-6, jNoon, lw, phi, dec, n, m, l)
    const nautical = SolarCalculator.pair(-12, jNoon, lw, phi, dec, n, m, l)
    const astro = SolarCalculator.pair(-18, jNoon, lw, phi, dec, n, m, l)
    const goldenLow = SolarCalculator.pair(-4, jNoon, lw, phi, dec, n, m, l)
    const goldenHigh = SolarCalculator.pair(6, jNoon, lw, phi, dec, n, m, l)

    const noonDate = fromJulian(jNoon)
    const noonPosition = SolarCalculator.getSunPosition(noonDate, lat, lon)

    const raw: RawSolarTimes = {
      solarNoonMs: noonDate.getTime(),
      sunriseMs: horizon.riseMs,
      sunsetMs: horizon.setMs,
      civilDawnMs: civil.riseMs,
      civilDuskMs: civil.setMs,
      goldenMorningStartMs: goldenLow.riseMs,
      goldenMorningEndMs: goldenHigh.riseMs,
      goldenEveningStartMs: goldenHigh.setMs,
      goldenEveningEndMs: goldenLow.setMs,
      blueMorningStartMs: civil.riseMs,
      blueMorningEndMs: goldenLow.riseMs,
      blueEveningStartMs: goldenLow.setMs,
      blueEveningEndMs: civil.setMs,
      nauticalDawnMs: nautical.riseMs,
      nauticalDuskMs: nautical.setMs,
      astroDawnMs: astro.riseMs,
      astroDuskMs: astro.setMs,
      noonAltitude: noonPosition.altitude
    }
    return raw
  }

  private static pair(hDeg: number, jNoon: number, lw: number, phi: number,
    dec: number, n: number, m: number, l: number): EventPair {
    const jSet = setJulian(deg2rad(hDeg), lw, phi, dec, n, m, l)
    if (jSet === null) {
      const empty: EventPair = { riseMs: null, setMs: null }
      return empty
    }
    const jRise = jNoon - (jSet - jNoon)
    const pair: EventPair = {
      riseMs: fromJulian(jRise).getTime(),
      setMs: fromJulian(jSet).getTime()
    }
    return pair
  }

  /** 某一时刻的太阳位置（方位角自正北顺时针，高度角 -90~90） */
  static getSunPosition(date: Date, lat: number, lon: number): SunPosition {
    const lw = deg2rad(-lon)
    const phi = deg2rad(lat)
    const d = toDays(date)
    const c = sunCoords(d)
    const h = siderealTime(d, lw) - c.ra
    const alt = Math.asin(clamp(
      Math.sin(phi) * Math.sin(c.dec) + Math.cos(phi) * Math.cos(c.dec) * Math.cos(h),
      -1, 1))
    const az = Math.atan2(
      Math.sin(h),
      Math.cos(h) * Math.sin(phi) - Math.tan(c.dec) * Math.cos(phi))
    let azDeg = rad2deg(az) + 180
    azDeg = ((azDeg % 360) + 360) % 360
    const pos: SunPosition = {
      azimuth: azDeg,
      altitude: rad2deg(alt)
    }
    return pos
  }

  static getSunPositionByMs(ms: number, lat: number, lon: number): SunPosition {
    return SolarCalculator.getSunPosition(new Date(ms), lat, lon)
  }
}
