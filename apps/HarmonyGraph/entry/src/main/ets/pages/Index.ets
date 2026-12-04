/**
 * 主容器：5 个 Tab
 *   绘图 / 函数 / 分析 / 模式 / 设置
 */

import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { FunctionStore } from '../store/FunctionStore'
import { PrefsStore } from '../store/PrefsStore'
import { UiColors } from '../model/UiTheme'
import { GraphTab } from './GraphTab'
import { FunctionsTab } from './FunctionsTab'
import { AnalysisTab } from './AnalysisTab'
import { ModesTab } from './ModesTab'
import { SettingsTab } from './SettingsTab'

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @StorageProp('theme') theme: string = 'dark'
  private tabsController: TabsController = new TabsController()

  aboutToAppear(): void {
    this.initData()
  }

  private async initData(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext
    try {
      await PrefsStore.loadIntoAppStorage(context)
      await FunctionStore.load(context)
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '初始化失败：' + err.message, duration: 3000 })
    }
  }

  private tabColor(index: number): string {
    if (this.currentIndex === index) {
      return UiColors.ACCENT
    }
    return UiColors.faintText(this.theme)
  }

  @Builder
  tabItem(index: number, label: string) {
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

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
        TabContent() {
          GraphTab()
        }
        .tabBar(this.tabItem(0, '绘图'))

        TabContent() {
          FunctionsTab()
        }
        .tabBar(this.tabItem(1, '函数'))

        TabContent() {
          AnalysisTab()
        }
        .tabBar(this.tabItem(2, '分析'))

        TabContent() {
          ModesTab()
        }
        .tabBar(this.tabItem(3, '模式'))

        TabContent() {
          SettingsTab()
        }
        .tabBar(this.tabItem(4, '设置'))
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
  }
}
