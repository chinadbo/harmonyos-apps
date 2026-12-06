/**
 * Index —— 主容器（5 Tab）+ 今日光照时刻表
 *   今日 / 预报 / 轨迹 / 地点 / 更多
 * “更多”内含 拍摄提醒 与 光照知识 两个入口（router 跳转）。
 */

import router from '@ohos.router'
import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { AppStore } from '../store/AppStore'
import { LocationService } from '../service/LocationService'
import { ReminderService } from '../service/ReminderService'
import { CityLibrary } from '../core/CityLibrary'
import { SolarTimeEngine } from '../core/SolarTimeEngine'
import { SolarCalculator } from '../core/SolarCalculator'
import { SolarDay, LightMomentStatus, City, SavedLocation, SunPosition } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'
import { UiColors } from '../model/UiTheme'
import { DayTimeline } from '../components/DayTimeline'
import { CityPicker } from '../components/CityPicker'
import { ForecastContent } from './ForecastPage'
import { SunPathContent } from './SunPathPage'
import { LocationsContent } from './LocationsPage'

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @StorageProp('theme') theme: string = 'dark'
  @StorageProp('timeFormat') timeFormat: string = '24h'
  @StorageProp('reminderEnabled') reminderEnabled: boolean = false
  @StorageProp('reminderLead') reminderLead: number = 30
  @StorageProp('reminderTarget') reminderTarget: string = AppConst.TARGET_GOLDEN
  @StorageProp('currentCityName') cityName: string = AppConst.DEFAULT_CITY_NAME
  @StorageProp('currentCityRegion') cityRegion: string = AppConst.DEFAULT_CITY_REGION
  @StorageProp('currentCityLat') @Watch('onGeoChanged') lat: number = AppConst.DEFAULT_LAT
  @StorageProp('currentCityLon') @Watch('onGeoChanged') lon: number = AppConst.DEFAULT_LON
  @StorageProp('currentCityTz') @Watch('onGeoChanged') tzOffsetMin: number = AppConst.DEFAULT_TZ

  @State day: SolarDay = SolarTimeEngine.emptyDay('')
  @State tomorrow: SolarDay = SolarTimeEngine.emptyDay('')
  @State status: LightMomentStatus = {
    state: 'none',
    title: '计算中',
    detail: '',
    remainMinutes: 0,
    startMinutes: null,
    endMinutes: null,
    isTomorrow: false,
    accent: 'muted'
  }
  @State nowMinutes: number = 0
  @State sunPosition: SunPosition = { azimuth: 0, altitude: 0 }
  @State dateLabel: string = ''
  @State showPicker: boolean = false
  @State locating: boolean = false

  private tabsController: TabsController = new TabsController()
  private timerId: number = -1

  aboutToAppear(): void {
    const context = getContext(this) as common.UIAbilityContext
    AppStore.init(context).then(() => {
      this.recompute()
    }).catch(() => {
      this.recompute()
    })
    this.recompute()
    this.startTimer()
  }

  onPageShow(): void {
    this.recompute()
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
      this.refreshNow()
    }, 30000)
  }

  private refreshNow(): void {
    const now = new Date()
    if (this.day.date !== SolarTimeEngine.dateKey(now)) {
      this.recompute()
      return
    }
    const nowMinute = now.getHours() * 60 + now.getMinutes()
    this.nowMinutes = nowMinute
    this.status = SolarTimeEngine.lightStatus(this.day, this.tomorrow, nowMinute, this.timeFormat)
    this.sunPosition = SolarCalculator.getSunPosition(now, this.lat, this.lon)
  }

  private recompute(): void {
    const now = new Date()
    const today = SolarTimeEngine.buildDay(now, this.lat, this.lon, this.tzOffsetMin)
    const tomorrow = SolarTimeEngine.buildDay(SolarTimeEngine.addDays(now, 1),
      this.lat, this.lon, this.tzOffsetMin)
    const nowMinute = now.getHours() * 60 + now.getMinutes()
    this.day = today
    this.tomorrow = tomorrow
    this.nowMinutes = nowMinute
    this.status = SolarTimeEngine.lightStatus(today, tomorrow, nowMinute, this.timeFormat)
    this.sunPosition = SolarCalculator.getSunPosition(now, this.lat, this.lon)
    this.dateLabel = `${SolarTimeEngine.weekdayLabel(now)} ${SolarTimeEngine.monthDayLabel(now)}`
  }

  private onGeoChanged(changedPropertyName: string): void {
    this.recompute()
  }

  private openTab(index: number): void {
    this.currentIndex = index
    this.tabsController.changeIndex(index)
  }

  private async pickCity(city: City): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext
    const saved: SavedLocation = CityLibrary.toSaved(city)
    await AppStore.setCurrentLocation(context, saved)
    promptAction.showToast({ message: `已切换到 ${city.name}`, duration: 2000 })
  }

  private async useCurrentLocation(): Promise<void> {
    if (this.locating) {
      return
    }
    this.locating = true
    const context = getContext(this) as common.UIAbilityContext
    const result = await LocationService.locate(context)
    if (result.ok && result.location !== null) {
      await AppStore.setCurrentLocation(context, result.location)
      promptAction.showToast({ message: result.message, duration: 2500 })
    } else {
      await AppStore.setCurrentLocation(context, LocationService.defaultLocation())
      promptAction.showToast({ message: result.message, duration: 2500 })
    }
    this.locating = false
  }

  private isActive(): boolean {
    return this.status.state === 'golden-active' || this.status.state === 'blue-active'
  }

  private heroBg(): string {
    if (this.status.accent === 'golden') {
      return '#F4B544'
    }
    if (this.status.accent === 'blue') {
      return '#3F60B8'
    }
    return UiColors.cardElevated(this.theme)
  }

  private heroText(): string {
    if (this.status.accent === 'golden') {
      return '#2A1C05'
    }
    if (this.status.accent === 'blue') {
      return '#FFFFFF'
    }
    return UiColors.text(this.theme)
  }

  private heroSub(): string {
    if (this.status.accent === 'golden') {
      return '#6B4A0E'
    }
    if (this.status.accent === 'blue') {
      return 'rgba(255,255,255,0.80)'
    }
    return UiColors.subText(this.theme)
  }

  private heroBigText(): string {
    if (this.status.state === 'none') {
      return '—'
    }
    return SolarTimeEngine.formatCountdown(this.status.remainMinutes)
  }

  private heroCaption(): string {
    if (this.status.state === 'none') {
      return '高纬度地区今日太阳未进入黄金区间'
    }
    const prefix = this.isActive() ? '后结束' : '后开始'
    return `${prefix} · ${this.status.detail}`
  }

  private reminderSummary(): string {
    if (!this.reminderEnabled) {
      return '未开启'
    }
    return `${ReminderService.targetLabel(this.reminderTarget)}前 ${this.reminderLead} 分钟`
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

  private tabColor(index: number): string {
    if (this.currentIndex === index) {
      return UiColors.ACCENT
    }
    return UiColors.faintText(this.theme)
  }

  @Builder
  TabItem(index: number, label: string) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(13)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tabColor(index))
      Row()
        .width(16)
        .height(3)
        .borderRadius(2)
        .backgroundColor(this.currentIndex === index ? UiColors.ACCENT : UiColors.transparent())
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  LocationBar() {
    Row({ space: 10 }) {
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(this.cityName)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text('切换')
            .fontSize(11)
            .fontColor(UiColors.ACCENT)
            .padding({ left: 9, right: 9, top: 3, bottom: 3 })
            .borderRadius(9)
            .backgroundColor(UiColors.chipActive(this.theme))
            .onClick(() => {
              this.showPicker = true
            })
        }
        Text(`${this.cityRegion} · ${LocationService.tzLabel(this.tzOffsetMin)} · ${this.dateLabel}`)
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(this.locating ? '定位中' : '定位')
        .fontSize(12)
        .fontColor(this.locating ? UiColors.faintText(this.theme) : UiColors.ACCENT)
        .padding({ left: 12, right: 12, top: 7, bottom: 7 })
        .borderRadius(12)
        .backgroundColor(UiColors.chip(this.theme))
        .onClick(() => {
          this.useCurrentLocation()
        })
    }
    .width('100%')
  }

  @Builder
  HeroCard() {
    Column({ space: 8 }) {
      Row() {
        Text(this.status.title)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.heroSub())
        Blank()
        Text(this.isActive() ? '进行中' : (this.status.isTomorrow ? '明天' : '倒计时'))
          .fontSize(10)
          .fontColor(this.heroText())
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
          .backgroundColor(this.status.accent === 'golden'
            ? '#33FFFFFF'
            : 'rgba(255,255,255,0.16)')
      }
      .width('100%')

      Row({ space: 6 }) {
        Text(this.heroBigText())
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.heroText())
        if (this.status.state !== 'none') {
          Text(this.isActive() ? '后结束' : '后开始')
            .fontSize(13)
            .fontColor(this.heroSub())
            .margin({ bottom: 6 })
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)

      Text(this.heroCaption())
        .fontSize(12)
        .fontColor(this.heroSub())
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Row({ space: 14 }) {
        Text(`日出 ${SolarTimeEngine.formatTime(this.day.sunrise, this.timeFormat)}`)
          .fontSize(11)
          .fontColor(this.heroSub())
        Text(`日落 ${SolarTimeEngine.formatTime(this.day.sunset, this.timeFormat)}`)
          .fontSize(11)
          .fontColor(this.heroSub())
        Text(`正午 ${Math.round(this.day.noonAltitude)}°`)
          .fontSize(11)
          .fontColor(this.heroSub())
      }
      .width('100%')
      .margin({ top: 2 })
    }
    .width('100%')
    .padding(16)
    .borderRadius(18)
    .backgroundColor(this.heroBg())
  }

  @Builder
  SunNowBar() {
    Row({ space: 10 }) {
      Column()
        .width(10)
        .height(10)
        .borderRadius(5)
        .backgroundColor(this.sunPosition.altitude > 0 ? UiColors.SUN : UiColors.faintText(this.theme))
      Column({ space: 3 }) {
        Text('当前太阳')
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
        Text(`方位 ${SolarTimeEngine.formatAzimuth(this.sunPosition.azimuth)} · ` +
          `高度 ${Math.round(this.sunPosition.altitude)}° · ` +
          `${SolarTimeEngine.altitudeBandLabel(this.sunPosition.altitude)}`)
          .fontSize(13)
          .fontColor(UiColors.text(this.theme))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('轨迹')
        .fontSize(12)
        .fontColor(UiColors.ACCENT)
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .borderRadius(10)
        .backgroundColor(UiColors.chipActive(this.theme))
        .onClick(() => {
          this.openTab(2)
        })
    }
    .width('100%')
    .padding(12)
    .borderRadius(12)
    .backgroundColor(UiColors.card(this.theme))
    .border({ width: 1, color: UiColors.border(this.theme) })
  }

  @Builder
  StatCard(label: string, value: string, accent: string) {
    Column({ space: 6 }) {
      Text(label)
        .fontSize(11)
        .fontColor(UiColors.faintText(this.theme))
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(accent)
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)
    .padding(12)
    .borderRadius(12)
    .backgroundColor(UiColors.card(this.theme))
    .border({ width: 1, color: UiColors.border(this.theme) })
  }

  @Builder
  SummaryGrid() {
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        this.StatCard('日出', SolarTimeEngine.formatTime(this.day.sunrise, this.timeFormat),
          UiColors.ORANGE)
        this.StatCard('日落', SolarTimeEngine.formatTime(this.day.sunset, this.timeFormat),
          UiColors.RED)
      }
      .width('100%')
      Row({ space: 10 }) {
        this.StatCard('昼长', SolarTimeEngine.formatDuration(this.day.dayLengthMinutes),
          UiColors.text(this.theme))
        this.StatCard('正午高度', `${Math.round(this.day.noonAltitude)}°`, UiColors.SUN)
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  WindowChip(title: string, start: number | null, end: number | null, color: string) {
    Column({ space: 5 }) {
      Row({ space: 6 }) {
        Column()
          .width(6)
          .height(6)
          .borderRadius(3)
          .backgroundColor(color)
        Text(title)
          .fontSize(11)
          .fontColor(UiColors.subText(this.theme))
      }
      Text(SolarTimeEngine.formatRange(start, end, this.timeFormat))
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(UiColors.text(this.theme))
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)
    .padding(10)
    .borderRadius(12)
    .backgroundColor(UiColors.cardElevated(this.theme))
    .border({ width: 1, color: UiColors.border(this.theme) })
  }

  @Builder
  GoldenWindows() {
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        this.WindowChip('晨光黄金', this.day.goldenMorningStart, this.day.goldenMorningEnd,
          UiColors.GOLD)
        this.WindowChip('暮光黄金', this.day.goldenEveningStart, this.day.goldenEveningEnd,
          UiColors.RED)
      }
      .width('100%')
      Row({ space: 10 }) {
        this.WindowChip('晨光蓝调', this.blueMorningStart(), this.blueMorningEnd(), UiColors.BLUE)
        this.WindowChip('暮光蓝调', this.blueEveningStart(), this.blueEveningEnd(),
          UiColors.TWILIGHT)
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  SectionHeader(title: string, action: string) {
    Row() {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(UiColors.text(this.theme))
      Blank()
      if (action.length > 0) {
        Text(action)
          .fontSize(12)
          .fontColor(UiColors.ACCENT)
          .onClick(() => {
            this.openTab(1)
          })
      }
    }
    .width('100%')
  }

  @Builder
  TodayContent() {
    Scroll() {
      Column({ space: 14 }) {
        this.LocationBar()
        this.HeroCard()
        this.SunNowBar()
        this.SummaryGrid()
        this.GoldenWindows()
        this.SectionHeader('今日光照时刻表', '7 日预报 ›')
        Column() {
          DayTimeline({
            day: this.day,
            nowMinutes: this.nowMinutes,
            timeFormat: this.timeFormat,
            theme: this.theme
          })
        }
        .width('100%')
        .padding(10)
        .borderRadius(14)
        .backgroundColor(UiColors.card(this.theme))
        .border({ width: 1, color: UiColors.border(this.theme) })

        Text('时间按所选地点当地标准时计算，典型精度约 ±1 分钟；高纬度地区可能出现极昼/极夜。')
          .fontSize(10)
          .lineHeight(16)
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

  @Builder
  SettingChip(label: string, active: boolean, isTime: boolean) {
    Text(label)
      .fontSize(12)
      .fontColor(active ? UiColors.ACCENT : UiColors.subText(this.theme))
      .padding({ left: 14, right: 14, top: 7, bottom: 7 })
      .borderRadius(10)
      .backgroundColor(active ? UiColors.chipActive(this.theme) : UiColors.chip(this.theme))
      .margin({ right: 8 })
      .onClick(() => {
        const context = getContext(this) as common.UIAbilityContext
        if (isTime) {
          AppStore.setTimeFormat(context, label === '12 小时' ? AppConst.TIME_FORMAT_12 :
            AppConst.TIME_FORMAT_24)
        } else {
          AppStore.setTheme(context, label === '浅色' ? 'light' : 'dark')
        }
      })
  }

  @Builder
  MoreContent() {
    Scroll() {
      Column({ space: 14 }) {
        Text('更多')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(UiColors.text(this.theme))
          .width('100%')

        Column({ space: 10 }) {
          Row() {
            Text('时间制')
              .fontSize(13)
              .fontColor(UiColors.text(this.theme))
            Blank()
            Row() {
              this.SettingChip('24 小时', this.timeFormat === AppConst.TIME_FORMAT_24, true)
              this.SettingChip('12 小时', this.timeFormat === AppConst.TIME_FORMAT_12, true)
            }
          }
          .width('100%')
          Divider().color(UiColors.border(this.theme))
          Row() {
            Text('主题')
              .fontSize(13)
              .fontColor(UiColors.text(this.theme))
            Blank()
            Row() {
              this.SettingChip('深色', this.theme === 'dark', false)
              this.SettingChip('浅色', this.theme === 'light', false)
            }
          }
          .width('100%')
        }
        .width('100%')
        .padding(14)
        .borderRadius(14)
        .backgroundColor(UiColors.card(this.theme))
        .border({ width: 1, color: UiColors.border(this.theme) })

        Column() {
          Row({ space: 12 }) {
            Column()
              .width(6)
              .height(40)
              .borderRadius(3)
              .backgroundColor(UiColors.GOLD)
            Column({ space: 3 }) {
              Text('拍摄提醒')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(UiColors.text(this.theme))
              Text(this.reminderSummary())
                .fontSize(11)
                .fontColor(UiColors.faintText(this.theme))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('›')
              .fontSize(20)
              .fontColor(UiColors.faintText(this.theme))
          }
          .width('100%')
          .padding(14)
          .onClick(() => {
            router.pushUrl({ url: 'pages/RemindPage' }).catch(() => {
              promptAction.showToast({ message: '页面打开失败' })
            })
          })

          Divider().color(UiColors.border(this.theme)).margin({ left: 18, right: 18 })

          Row({ space: 12 }) {
            Column()
              .width(6)
              .height(40)
              .borderRadius(3)
              .backgroundColor(UiColors.BLUE)
            Column({ space: 3 }) {
              Text('光照知识')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(UiColors.text(this.theme))
              Text('黄金时刻、蓝调时刻、蒙影与构图方位')
                .fontSize(11)
                .fontColor(UiColors.faintText(this.theme))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('›')
              .fontSize(20)
              .fontColor(UiColors.faintText(this.theme))
          }
          .width('100%')
          .padding(14)
          .onClick(() => {
            router.pushUrl({ url: 'pages/KnowledgePage' }).catch(() => {
              promptAction.showToast({ message: '页面打开失败' })
            })
          })
        }
        .width('100%')
        .borderRadius(14)
        .backgroundColor(UiColors.card(this.theme))
        .border({ width: 1, color: UiColors.border(this.theme) })

        Column({ space: 8 }) {
          Text('关于 HarmonyGolden')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text('纯本地离线太阳位置计算，无需联网。内置城市库 ' +
            `${CityLibrary.count()} 座城市，支持自定义经纬度。`)
            .fontSize(12)
            .lineHeight(19)
            .fontColor(UiColors.subText(this.theme))
          Text('位置与收藏仅保存在本机，不会上传。')
            .fontSize(12)
            .lineHeight(19)
            .fontColor(UiColors.faintText(this.theme))
          Text('v1.0.0')
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding(14)
        .borderRadius(14)
        .backgroundColor(UiColors.card(this.theme))
        .border({ width: 1, color: UiColors.border(this.theme) })

        Blank().height(24)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  build() {
    Stack() {
      Column() {
        Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
          TabContent() {
            this.TodayContent()
          }
          .tabBar(this.TabItem(0, '今日'))

          TabContent() {
            ForecastContent()
          }
          .tabBar(this.TabItem(1, '预报'))

          TabContent() {
            SunPathContent()
          }
          .tabBar(this.TabItem(2, '轨迹'))

          TabContent() {
            LocationsContent()
          }
          .tabBar(this.TabItem(3, '地点'))

          TabContent() {
            this.MoreContent()
          }
          .tabBar(this.TabItem(4, '更多'))
        }
        .scrollable(false)
        .barMode(BarMode.Fixed)
        .barHeight(58)
        .barBackgroundColor(UiColors.card(this.theme))
        .width('100%')
        .height('100%')
        .onChange((index: number) => {
          this.currentIndex = index
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(UiColors.background(this.theme))

      if (this.showPicker) {
        CityPicker({
          visible: $showPicker,
          theme: this.theme,
          onPick: (city: City) => {
            this.pickCity(city)
          },
          onLocate: () => {
            this.showPicker = false
            this.useCurrentLocation()
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
