/**
 * SunPathPage —— 太阳轨迹罗盘（Tab）
 * Canvas 全天轨迹 + 当前太阳位置 + 方位角罗盘 + 关键数字。
 */

import { SolarDay, SunPosition, SolarEvent } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'
import { UiColors } from '../model/UiTheme'
import { SolarTimeEngine } from '../core/SolarTimeEngine'
import { SolarCalculator } from '../core/SolarCalculator'
import { SunPathCanvas } from '../components/SunPathCanvas'
import { CompassDial } from '../components/CompassDial'

@Component
export struct SunPathContent {
  @StorageProp('theme') theme: string = 'dark'
  @StorageProp('timeFormat') timeFormat: string = '24h'
  @StorageProp('currentCityName') cityName: string = AppConst.DEFAULT_CITY_NAME
  @StorageProp('currentCityLat') @Watch('onGeoChanged') lat: number = AppConst.DEFAULT_LAT
  @StorageProp('currentCityLon') @Watch('onGeoChanged') lon: number = AppConst.DEFAULT_LON
  @StorageProp('currentCityTz') @Watch('onGeoChanged') tzOffsetMin: number = AppConst.DEFAULT_TZ

  @State day: SolarDay = SolarTimeEngine.emptyDay('')
  @State nowMinutes: number = 0
  @State sunPosition: SunPosition = { azimuth: 0, altitude: 0 }
  @State dateLabel: string = ''

  private timerId: number = -1

  aboutToAppear(): void {
    this.rebuild()
    this.startTimer()
  }

  aboutToDisappear(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
  }

  private startTimer(): void {
    if (this.timerId >= 0) {
      return
    }
    this.timerId = setInterval(() => {
      this.tick()
    }, 30000)
  }

  private onGeoChanged(changedPropertyName: string): void {
    this.rebuild()
  }

  private rebuild(): void {
    const now = new Date()
    this.day = SolarTimeEngine.buildDay(now, this.lat, this.lon, this.tzOffsetMin)
    this.nowMinutes = now.getHours() * 60 + now.getMinutes()
    this.sunPosition = SolarCalculator.getSunPosition(now, this.lat, this.lon)
    this.dateLabel = `${SolarTimeEngine.weekdayLabel(now)} ${SolarTimeEngine.monthDayLabel(now)}`
  }

  private tick(): void {
    const now = new Date()
    if (this.day.date !== SolarTimeEngine.dateKey(now)) {
      this.rebuild()
      return
    }
    this.nowMinutes = now.getHours() * 60 + now.getMinutes()
    this.sunPosition = SolarCalculator.getSunPosition(now, this.lat, this.lon)
  }

  private eventAzimuth(type: string): number {
    for (let i = 0; i < this.day.sunEvents.length; i++) {
      const event: SolarEvent = this.day.sunEvents[i]
      if (event.type === type) {
        return event.azimuth
      }
    }
    return 0
  }

  private blueMorningStart(): number | null {
    const range = this.day.blueMorning
    return range === null ? null : range[0]
  }

  private blueMorningEnd(): number | null {
    const range = this.day.blueMorning
    return range === null ? null : range[1]
  }

  private blueEveningStart(): number | null {
    const range = this.day.blueEvening
    return range === null ? null : range[0]
  }

  private blueEveningEnd(): number | null {
    const range = this.day.blueEvening
    return range === null ? null : range[1]
  }

  @Builder
  MiniStat(label: string, value: string, color: string) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(10)
        .fontColor(UiColors.faintText(this.theme))
      Text(value)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)
  }

  @Builder
  LegendDot(color: string, label: string) {
    Row({ space: 5 }) {
      Column()
        .width(12)
        .height(3)
        .borderRadius(2)
        .backgroundColor(color)
      Text(label)
        .fontSize(10)
        .fontColor(UiColors.faintText(this.theme))
    }
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 3 }) {
          Text('太阳轨迹罗盘')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text(`${this.cityName} · ${this.dateLabel} · 方位角自正北顺时针`)
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        Row({ space: 10 }) {
          this.MiniStat('方位角', SolarTimeEngine.formatAzimuth(this.sunPosition.azimuth),
            UiColors.ACCENT)
          this.MiniStat('高度角', `${Math.round(this.sunPosition.altitude)}°`, UiColors.SUN)
          this.MiniStat('光照阶段',
            SolarTimeEngine.altitudeBandLabel(this.sunPosition.altitude), UiColors.BLUE)
        }
        .width('100%')
        .padding(14)
        .borderRadius(14)
        .backgroundColor(UiColors.card(this.theme))
        .border({ width: 1, color: UiColors.border(this.theme) })

        Column({ space: 8 }) {
          SunPathCanvas({
            day: this.day,
            lat: this.lat,
            lon: this.lon,
            tzOffsetMin: this.tzOffsetMin,
            nowMinutes: this.nowMinutes,
            timeFormat: this.timeFormat,
            theme: this.theme
          })
            .width('100%')
            .height(280)
          Row({ space: 14 }) {
            this.LegendDot(UiColors.GOLD, '日间轨迹')
            this.LegendDot(UiColors.BLUE, '蓝调')
            this.LegendDot(UiColors.faintText(this.theme), '夜间')
            Blank()
            Text(SolarTimeEngine.polarNote(this.day).length > 0
              ? SolarTimeEngine.polarNote(this.day)
              : `正午高度 ${Math.round(this.day.noonAltitude)}°`)
              .fontSize(10)
              .fontColor(UiColors.faintText(this.theme))
          }
          .width('100%')
        }
        .width('100%')
        .padding(10)
        .borderRadius(16)
        .backgroundColor(UiColors.card(this.theme))
        .border({ width: 1, color: UiColors.border(this.theme) })

        Row({ space: 12 }) {
          Column() {
            CompassDial({
              azimuth: this.sunPosition.azimuth,
              altitude: this.sunPosition.altitude,
              theme: this.theme
            })
              .width('100%')
              .height('100%')
          }
          .width(172)
          .height(172)
          .padding(4)
          .borderRadius(16)
          .backgroundColor(UiColors.cardElevated(this.theme))

          Column({ space: 10 }) {
            Column({ space: 3 }) {
              Text('当前太阳方位')
                .fontSize(11)
                .fontColor(UiColors.faintText(this.theme))
              Text(SolarTimeEngine.formatAzimuth(this.sunPosition.azimuth))
                .fontSize(26)
                .fontWeight(FontWeight.Bold)
                .fontColor(UiColors.ACCENT)
            }
            .alignItems(HorizontalAlign.Start)

            Column({ space: 4 }) {
              Text(`日出方位 ${SolarTimeEngine.formatAzimuth(this.eventAzimuth('sunrise'))}`)
                .fontSize(11)
                .fontColor(UiColors.subText(this.theme))
              Text(`日落方位 ${SolarTimeEngine.formatAzimuth(this.eventAzimuth('sunset'))}`)
                .fontSize(11)
                .fontColor(UiColors.subText(this.theme))
              Text(`日出 ${SolarTimeEngine.formatTime(this.day.sunrise, this.timeFormat)} · ` +
                `日落 ${SolarTimeEngine.formatTime(this.day.sunset, this.timeFormat)}`)
                .fontSize(11)
                .fontColor(UiColors.subText(this.theme))
            }
            .alignItems(HorizontalAlign.Start)

            Text('构图提示：让太阳位于画面既定方位，可预判逆光与侧光。')
              .fontSize(10)
              .lineHeight(16)
              .fontColor(UiColors.faintText(this.theme))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Column({ space: 10 }) {
          Text('今日光照窗口')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Row() {
            this.MiniStat('晨光黄金',
              SolarTimeEngine.formatRange(this.day.goldenMorningStart,
                this.day.goldenMorningEnd, this.timeFormat), UiColors.GOLD)
            this.MiniStat('暮光黄金',
              SolarTimeEngine.formatRange(this.day.goldenEveningStart,
                this.day.goldenEveningEnd, this.timeFormat), UiColors.RED)
          }
          .width('100%')
          Row() {
            this.MiniStat('晨光蓝调',
              SolarTimeEngine.formatRange(this.blueMorningStart(), this.blueMorningEnd(),
                this.timeFormat), UiColors.BLUE)
            this.MiniStat('暮光蓝调',
              SolarTimeEngine.formatRange(this.blueEveningStart(), this.blueEveningEnd(),
                this.timeFormat), UiColors.TWILIGHT)
          }
          .width('100%')
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding(14)
        .borderRadius(14)
        .backgroundColor(UiColors.card(this.theme))
        .border({ width: 1, color: UiColors.border(this.theme) })

        Text('轨迹为每 10 分钟采样的太阳位置；地平线以下为夜间虚线。')
          .fontSize(10)
          .fontColor(UiColors.faintText(this.theme))
          .width('100%')

        Blank().height(24)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}

@Entry
@Component
struct SunPathPage {
  @StorageProp('theme') theme: string = 'dark'

  build() {
    Column() {
      SunPathContent()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
