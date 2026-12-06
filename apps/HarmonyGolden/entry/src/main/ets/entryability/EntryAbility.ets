/**
 * HarmonyGolden 入口 Ability
 * 初始化 Preferences 后加载主页面（Tabs 容器）。
 */

import UIAbility from '@ohos.app.ability.UIAbility'
import AbilityConstant from '@ohos.app.ability.AbilityConstant'
import Want from '@ohos.app.ability.Want'
import window from '@ohos.window'
import hilog from '@ohos.hilog'
import { BusinessError } from '@ohos.base'
import { AppStore } from '../store/AppStore'

const DOMAIN: number = 0x0001
const TAG: string = 'HarmonyGolden'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'onCreate ability=%{public}s', want.abilityName)
    AppStore.init(this.context).catch((error: BusinessError) => {
      hilog.error(DOMAIN, TAG, 'preferences init failed: %{public}s', error.message)
    })
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onDestroy')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (error: BusinessError) => {
      if (error.code) {
        hilog.error(DOMAIN, TAG, 'loadContent failed: %{public}s', error.message)
        return
      }
      hilog.info(DOMAIN, TAG, 'loadContent succeeded')
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'onForeground')
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'onBackground')
  }
}
