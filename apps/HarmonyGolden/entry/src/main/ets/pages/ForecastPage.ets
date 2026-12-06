/**
 * ForecastPage —— 7 日光照预报（Tab）
 * 每天一行关键事件摘要，点击展开该日完整时刻表。
 */

import { SolarDay, SolarEvent } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'
import { UiColors } from '../model/UiTheme'
import { SolarTimeEngine } from '../core/SolarTimeEngine'
import { EventCard } from '../components/EventCard'

@Component
export struct ForecastContent {
  @StorageProp('theme') theme: string = 'dark'
  @StorageProp('timeFormat') timeFormat: string = '24h'
  @StorageProp('currentCityName') cityName: string = AppConst.DEFAULT_CITY_NAME
  @StorageProp('currentCityLat') @Watch('onGeoChanged') lat: number = AppConst.DEFAULT_LAT
  @StorageProp('currentCityLon') @Watch('onGeoChanged') lon: number = AppConst.DEFAULT_LON
  @StorageProp('currentCityTz') @Watch('onGeoChanged') tzOffsetMin: number = AppConst.DEFAULT_TZ

  @State days: SolarDay[] = []
  @State expandedIndex: number = -1

  aboutToAppear(): void {
    this.rebuild()
  }

  private onGeoChanged(changedPropertyName: string): void {
    this.rebuild()
  }

  private rebuild(): void {
    const now = new Date()
    this.days = SolarTimeEngine.buildDays(now, this.lat, this.lon, this.tzOffsetMin, 7)
  }

  private weekdayOf(dateStr: string): string {
    const parts = dateStr.split('-')
    if (parts.length !== 3) {
      return ''
    }
    const date = new Date(Number.parseInt(parts[0]), Number.parseInt(parts[1]) - 1,
      Number.parseInt(parts[2]), 12, 0, 0)
    return SolarTimeEngine.weekdayLabel(date)
  }

  private dateShort(dateStr: string): string {
    const parts = dateStr.split('-')
    if (parts.length !== 3) {
      return dateStr
    }
    return `${Number.parseInt(parts[1])}/${Number.parseInt(parts[2])}`
  }

  private dayBarPercent(day: SolarDay): string {
    if (day.dayLengthMinutes === null) {
      return '0%'
    }
    const percent = Math.round(day.dayLengthMinutes / AppConst.MINUTES_PER_DAY * 100)
    return `${percent}%`
  }

  private toggle(index: number): void {
    this.expandedIndex = this.expandedIndex === index ? -1 : index
  }

  @Builder
  DayRow(day: SolarDay, index: number) {
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        Column({ space: 2 }) {
          Text(this.dateShort(day.date))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(index === 0 ? UiColors.ACCENT : UiColors.text(this.theme))
          Text(index === 0 ? '今天' : this.weekdayOf(day.date))
            .fontSize(11)
            .fontColor(index === 0 ? UiColors.ACCENT : UiColors.faintText(this.theme))
        }
        .width(54)
        .alignItems(HorizontalAlign.Start)

        Column({ space: 5 }) {
          Row({ space: 12 }) {
            Text(`日出 ${SolarTimeEngine.formatTime(day.sunrise, this.timeFormat)}`)
              .fontSize(12)
              .fontColor(UiColors.ORANGE)
            Text(`日落 ${SolarTimeEngine.formatTime(day.sunset, this.timeFormat)}`)
              .fontSize(12)
              .fontColor(UiColors.RED)
            Blank()
            Text(SolarTimeEngine.formatDuration(day.dayLengthMinutes))
              .fontSize(11)
              .fontColor(UiColors.subText(this.theme))
          }
          .width('100%')

          Text(`晨金 ${SolarTimeEngine.formatRange(day.goldenMorningStart, day.goldenMorningEnd,
            this.timeFormat)}   暮金 ${SolarTimeEngine.formatRange(day.goldenEveningStart,
            day.goldenEveningEnd, this.timeFormat)}`)
            .fontSize(10)
            .fontColor(UiColors.faintText(this.theme))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.expandedIndex === index ? '收起' : '展开')
          .fontSize(10)
          .fontColor(UiColors.ACCENT)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(8)
          .backgroundColor(UiColors.chipActive(this.theme))
      }
      .width('100%')

      Row() {
        Row()
          .height(4)
          .width(this.dayBarPercent(day))
          .borderRadius(2)
          .backgroundColor(UiColors.GOLD)
      }
      .width('100%')
      .height(4)
      .borderRadius(2)
      .backgroundColor(UiColors.chip(this.theme))
      .clip(true)

      if (SolarTimeEngine.polarNote(day).length > 0) {
        Text(SolarTimeEngine.polarNote(day))
          .fontSize(11)
          .fontColor(UiColors.BLUE)
      }

      if (this.expandedIndex === index) {
        Divider().color(UiColors.border(this.theme))
        if (day.sunEvents.length === 0) {
          Text('当天无常规光照事件')
            .fontSize(12)
            .fontColor(UiColors.faintText(this.theme))
        } else {
          Column({ space: 8 }) {
            ForEach(day.sunEvents, (event: SolarEvent, eventIndex: number) => {
              EventCard({
                event: event,
                timeFormat: this.timeFormat,
                theme: this.theme,
                highlighted: false
              })
            }, (event: SolarEvent, eventIndex: number) =>
              `${event.type}_${event.label}_${eventIndex}`)
          }
          .width('100%')
        }
      }
    }
    .width('100%')
    .padding(14)
    .borderRadius(14)
    .backgroundColor(UiColors.card(this.theme))
    .border({
      width: index === 0 ? 1.5 : 1,
      color: index === 0 ? UiColors.ACCENT : UiColors.border(this.theme)
    })
    .onClick(() => {
      this.toggle(index)
    })
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 3 }) {
          Text('7 日光照预报')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text(`${this.cityName} · 日出日落 / 黄金 / 蓝调`)
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text('点击展开')
          .fontSize(11)
          .fontColor(UiColors.subText(this.theme))
      }
      .width('100%')

      List({ space: 10 }) {
        ForEach(this.days, (day: SolarDay, index: number) => {
          ListItem() {
            this.DayRow(day, index)
          }
        }, (day: SolarDay, index: number) => `${day.date}_${index}`)
        ListItem() {
          Blank().height(24)
        }
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, top: 10 })
  }
}

@Entry
@Component
struct ForecastPage {
  @StorageProp('theme') theme: string = 'dark'

  build() {
    Column() {
      ForecastContent()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
