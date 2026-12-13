import UIAbility from '@ohos.app.ability.UIAbility'
import AbilityConstant from '@ohos.app.ability.AbilityConstant'
import Want from '@ohos.app.ability.Want'
import window from '@ohos.window'
import hilog from '@ohos.hilog'
import { BusinessError } from '@ohos.base'

const DOMAIN: number = 0x0000
const TAG: string = 'EntryAbility'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'Ability onCreate')
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'Ability onDestroy')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err: BusinessError) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err))
        return
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.')
      // 沉浸式全屏布局（可选，失败不影响主流程）
      try {
        const mainWindow: window.Window = windowStage.getMainWindowSync()
        mainWindow.setWindowLayoutFullScreen(true).catch((e: BusinessError) => {
          hilog.warn(DOMAIN, TAG, 'setWindowLayoutFullScreen failed: %{public}s', JSON.stringify(e))
        })
      } catch (e) {
        hilog.warn(DOMAIN, TAG, 'getMainWindowSync failed: %{public}s', JSON.stringify(e))
      }
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'Ability onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'Ability onForeground')
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'Ability onBackground')
  }
}
