import UIAbility from '@ohos.app.ability.UIAbility';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import window from '@ohos.window';
import { Database } from '../model/Database';
import { GoalService, dateKey } from '../service/GoalService';
import { NotifyService } from '../service/NotifyService';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    Database.getInstance().init(this.context).catch((err: Error) => {
      console.error(`HarmonyType database init failed: ${err.message}`);
    });
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error(`Failed to load content: ${JSON.stringify(err)}`);
        return;
      }
      try {
        windowStage.getMainWindowSync().setWindowBackgroundColor('#F5F7FB');
      } catch (error) {
        console.error(`Set window background failed: ${JSON.stringify(error)}`);
      }
    });
  }

  onForeground(): void {
    this.checkDailyReminder();
  }

  onBackground(): void {
  }

  onWindowStageDestroy(): void {
  }

  onDestroy(): void {
  }

  private async checkDailyReminder(): Promise<void> {
    try {
      const settings = await GoalService.getSettings(this.context);
      if (!settings.reminderEnabled) {
        return;
      }
      const now: Date = new Date();
      if (now.getHours() < settings.reminderHour) {
        return;
      }
      if (now.getHours() === settings.reminderHour && now.getMinutes() < settings.reminderMinute) {
        return;
      }
      const today: string = dateKey(Date.now());
      const last: string = await GoalService.getLastNotifyDate(this.context);
      if (last === today) {
        return;
      }
      const enabled: boolean = await NotifyService.isEnabled();
      if (!enabled) {
        return;
      }
      await NotifyService.publishReminder('HarmonyType 每日练习提醒', '今天还没有完成打字练习，抽出几分钟保持手感吧！');
      await GoalService.setLastNotifyDate(this.context, today);
    } catch (err) {
      console.error(`Daily reminder failed: ${JSON.stringify(err)}`);
    }
  }
}
