/**
 * 全局常量：太阳角度阈值、默认地点、设置选项等。
 */

/** 太阳高度角阈值（度） */
export class SolarAngles {
  /** 日出/日落：含大气折射与太阳视半径 */
  static readonly HORIZON: number = -0.833
  /** 民用蒙影边界 */
  static readonly CIVIL: number = -6
  /** 蓝调时刻区间：-6° ~ -4° */
  static readonly BLUE_LOW: number = -6
  static readonly BLUE_HIGH: number = -4
  /** 黄金时刻区间：-4° ~ +6° */
  static readonly GOLDEN_LOW: number = -4
  static readonly GOLDEN_HIGH: number = 6
  /** 航海蒙影（知识页展示） */
  static readonly NAUTICAL: number = -12
  /** 天文蒙影（知识页展示） */
  static readonly ASTRONOMICAL: number = -18
}

export class AppConst {
  static readonly BUNDLE_NAME: string = 'com.harmonygolden.app'
  static readonly ABILITY_NAME: string = 'EntryAbility'

  static readonly DEFAULT_CITY_ID: string = 'beijing'
  static readonly DEFAULT_CITY_NAME: string = '北京'
  static readonly DEFAULT_CITY_REGION: string = '北京市'
  static readonly DEFAULT_LAT: number = 39.9042
  static readonly DEFAULT_LON: number = 116.4074
  static readonly DEFAULT_TZ: number = 480

  static readonly MINUTES_PER_DAY: number = 1440
  static readonly LEAD_OPTIONS: number[] = [15, 30, 45, 60]

  static readonly TIME_FORMAT_24: string = '24h'
  static readonly TIME_FORMAT_12: string = '12h'

  static readonly TARGET_GOLDEN: string = 'golden'
  static readonly TARGET_SUNRISE: string = 'sunrise'
  static readonly TARGET_SUNSET: string = 'sunset'

  static readonly EVENT_BLUE: string = 'blue'
  static readonly EVENT_GOLDEN: string = 'golden'
  static readonly EVENT_SUNRISE: string = 'sunrise'
  static readonly EVENT_SUNSET: string = 'sunset'
  static readonly EVENT_NOON: string = 'noon'

  static readonly POLAR_DAY: string = 'day'
  static readonly POLAR_NIGHT: string = 'night'
}
