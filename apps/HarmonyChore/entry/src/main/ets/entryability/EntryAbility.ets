import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { DbUtil } from '../db/DbUtil';
import { Scheduler } from '../service/Scheduler';
import { RemindService } from '../service/RemindService';
import { seedPresetChores } from '../data/PresetChores';

export default class EntryAbility extends UIAbility {
  private ready: Promise<void> = Promise.resolve();

  onCreate(): void {
    this.ready = this.initApp();
  }

  private async initApp(): Promise<void> {
    try {
      const context: common.UIAbilityContext = this.context as common.UIAbilityContext;
      await DbUtil.init(context);
      await Scheduler.init(context);
      await RemindService.init(context);
      await seedPresetChores();
    } catch (err) {
      console.error('EntryAbility initApp failed: ' + JSON.stringify(err));
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    this.ready.then(() => {
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          console.error('Failed to load the content. Cause: ' + JSON.stringify(err));
        }
      });
    });
  }

  onForeground(): void {
    this.ready.then(() => {
      RemindService.checkDailyRemind();
    });
  }

  onWindowStageDestroy(): void {
  }

  onBackground(): void {
  }

  onDestroy(): void {
  }
}
