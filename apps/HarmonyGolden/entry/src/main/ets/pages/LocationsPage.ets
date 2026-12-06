/**
 * LocationsPage —— 多地点收藏管理（Tab）
 * 支持内置城市搜索、自定义经纬度、设置当前地点、删除收藏。
 */

import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { SavedLocation, City } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'
import { UiColors } from '../model/UiTheme'
import { AppStore } from '../store/AppStore'
import { CityLibrary } from '../core/CityLibrary'
import { LocationService } from '../service/LocationService'
import { CityPicker } from '../components/CityPicker'

@Component
export struct LocationsContent {
  @StorageProp('theme') theme: string = 'dark'
  @StorageProp('favoritesJson') @Watch('onFavoritesChanged') favoritesJson: string = '[]'
  @StorageProp('currentCityName') currentName: string = AppConst.DEFAULT_CITY_NAME
  @StorageProp('currentCityRegion') currentRegion: string = AppConst.DEFAULT_CITY_REGION
  @StorageProp('currentCityLat') currentLat: number = AppConst.DEFAULT_LAT
  @StorageProp('currentCityLon') currentLon: number = AppConst.DEFAULT_LON
  @StorageProp('currentCityTz') currentTz: number = AppConst.DEFAULT_TZ

  @State favorites: SavedLocation[] = []
  @State showPicker: boolean = false
  @State showCustom: boolean = false
  @State customName: string = ''
  @State customLat: string = ''
  @State customLon: string = ''
  @State locating: boolean = false

  aboutToAppear(): void {
    this.favorites = AppStore.getFavorites()
    const context = getContext(this) as common.UIAbilityContext
    AppStore.init(context).then(() => {
      this.favorites = AppStore.getFavorites()
    }).catch(() => {})
  }

  private onFavoritesChanged(changedPropertyName: string): void {
    this.favorites = AppStore.getFavorites()
  }

  private isCurrent(location: SavedLocation): boolean {
    return Math.abs(location.lat - this.currentLat) < 0.0001 &&
      Math.abs(location.lon - this.currentLon) < 0.0001
  }

  private async setCurrent(location: SavedLocation): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext
    await AppStore.setCurrentLocation(context, location)
    promptAction.showToast({ message: `当前地点：${location.name}`, duration: 2000 })
  }

  private async addCity(city: City): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext
    const ok = await AppStore.addFavorite(context, CityLibrary.toSaved(city))
    promptAction.showToast({
      message: ok ? `已收藏 ${city.name}` : `${city.name} 已在收藏中`,
      duration: 2000
    })
  }

  private async removeLocation(location: SavedLocation): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext
    await AppStore.removeFavorite(context, location.id)
    promptAction.showToast({ message: `已删除 ${location.name}`, duration: 2000 })
  }

  private async locate(): Promise<void> {
    if (this.locating) {
      return
    }
    this.locating = true
    const context = getContext(this) as common.UIAbilityContext
    const result = await LocationService.locate(context)
    if (result.ok && result.location !== null) {
      await AppStore.addFavorite(context, result.location)
      await AppStore.setCurrentLocation(context, result.location)
      promptAction.showToast({ message: result.message, duration: 2500 })
    } else {
      await AppStore.setCurrentLocation(context, LocationService.defaultLocation())
      promptAction.showToast({ message: result.message, duration: 2500 })
    }
    this.locating = false
  }

  private async saveCustom(): Promise<void> {
    const lat = Number.parseFloat(this.customLat)
    const lon = Number.parseFloat(this.customLon)
    if (!Number.isFinite(lat) || !Number.isFinite(lon)) {
      promptAction.showToast({ message: '请输入有效的经纬度数字', duration: 2000 })
      return
    }
    if (Math.abs(lat) > 90 || Math.abs(lon) > 180) {
      promptAction.showToast({ message: '纬度范围 -90~90，经度 -180~180', duration: 2500 })
      return
    }
    const name = this.customName.trim().length > 0 ? this.customName.trim() : '自定义坐标'
    const location: SavedLocation = {
      id: `custom_${Date.now()}`,
      name: name,
      region: '自定义坐标',
      lat: lat,
      lon: lon,
      tzOffsetMin: CityLibrary.estimateTz(lon)
    }
    const context = getContext(this) as common.UIAbilityContext
    await AppStore.addFavorite(context, location)
    await AppStore.setCurrentLocation(context, location)
    this.customName = ''
    this.customLat = ''
    this.customLon = ''
    this.showCustom = false
    promptAction.showToast({ message: `已添加 ${name}`, duration: 2000 })
  }

  @Builder
  FavoriteRow(location: SavedLocation) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(location.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(UiColors.text(this.theme))
        if (this.isCurrent(location)) {
          Text('当前')
            .fontSize(10)
            .fontColor(UiColors.ON_ACCENT)
            .padding({ left: 7, right: 7, top: 2, bottom: 2 })
            .borderRadius(7)
            .backgroundColor(UiColors.ACCENT)
        }
        Blank()
        Text(location.region)
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
      }
      .width('100%')

      Text(`${location.lat.toFixed(4)}, ${location.lon.toFixed(4)} · ` +
        `${LocationService.tzLabel(location.tzOffsetMin)}`)
        .fontSize(11)
        .fontColor(UiColors.subText(this.theme))

      Row({ space: 8 }) {
        Text(this.isCurrent(location) ? '已设为当前' : '设为当前')
          .fontSize(12)
          .fontColor(this.isCurrent(location) ? UiColors.faintText(this.theme) : UiColors.ACCENT)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(10)
          .backgroundColor(UiColors.chipActive(this.theme))
          .onClick(() => {
            if (!this.isCurrent(location)) {
              this.setCurrent(location)
            }
          })
        Text('删除')
          .fontSize(12)
          .fontColor(UiColors.DANGER)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(10)
          .backgroundColor(UiColors.chip(this.theme))
          .onClick(() => {
            this.removeLocation(location)
          })
        Blank()
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .borderRadius(14)
    .backgroundColor(UiColors.card(this.theme))
    .border({
      width: this.isCurrent(location) ? 1.5 : 1,
      color: this.isCurrent(location) ? UiColors.ACCENT : UiColors.border(this.theme)
    })
  }

  build() {
    Stack() {
      Column() {
        Scroll() {
          Column({ space: 12 }) {
            Row() {
              Column({ space: 3 }) {
                Text('拍摄地点')
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(UiColors.text(this.theme))
                Text(`收藏 ${this.favorites.length} 个地点 · 内置 ${CityLibrary.count()} 城市`)
                  .fontSize(11)
                  .fontColor(UiColors.faintText(this.theme))
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Text('添加')
                .fontSize(12)
                .fontColor(UiColors.ACCENT)
                .padding({ left: 12, right: 12, top: 7, bottom: 7 })
                .borderRadius(11)
                .backgroundColor(UiColors.chipActive(this.theme))
                .onClick(() => {
                  this.showPicker = true
                })
            }
            .width('100%')

            // 当前地点
            Column({ space: 8 }) {
              Row({ space: 8 }) {
                Column()
                  .width(10)
                  .height(10)
                  .borderRadius(5)
                  .backgroundColor(UiColors.ACCENT)
                Text('当前地点')
                  .fontSize(11)
                  .fontColor(UiColors.faintText(this.theme))
                Blank()
                Text(this.locating ? '定位中…' : '使用当前位置')
                  .fontSize(11)
                  .fontColor(UiColors.ACCENT)
                  .onClick(() => {
                    this.locate()
                  })
              }
              .width('100%')
              Text(this.currentName)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(UiColors.text(this.theme))
              Text(`${this.currentRegion} · ${this.currentLat.toFixed(4)}, ` +
                `${this.currentLon.toFixed(4)} · ${LocationService.tzLabel(this.currentTz)}`)
                .fontSize(11)
                .fontColor(UiColors.subText(this.theme))
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(14)
            .borderRadius(16)
            .backgroundColor(UiColors.card(this.theme))
            .border({ width: 1.5, color: UiColors.ACCENT })

            Row({ space: 10 }) {
              Text('搜索内置城市')
                .fontSize(13)
                .fontColor(UiColors.ACCENT)
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
                .padding({ top: 10, bottom: 10 })
                .borderRadius(12)
                .backgroundColor(UiColors.card(this.theme))
                .border({ width: 1, color: UiColors.border(this.theme) })
                .onClick(() => {
                  this.showPicker = true
                })
              Text(this.showCustom ? '收起自定义' : '自定义经纬度')
                .fontSize(13)
                .fontColor(UiColors.text(this.theme))
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
                .padding({ top: 10, bottom: 10 })
                .borderRadius(12)
                .backgroundColor(UiColors.card(this.theme))
                .border({ width: 1, color: UiColors.border(this.theme) })
                .onClick(() => {
                  this.showCustom = !this.showCustom
                })
            }
            .width('100%')

            if (this.showCustom) {
              Column({ space: 10 }) {
                Text('添加自定义坐标')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(UiColors.text(this.theme))
                TextInput({ placeholder: '拍摄点名称（可选）', text: this.customName })
                  .height(40)
                  .width('100%')
                  .fontSize(13)
                  .fontColor(UiColors.text(this.theme))
                  .placeholderColor(UiColors.faintText(this.theme))
                  .backgroundColor(UiColors.input(this.theme))
                  .borderRadius(10)
                  .padding({ left: 10, right: 10 })
                  .onChange((value: string) => {
                    this.customName = value
                  })
                Row({ space: 10 }) {
                  TextInput({ placeholder: '纬度，如 39.9042', text: this.customLat })
                    .height(40)
                    .layoutWeight(1)
                    .fontSize(13)
                    .fontColor(UiColors.text(this.theme))
                    .placeholderColor(UiColors.faintText(this.theme))
                    .backgroundColor(UiColors.input(this.theme))
                    .borderRadius(10)
                    .padding({ left: 10, right: 10 })
                    .onChange((value: string) => {
                      this.customLat = value
                    })
                  TextInput({ placeholder: '经度，如 116.4074', text: this.customLon })
                    .height(40)
                    .layoutWeight(1)
                    .fontSize(13)
                    .fontColor(UiColors.text(this.theme))
                    .placeholderColor(UiColors.faintText(this.theme))
                    .backgroundColor(UiColors.input(this.theme))
                    .borderRadius(10)
                    .padding({ left: 10, right: 10 })
                    .onChange((value: string) => {
                      this.customLon = value
                    })
                }
                .width('100%')
                Text('时区按经度自动估算，可能需要手动微调。')
                  .fontSize(10)
                  .fontColor(UiColors.faintText(this.theme))
                Row({ space: 10 }) {
                  Text('保存并设为当前')
                    .fontSize(13)
                    .fontColor(UiColors.ON_ACCENT)
                    .textAlign(TextAlign.Center)
                    .layoutWeight(1)
                    .padding({ top: 10, bottom: 10 })
                    .borderRadius(12)
                    .backgroundColor(UiColors.ACCENT)
                    .onClick(() => {
                      this.saveCustom()
                    })
                  Text('取消')
                    .fontSize(13)
                    .fontColor(UiColors.subText(this.theme))
                    .textAlign(TextAlign.Center)
                    .width(90)
                    .padding({ top: 10, bottom: 10 })
                    .borderRadius(12)
                    .backgroundColor(UiColors.chip(this.theme))
                    .onClick(() => {
                      this.showCustom = false
                    })
                }
                .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')
              .padding(14)
              .borderRadius(14)
              .backgroundColor(UiColors.card(this.theme))
              .border({ width: 1, color: UiColors.border(this.theme) })
            }

            Row() {
              Text('收藏地点')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(UiColors.text(this.theme))
              Blank()
              Text('长按无需，直接删除')
                .fontSize(10)
                .fontColor(UiColors.faintText(this.theme))
            }
            .width('100%')
            .margin({ top: 2 })

            if (this.favorites.length === 0) {
              Column({ space: 6 }) {
                Text('还没有收藏地点')
                  .fontSize(14)
                  .fontColor(UiColors.subText(this.theme))
                Text('从内置城市库添加常用拍摄点')
                  .fontSize(11)
                  .fontColor(UiColors.faintText(this.theme))
              }
              .width('100%')
              .padding(28)
              .borderRadius(14)
              .backgroundColor(UiColors.card(this.theme))
              .border({ width: 1, color: UiColors.border(this.theme) })
            } else {
              ForEach(this.favorites, (location: SavedLocation) => {
                this.FavoriteRow(location)
              }, (location: SavedLocation) => location.id)
            }

            Blank().height(24)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10 })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')

      if (this.showPicker) {
        CityPicker({
          visible: $showPicker,
          theme: this.theme,
          onPick: (city: City) => {
            this.addCity(city)
          },
          onLocate: () => {
            this.showPicker = false
            this.locate()
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}

@Entry
@Component
struct LocationsPage {
  @StorageProp('theme') theme: string = 'dark'

  build() {
    Column() {
      LocationsContent()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
