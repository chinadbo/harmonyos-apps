/**
 * CityPicker —— 城市搜索选择弹层（底部抽屉）
 */

import { City } from '../model/SolarTypes'
import { CityLibrary } from '../core/CityLibrary'
import { UiColors } from '../model/UiTheme'

@Component
export struct CityPicker {
  @Link visible: boolean
  @Prop theme: string = 'dark'
  @State keyword: string = ''
  onPick: (city: City) => void = (city: City) => {}
  onLocate: () => void = () => {}

  private filteredCities(): City[] {
    return CityLibrary.search(this.keyword)
  }

  build() {
    Column() {
      Blank()
        .width('100%')
        .layoutWeight(1)
        .onClick(() => {
          this.visible = false
        })

      Column() {
        Row() {
          Column({ space: 4 }) {
            Text('选择城市')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(UiColors.text(this.theme))
            Text(`内置 ${CityLibrary.count()} 个城市 · 离线可用`)
              .fontSize(11)
              .fontColor(UiColors.faintText(this.theme))
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Text('关闭')
            .fontSize(13)
            .fontColor(UiColors.subText(this.theme))
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(10)
            .backgroundColor(UiColors.chip(this.theme))
            .onClick(() => {
              this.visible = false
            })
        }
        .width('100%')
        .margin({ bottom: 12 })

        TextInput({ placeholder: '搜索城市 / 地区', text: this.keyword })
          .height(42)
          .width('100%')
          .fontSize(14)
          .fontColor(UiColors.text(this.theme))
          .placeholderColor(UiColors.faintText(this.theme))
          .backgroundColor(UiColors.input(this.theme))
          .borderRadius(12)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.keyword = value
          })

        Row() {
          Button('使用当前位置')
            .height(38)
            .fontSize(13)
            .fontColor(UiColors.ACCENT)
            .backgroundColor(UiColors.chip(this.theme))
            .borderRadius(19)
            .onClick(() => {
              this.onLocate()
            })
          Blank()
          Text(`共 ${this.filteredCities().length} 个结果`)
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .width('100%')
        .margin({ top: 10, bottom: 8 })

        List({ space: 6 }) {
          ForEach(this.filteredCities(), (city: City) => {
            ListItem() {
              Row() {
                Column({ space: 3 }) {
                  Text(city.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(UiColors.text(this.theme))
                  Text(city.region)
                    .fontSize(11)
                    .fontColor(UiColors.faintText(this.theme))
                }
                .alignItems(HorizontalAlign.Start)

                Blank()

                Column({ space: 3 }) {
                  Text(`${city.lat.toFixed(2)}, ${city.lon.toFixed(2)}`)
                    .fontSize(11)
                    .fontColor(UiColors.subText(this.theme))
                  Text(`UTC${city.tzOffsetMin >= 0 ? '+' : '-'}${this.tzText(city.tzOffsetMin)}`)
                    .fontSize(10)
                    .fontColor(UiColors.faintText(this.theme))
                }
                .alignItems(HorizontalAlign.End)
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .borderRadius(12)
              .backgroundColor(UiColors.cardElevated(this.theme))
              .onClick(() => {
                this.onPick(city)
                this.visible = false
              })
            }
          }, (city: City) => city.id)
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('78%')
      .padding({ left: 18, right: 18, top: 16, bottom: 18 })
      .backgroundColor(UiColors.card(this.theme))
      .borderRadius({ topLeft: 22, topRight: 22 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#66000000')
  }

  private tzText(tz: number): string {
    const abs = Math.abs(tz)
    const h = Math.floor(abs / 60)
    const m = abs % 60
    const hh = h < 10 ? `0${h}` : `${h}`
    const mm = m < 10 ? `0${m}` : `${m}`
    return `${hh}:${mm}`
  }
}
