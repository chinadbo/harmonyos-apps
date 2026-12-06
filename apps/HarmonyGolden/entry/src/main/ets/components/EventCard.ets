/**
 * EventCard —— 单个光照时刻卡片
 */

import { SolarEvent } from '../model/SolarTypes'
import { UiColors } from '../model/UiTheme'
import { SolarTimeEngine } from '../core/SolarTimeEngine'

@Component
export struct EventCard {
  @Prop event: SolarEvent = { type: 'golden', label: '黄金时刻', timeMinutes: null, azimuth: 0 }
  @Prop timeFormat: string = '24h'
  @Prop theme: string = 'dark'
  @Prop highlighted: boolean = false

  private kindLabel(): string {
    if (this.event.type === 'golden') {
      return '黄金时刻'
    }
    if (this.event.type === 'blue') {
      return '蓝调时刻'
    }
    if (this.event.type === 'sunrise') {
      return '日出'
    }
    if (this.event.type === 'sunset') {
      return '日落'
    }
    if (this.event.type === 'noon') {
      return '太阳正午'
    }
    return '光照时刻'
  }

  build() {
    Row({ space: 12 }) {
      Column()
        .width(4)
        .height(40)
        .borderRadius(2)
        .backgroundColor(UiColors.eventColor(this.event.type))

      Column({ space: 4 }) {
        Text(this.event.label)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(UiColors.text(this.theme))
        Text(`${this.kindLabel()} · 方位 ${SolarTimeEngine.formatAzimuth(this.event.azimuth)}`)
          .fontSize(11)
          .fontColor(UiColors.subText(this.theme))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(SolarTimeEngine.formatTime(this.event.timeMinutes, this.timeFormat))
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.highlighted
          ? UiColors.eventColor(this.event.type)
          : UiColors.text(this.theme))
    }
    .width('100%')
    .padding({ left: 12, right: 14, top: 12, bottom: 12 })
    .borderRadius(12)
    .backgroundColor(UiColors.eventSoft(this.event.type, this.theme))
    .border({
      width: this.highlighted ? 1.5 : 0,
      color: UiColors.eventColor(this.event.type)
    })
  }
}
