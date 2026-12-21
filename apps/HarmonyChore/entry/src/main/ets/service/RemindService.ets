import notificationManager from '@ohos.notificationManager';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { DateUtil } from '../util/DateUtil';
import { IdGen } from '../util/IdGen';
import { DutyTask } from '../model/DutyTask';
import { Scheduler } from './Scheduler';

const PREF_NAME: string = 'chore_settings';
const KEY_ENABLED: string = 'remind_enabled';
const KEY_TIME: string = 'remind_time';
const KEY_LAST_DATE: string = 'remind_last_date';
const REMIND_ID: number = 1001;
const DEFAULT_TIME: string = '19:00';

class TodaySummary {
  pending: number = 0;
  text: string = '';
}

export class RemindService {
  private static prefs: preferences.Preferences | null = null;

  static async init(context: common.Context): Promise<void> {
    try {
      RemindService.prefs = await preferences.getPreferences(context, PREF_NAME);
    } catch (err) {
      console.error('RemindService prefs init failed: ' + JSON.stringify(err));
    }
  }

  static async isEnabled(): Promise<boolean> {
    if (RemindService.prefs === null) {
      return false;
    }
    try {
      const value = await RemindService.prefs.get(KEY_ENABLED, false);
      return value as boolean;
    } catch (err) {
      return false;
    }
  }

  static async setEnabled(enabled: boolean): Promise<void> {
    if (RemindService.prefs === null) {
      return;
    }
    try {
      await RemindService.prefs.put(KEY_ENABLED, enabled);
      await RemindService.prefs.flush();
    } catch (err) {
      console.error('setEnabled failed: ' + JSON.stringify(err));
    }
  }

  static async getTime(): Promise<string> {
    if (RemindService.prefs === null) {
      return DEFAULT_TIME;
    }
    try {
      const value = await RemindService.prefs.get(KEY_TIME, DEFAULT_TIME);
      return value as string;
    } catch (err) {
      return DEFAULT_TIME;
    }
  }

  static async setTime(time: string): Promise<void> {
    if (RemindService.prefs === null) {
      return;
    }
    try {
      await RemindService.prefs.put(KEY_TIME, time);
      await RemindService.prefs.flush();
    } catch (err) {
      console.error('setTime failed: ' + JSON.stringify(err));
    }
  }

  private static async getLastDate(): Promise<string> {
    if (RemindService.prefs === null) {
      return '';
    }
    try {
      const value = await RemindService.prefs.get(KEY_LAST_DATE, '');
      return value as string;
    } catch (err) {
      return '';
    }
  }

  private static async setLastDate(dateStr: string): Promise<void> {
    if (RemindService.prefs === null) {
      return;
    }
    try {
      await RemindService.prefs.put(KEY_LAST_DATE, dateStr);
      await RemindService.prefs.flush();
    } catch (err) {
      console.error('setLastDate failed: ' + JSON.stringify(err));
    }
  }

  private static async publishBasicText(id: number, title: string, text: string): Promise<void> {
    const request: notificationManager.NotificationRequest = {
      id: id,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: title,
          text: text,
          additionalText: ''
        }
      }
    };
    await notificationManager.publish(request);
  }

  private static async buildTodaySummary(): Promise<TodaySummary> {
    const tasks: DutyTask[] = await Scheduler.dueTasks(DateUtil.todayStr());
    let pending: number = 0;
    let firstTitle: string = '';
    for (let i = 0; i < tasks.length; i++) {
      if (!tasks[i].done && !tasks[i].skipped) {
        pending++;
        if (firstTitle === '') {
          firstTitle = tasks[i].title;
        }
      }
    }
    const summary: TodaySummary = new TodaySummary();
    summary.pending = pending;
    if (pending > 0) {
      summary.text = '今天还有 ' + pending.toString() + ' 项家务待完成' +
        (firstTitle !== '' ? '：' + firstTitle + ' 等' : '');
    } else {
      summary.text = '今天的家务都完成啦，休息一下吧 🎉';
    }
    return summary;
  }

  /** 发布今日待办提醒，返回待完成数量 */
  static async publishToday(): Promise<number> {
    const summary: TodaySummary = await RemindService.buildTodaySummary();
    await RemindService.publishBasicText(REMIND_ID, '🏠 今日家务提醒', summary.text);
    await RemindService.setLastDate(DateUtil.todayStr());
    return summary.pending;
  }

  static async cancelReminder(): Promise<void> {
    try {
      await notificationManager.cancel(REMIND_ID);
    } catch (err) {
      console.error('cancelReminder failed: ' + JSON.stringify(err));
    }
  }

  static async sendTest(): Promise<void> {
    const summary: TodaySummary = await RemindService.buildTodaySummary();
    await RemindService.publishBasicText(IdGen.next(), '🏠 今日家务提醒', summary.text);
  }

  /** 应用启动/回到前台时调用：已开启提醒且到达提醒时间，当天只提醒一次 */
  static async checkDailyRemind(): Promise<void> {
    try {
      const enabled: boolean = await RemindService.isEnabled();
      if (!enabled) {
        return;
      }
      const time: string = await RemindService.getTime();
      const nowHM: string = DateUtil.nowHM();
      if (nowHM < time) {
        return;
      }
      const today: string = DateUtil.todayStr();
      const lastDate: string = await RemindService.getLastDate();
      if (lastDate === today) {
        return;
      }
      await RemindService.publishToday();
    } catch (err) {
      console.error('checkDailyRemind failed: ' + JSON.stringify(err));
    }
  }
}
