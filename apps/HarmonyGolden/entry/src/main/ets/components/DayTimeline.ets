/**
 * DayTimeline —— 一天光照时刻表时间轴
 */

import { SolarDay, SolarEvent } from '../model/SolarTypes'
import { UiColors } from '../model/UiTheme'
import { SolarTimeEngine } from '../core/SolarTimeEngine'

@Component
export struct DayTimeline {
  @Prop day: SolarDay = SolarTimeEngine.emptyDay('')
  @Prop nowMinutes: number = 0
  @Prop timeFormat: string = '24h'
  @Prop theme: string = 'dark'

  private nextIndex(): number {
    const events = this.day.sunEvents
    for (let i = 0; i < events.length; i++) {
      const t = events[i].timeMinutes
      if (t !== null && t >= this.nowMinutes) {
        return i
      }
    }
    return -1
  }

  private isNext(index: number): boolean {
    return index === this.nextIndex()
  }

  build() {
    Column() {
      if (this.day.sunEvents.length === 0) {
        Column({ space: 8 }) {
          Text(SolarTimeEngine.polarNote(this.day).length > 0
            ? SolarTimeEngine.polarNote(this.day)
            : '今日暂无可用时刻')
            .fontSize(14)
            .fontColor(UiColors.subText(this.theme))
          Text('该纬度当天太阳未达到常规光照阈值')
            .fontSize(12)
            .fontColor(UiColors.faintText(this.theme))
        }
        .width('100%')
        .padding(24)
        .alignItems(HorizontalAlign.Center)
      } else {
        ForEach(this.day.sunEvents, (item: SolarEvent, index: number) => {
          Row() {
            Text(SolarTimeEngine.formatTime(item.timeMinutes, this.timeFormat))
              .width(58)
              .textAlign(TextAlign.End)
              .fontSize(13)
              .fontWeight(this.isNext(index) ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.isNext(index)
                ? UiColors.eventColor(item.type)
                : UiColors.subText(this.theme))

            Stack({ alignContent: Alignment.Center }) {
              Column()
                .width(2)
                .height(58)
                .backgroundColor(UiColors.border(this.theme))
              Column()
                .width(this.isNext(index) ? 12 : 10)
                .height(this.isNext(index) ? 12 : 10)
                .borderRadius(6)
                .backgroundColor(UiColors.eventColor(item.type))
                .border({
                  width: this.isNext(index) ? 2 : 0,
                  color: UiColors.background(this.theme)
                })
            }
            .width(28)
            .height(58)

            Row({ space: 8 }) {
              Column({ space: 3 }) {
                Text(item.label)
                  .fontSize(14)
                  .fontWeight(this.isNext(index) ? FontWeight.Bold : FontWeight.Medium)
                  .fontColor(UiColors.text(this.theme))
                Text(`方位 ${SolarTimeEngine.formatAzimuth(item.azimuth)}`)
                  .fontSize(11)
                  .fontColor(UiColors.faintText(this.theme))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              if (this.isNext(index)) {
                Text('下一项')
                  .fontSize(10)
                  .fontColor(UiColors.eventColor(item.type))
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  .borderRadius(8)
                  .backgroundColor(UiColors.eventSoft(item.type, this.theme))
              }
            }
            .layoutWeight(1)
            .height(58)
            .padding({ left: 12, right: 12 })
            .borderRadius(10)
            .backgroundColor(this.isNext(index)
              ? UiColors.eventSoft(item.type, this.theme)
              : UiColors.cardElevated(this.theme))
          }
          .width('100%')
          .margin({ bottom: 2 })
        }, (item: SolarEvent, index: number) => `${item.type}_${item.label}_${index}`)
      }
    }
    .width('100%')
  }
}
