/**
 * RemindPage —— 拍摄提醒设置（入口在“更多”Tab）
 * 支持开关、提前分钟数、目标事件，并调用 reminderAgentManager 发布本地提醒。
 */

import router from '@ohos.router'
import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { ReminderConfig, SavedLocation, TriggerCandidate } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'
import { UiColors } from '../model/UiTheme'
import { AppStore } from '../store/AppStore'
import { ReminderService } from '../service/ReminderService'
import { SolarTimeEngine } from '../core/SolarTimeEngine'
import { LocationService } from '../service/LocationService'

@Entry
@Component
struct RemindPage {
  @StorageProp('theme') theme: string = 'dark'
  @StorageProp('timeFormat') timeFormat: string = '24h'

  @State enabled: boolean = false
  @State leadMinutes: number = 30
  @State targetEvent: string = AppConst.TARGET_GOLDEN
  @State preview: string = ''
  @State saving: boolean = false
  @State location: SavedLocation = AppStore.getCurrentLocation()

  aboutToAppear(): void {
    const context = getContext(this) as common.UIAbilityContext
    AppStore.init(context).then(() => {
      const config = AppStore.getReminderConfig()
      this.enabled = config.enabled
      this.leadMinutes = config.leadMinutes
      this.targetEvent = config.targetEvent
      this.location = AppStore.getCurrentLocation()
      this.refreshPreview()
    }).catch(() => {
      this.refreshPreview()
    })
    this.refreshPreview()
  }

  private currentConfig(): ReminderConfig {
    const config: ReminderConfig = {
      enabled: this.enabled,
      leadMinutes: this.leadMinutes,
      targetEvent: this.targetEvent
    }
    return config
  }

  private refreshPreview(): void {
    const trigger: TriggerCandidate | null =
      ReminderService.nextTrigger(this.currentConfig(), this.location)
    if (trigger === null) {
      this.preview = '未来两天暂无可提醒的光照时刻（可能为极昼/极夜）'
      return
    }
    const triggerMinute = ((trigger.eventMinutes - this.leadMinutes) % 1440 + 1440) % 1440
    this.preview = `${trigger.label} ${SolarTimeEngine.formatTime(trigger.eventMinutes, this.timeFormat)}` +
      ` 开始 · 将在 ${SolarTimeEngine.formatTime(triggerMinute, this.timeFormat)} 提醒`
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return
    }
    this.saving = true
    const context = getContext(this) as common.UIAbilityContext
    const config = this.currentConfig()
    await AppStore.saveReminderConfig(context, config)
    const result = await ReminderService.schedule(context, config, this.location)
    promptAction.showToast({ message: result.message, duration: 3200 })
    this.saving = false
  }

  private targetLabel(): string {
    return ReminderService.targetLabel(this.targetEvent)
  }

  @Builder
  LeadChip(minutes: number) {
    Text(`${minutes} 分钟`)
      .fontSize(13)
      .fontColor(this.leadMinutes === minutes ? UiColors.ON_ACCENT : UiColors.subText(this.theme))
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(10)
      .backgroundColor(this.leadMinutes === minutes ? UiColors.ACCENT : UiColors.chip(this.theme))
      .margin({ right: 8, bottom: 8 })
      .onClick(() => {
        this.leadMinutes = minutes
        this.refreshPreview()
      })
  }

  @Builder
  TargetChip(label: string, value: string) {
    Text(label)
      .fontSize(13)
      .fontColor(this.targetEvent === value ? UiColors.ON_ACCENT : UiColors.subText(this.theme))
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(10)
      .backgroundColor(this.targetEvent === value ? UiColors.ACCENT : UiColors.chip(this.theme))
      .margin({ right: 8 })
      .onClick(() => {
        this.targetEvent = value
        this.refreshPreview()
      })
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(26)
          .fontColor(UiColors.text(this.theme))
          .width(36)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back()
          })
        Column({ space: 2 }) {
          Text('拍摄提醒')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text('黄金时刻开始前，本地提醒您准备出发')
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 16 })

      Scroll() {
        Column({ space: 14 }) {
          // 开关
          Column({ space: 12 }) {
            Row() {
              Column({ space: 3 }) {
                Text('开启提醒')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(UiColors.text(this.theme))
                Text('仅发布一条最近时刻的本地提醒')
                  .fontSize(11)
                  .fontColor(UiColors.faintText(this.theme))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.enabled })
                .selectedColor(UiColors.ACCENT)
                .onChange((isOn: boolean) => {
                  this.enabled = isOn
                  this.refreshPreview()
                })
            }
            .width('100%')

            Divider().color(UiColors.border(this.theme))

            Row() {
              Text('地点')
                .fontSize(13)
                .fontColor(UiColors.subText(this.theme))
              Blank()
              Text(`${this.location.name} · ${LocationService.tzLabel(this.location.tzOffsetMin)}`)
                .fontSize(12)
                .fontColor(UiColors.text(this.theme))
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(14)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          // 提前时间
          Column({ space: 10 }) {
            Text('提前提醒时间')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(UiColors.text(this.theme))
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(AppConst.LEAD_OPTIONS, (minutes: number) => {
                this.LeadChip(minutes)
              }, (minutes: number) => `${minutes}`)
            }
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(14)
          .borderRadius(14)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          // 目标事件
          Column({ space: 10 }) {
            Text('目标事件')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(UiColors.text(this.theme))
            Flex({ wrap: FlexWrap.Wrap }) {
              this.TargetChip('黄金时刻', AppConst.TARGET_GOLDEN)
              this.TargetChip('日出', AppConst.TARGET_SUNRISE)
              this.TargetChip('日落', AppConst.TARGET_SUNSET)
            }
            .width('100%')
            Text(`当前选择：${this.targetLabel()}，提前 ${this.leadMinutes} 分钟`)
              .fontSize(11)
              .fontColor(UiColors.faintText(this.theme))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(14)
          .borderRadius(14)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          // 下次提醒预览
          Column({ space: 8 }) {
            Row({ space: 8 }) {
              Column()
                .width(8)
                .height(8)
                .borderRadius(4)
                .backgroundColor(UiColors.GOLD)
              Text('下次提醒')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(UiColors.text(this.theme))
              Blank()
              Text(this.enabled ? '已开启' : '未开启')
                .fontSize(11)
                .fontColor(this.enabled ? UiColors.SUCCESS : UiColors.faintText(this.theme))
            }
            .width('100%')
            Text(this.preview)
              .fontSize(12)
              .lineHeight(19)
              .fontColor(UiColors.subText(this.theme))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(14)
          .borderRadius(14)
          .backgroundColor(UiColors.cardElevated(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          Button(this.saving ? '正在设置…' : '保存并发布提醒')
            .width('100%')
            .height(46)
            .fontSize(15)
            .fontColor(UiColors.ON_ACCENT)
            .backgroundColor(UiColors.ACCENT)
            .borderRadius(23)
            .enabled(!this.saving)
            .onClick(() => {
              this.save()
            })

          Column({ space: 6 }) {
            Text('说明')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(UiColors.text(this.theme))
            Text('提醒由系统提醒代理在后台触发，需要允许本应用发布提醒。' +
              '若系统限制了后台运行或通知权限，提醒可能无法送达。')
              .fontSize(11)
              .lineHeight(18)
              .fontColor(UiColors.faintText(this.theme))
            Text('所有计算均在本机完成，地点信息不会上传。')
              .fontSize(11)
              .lineHeight(18)
              .fontColor(UiColors.faintText(this.theme))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(14)
          .borderRadius(14)
          .backgroundColor(UiColors.cardElevated(this.theme))

          Blank().height(24)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 6 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
