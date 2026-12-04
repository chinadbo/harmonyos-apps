/**
 * 设置 Tab
 * 角度/弧度、网格密度、曲线粗细、显示开关、主题、数据管理。
 */

import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { FunctionItem } from '../model/FunctionItem'
import { UiColors } from '../model/UiTheme'
import { FunctionStore } from '../store/FunctionStore'
import { PrefsStore } from '../store/PrefsStore'

@Component
export struct SettingsTab {
  @StorageLink('angleMode') angleMode: string = 'rad'
  @StorageLink('gridDensity') gridDensity: number = 1
  @StorageLink('lineWidth') lineWidth: number = 2
  @StorageLink('showGrid') showGrid: boolean = true
  @StorageLink('showAxes') showAxes: boolean = true
  @StorageLink('showLabels') showLabels: boolean = true
  @StorageLink('theme') theme: string = 'dark'
  @StorageLink('functionList') functions: FunctionItem[] = []

  private async persistString(key: string, value: string): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await PrefsStore.saveString(context, key, value)
    } catch (error) {
      promptAction.showToast({ message: '保存设置失败：' + key })
    }
  }

  private async persistNumber(key: string, value: number): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await PrefsStore.saveNumber(context, key, value)
    } catch (error) {
      promptAction.showToast({ message: '保存设置失败：' + key })
    }
  }

  private async persistBoolean(key: string, value: boolean): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await PrefsStore.saveBoolean(context, key, value)
    } catch (error) {
      promptAction.showToast({ message: '保存设置失败：' + key })
    }
  }

  private setAngleMode(value: string): void {
    this.angleMode = value
    this.persistString('angleMode', value)
  }

  private setTheme(value: string): void {
    this.theme = value
    this.persistString('theme', value)
  }

  private confirmClearFunctions(): void {
    AlertDialog.show({
      title: '清空全部函数',
      message: '将删除所有直角坐标、极坐标与参数方程函数，且不可恢复。确定继续吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '清空',
        fontColor: UiColors.DANGER,
        action: () => {
          this.clearFunctions()
        }
      }
    })
  }

  private async clearFunctions(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await FunctionStore.clearAll(context)
      promptAction.showToast({ message: '已清空全部函数' })
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '清空失败：' + err.message })
    }
  }

  private confirmResetSettings(): void {
    AlertDialog.show({
      title: '恢复默认设置',
      message: '将角度单位、网格、曲线粗细、显示开关与主题恢复为默认值，函数列表不受影响。',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '恢复',
        fontColor: UiColors.ACCENT,
        action: () => {
          this.resetSettings()
        }
      }
    })
  }

  private async resetSettings(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await PrefsStore.resetSettings(context)
      promptAction.showToast({ message: '已恢复默认设置' })
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '恢复失败：' + err.message })
    }
  }

  @Builder
  sectionCard(title: string) {
    Text(title)
      .fontSize(12)
      .fontWeight(FontWeight.Bold)
      .fontColor(UiColors.subText(this.theme))
      .width('100%')
      .textAlign(TextAlign.Start)
      .padding({ left: 4, top: 4, bottom: 2 })
  }

  @Builder
  segmentButton(label: string, value: string, current: string, onPick: (next: string) => void) {
    Text(label)
      .fontSize(12)
      .fontColor(current === value ? UiColors.ON_ACCENT : UiColors.subText(this.theme))
      .padding({ left: 15, right: 15, top: 7, bottom: 7 })
      .borderRadius(14)
      .backgroundColor(current === value ? UiColors.ACCENT : UiColors.chip(this.theme))
      .onClick(() => {
        onPick(value)
      })
  }

  @Builder
  switchRow(label: string, description: string, isOn: boolean, onToggle: (next: boolean) => void) {
    Row({ space: 10 }) {
      Column({ space: 2 }) {
        Text(label)
          .fontSize(13)
          .fontColor(UiColors.text(this.theme))
          .width('100%')
          .textAlign(TextAlign.Start)
        Text(description)
          .fontSize(10)
          .fontColor(UiColors.faintText(this.theme))
          .width('100%')
          .textAlign(TextAlign.Start)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor(UiColors.ACCENT)
        .onChange((next: boolean) => {
          onToggle(next)
        })
    }
    .width('100%')
  }

  build() {
    Column() {
      Column({ space: 3 }) {
        Text('设置')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(UiColors.text(this.theme))
        Text('所有设置自动保存在本机')
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      Scroll() {
        Column({ space: 8 }) {
          this.sectionCard('计算')
          Column({ space: 12 }) {
            Row({ space: 10 }) {
              Column({ space: 2 }) {
                Text('角度单位')
                  .fontSize(13)
                  .fontColor(UiColors.text(this.theme))
                Text('影响 sin/cos/tan 与反三角函数的输入输出')
                  .fontSize(10)
                  .fontColor(UiColors.faintText(this.theme))
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Row({ space: 6 }) {
                this.segmentButton('弧度 rad', 'rad', this.angleMode, (next: string) => {
                  this.setAngleMode(next)
                })
                this.segmentButton('角度 deg', 'deg', this.angleMode, (next: string) => {
                  this.setAngleMode(next)
                })
              }
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(16)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          this.sectionCard('绘图')
          Column({ space: 14 }) {
            this.switchRow('显示网格', '自适应主/次网格线', this.showGrid, (next: boolean) => {
              this.showGrid = next
              this.persistBoolean('showGrid', next)
            })
            Divider().color(UiColors.border(this.theme))
            this.switchRow('显示坐标轴', '绘制 x 轴与 y 轴', this.showAxes, (next: boolean) => {
              this.showAxes = next
              this.persistBoolean('showAxes', next)
            })
            Divider().color(UiColors.border(this.theme))
            this.switchRow('显示刻度标签', '在坐标轴旁标注数值', this.showLabels, (next: boolean) => {
              this.showLabels = next
              this.persistBoolean('showLabels', next)
            })
            Divider().color(UiColors.border(this.theme))

            Column({ space: 4 }) {
              Row() {
                Text('网格密度')
                  .fontSize(13)
                  .fontColor(UiColors.text(this.theme))
                  .layoutWeight(1)
                  .textAlign(TextAlign.Start)
                Text(this.gridDensity.toFixed(1) + '×')
                  .fontSize(12)
                  .fontColor(UiColors.ACCENT)
              }
              .width('100%')
              Slider({
                value: this.gridDensity,
                min: 0.6,
                max: 1.8,
                step: 0.2,
                style: SliderStyle.OutSet
              })
                .selectedColor(UiColors.ACCENT)
                .trackColor(UiColors.chip(this.theme))
                .blockColor(UiColors.ACCENT)
                .onChange((value: number, mode: SliderChangeMode) => {
                  this.gridDensity = value
                  if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                    this.persistNumber('gridDensity', value)
                  }
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            Column({ space: 4 }) {
              Row() {
                Text('曲线粗细')
                  .fontSize(13)
                  .fontColor(UiColors.text(this.theme))
                  .layoutWeight(1)
                  .textAlign(TextAlign.Start)
                Text(this.lineWidth.toFixed(1) + ' vp')
                  .fontSize(12)
                  .fontColor(UiColors.ACCENT)
              }
              .width('100%')
              Slider({
                value: this.lineWidth,
                min: 1,
                max: 6,
                step: 0.5,
                style: SliderStyle.OutSet
              })
                .selectedColor(UiColors.ACCENT)
                .trackColor(UiColors.chip(this.theme))
                .blockColor(UiColors.ACCENT)
                .onChange((value: number, mode: SliderChangeMode) => {
                  this.lineWidth = value
                  if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                    this.persistNumber('lineWidth', value)
                  }
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(14)
          .borderRadius(16)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          this.sectionCard('外观')
          Column({ space: 12 }) {
            Row({ space: 10 }) {
              Text('主题')
                .fontSize(13)
                .fontColor(UiColors.text(this.theme))
                .layoutWeight(1)
                .textAlign(TextAlign.Start)
              Row({ space: 6 }) {
                this.segmentButton('深色', 'dark', this.theme, (next: string) => {
                  this.setTheme(next)
                })
                this.segmentButton('浅色', 'light', this.theme, (next: string) => {
                  this.setTheme(next)
                })
              }
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(16)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          this.sectionCard('数据管理')
          Column({ space: 12 }) {
            Row() {
              Column({ space: 2 }) {
                Text('函数数量')
                  .fontSize(13)
                  .fontColor(UiColors.text(this.theme))
                Text('保存在本地数据库，不上传任何内容')
                  .fontSize(10)
                  .fontColor(UiColors.faintText(this.theme))
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Text(this.functions.length + ' 个')
                .fontSize(12)
                .fontColor(UiColors.subText(this.theme))
            }
            .width('100%')

            Button('清空全部函数')
              .fontSize(13)
              .fontColor(UiColors.DANGER)
              .backgroundColor(UiColors.chip(this.theme))
              .height(38)
              .width('100%')
              .borderRadius(10)
              .onClick(() => {
                this.confirmClearFunctions()
              })

            Button('恢复默认设置')
              .fontSize(13)
              .fontColor(UiColors.ACCENT)
              .backgroundColor(UiColors.chip(this.theme))
              .height(38)
              .width('100%')
              .borderRadius(10)
              .onClick(() => {
                this.confirmResetSettings()
              })
          }
          .width('100%')
          .padding(14)
          .borderRadius(16)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          this.sectionCard('关于')
          Column({ space: 6 }) {
            Row() {
              Text('HarmonyGraph')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(UiColors.text(this.theme))
                .layoutWeight(1)
                .textAlign(TextAlign.Start)
              Text('v1.0.0')
                .fontSize(12)
                .fontColor(UiColors.faintText(this.theme))
            }
            .width('100%')
            Text('离线函数绘图与图形计算器。零系统权限，不联网，不收集任何个人信息。')
              .fontSize(11)
              .fontColor(UiColors.faintText(this.theme))
              .lineHeight(17)
              .width('100%')
              .textAlign(TextAlign.Start)
            Text('解析器 · 数值分析 · Canvas 渲染全部由纯 ArkTS 实现')
              .fontSize(10)
              .fontColor(UiColors.faintText(this.theme))
              .width('100%')
              .textAlign(TextAlign.Start)
          }
          .width('100%')
          .padding(14)
          .borderRadius(16)
          .backgroundColor(UiColors.card(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          Text('HarmonyGraph · 2026')
            .fontSize(10)
            .fontColor(UiColors.faintText(this.theme))
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 6, bottom: 16 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
