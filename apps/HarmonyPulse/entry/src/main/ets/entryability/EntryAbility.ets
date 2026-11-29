import UIAbility from '@ohos.app.ability.UIAbility';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import window from '@ohos.window';
import hilog from '@ohos.hilog';
import { Database } from '../model/Database';
import { RemindService } from '../service/RemindService';

const DOMAIN: number = 0x0000;
const TAG: string = 'HarmonyPulse';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onCreate');
    Database.init(this.context)
      .then(() => {
        hilog.info(DOMAIN, TAG, 'Database ready');
      })
      .catch((err: Error) => {
        console.error(`[EntryAbility] Database init failed: ${err.message}`);
      });
    AppStorage.SetOrCreate('streakDays', 0);
    AppStorage.SetOrCreate('todayRecorded', 0);
  }

  onForeground(): void {
    // Daily reminder: silently no-ops if disabled or already shown today.
    RemindService.checkDailyReminder()
      .catch((err: Error) => {
        console.error(`[EntryAbility] reminder check failed: ${err.message}`);
      });
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, `loadContent failed: ${JSON.stringify(err)}`);
        return;
      }
      hilog.info(DOMAIN, TAG, 'content loaded');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onWindowStageDestroy');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'onBackground');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onDestroy');
  }
}
