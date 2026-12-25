import UIAbility from '@ohos.app.ability.UIAbility';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import window from '@ohos.window';
import { BusinessError } from '@ohos.base';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    console.info('HarmonyDive EntryAbility onCreate');
  }

  onDestroy(): void {
    console.info('HarmonyDive EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    console.info('HarmonyDive EntryAbility onWindowStageCreate');
    windowStage.loadContent('pages/Index', (err: BusinessError) => {
      if (err.code) {
        console.error(`Failed to load the content. Cause: ${JSON.stringify(err)}`);
        return;
      }
      console.info('Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    console.info('HarmonyDive EntryAbility onWindowStageDestroy');
  }

  onForeground(): void {
    console.info('HarmonyDive EntryAbility onForeground');
  }

  onBackground(): void {
    console.info('HarmonyDive EntryAbility onBackground');
  }
}
