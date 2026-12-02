import UIAbility from '@ohos.app.ability.UIAbility';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import window from '@ohos.window';
import hilog from '@ohos.hilog';
import { DbHelper } from '../database/DbHelper';
import { PreferenceHelper } from '../utils/PreferenceHelper';

const DOMAIN: number = 0x0000;
const TAG: string = 'HarmonyCatch';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onCreate');
    DbHelper.getInstance().init(this.context).catch((error: Error) => {
      hilog.error(DOMAIN, TAG, 'RDB init failed: %{public}s', error.message);
    });
    PreferenceHelper.init(this.context).catch((error: Error) => {
      hilog.error(DOMAIN, TAG, 'Preferences init failed: %{public}s', error.message);
    });
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load content: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, 'Index page loaded');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onWindowStageDestroy');
  }

  onForeground(): void {
  }

  onBackground(): void {
  }

  onDestroy(): void {
  }
}
