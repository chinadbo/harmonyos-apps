/**
 * HarmonyGraph 入口 Ability
 * 负责创建 RDB 数据库并加载主页面。
 */

import UIAbility from '@ohos.app.ability.UIAbility'
import AbilityConstant from '@ohos.app.ability.AbilityConstant'
import Want from '@ohos.app.ability.Want'
import window from '@ohos.window'
import hilog from '@ohos.hilog'
import { BusinessError } from '@ohos.base'
import { Database } from '../store/Database'

const DOMAIN: number = 0x0001
const TAG: string = 'HarmonyGraph'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'onCreate ability=%{public}s', want.abilityName)
    Database.getInstance().init(this.context).catch((error: BusinessError) => {
      hilog.error(DOMAIN, TAG, 'database init failed: %{public}s', error.message)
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
