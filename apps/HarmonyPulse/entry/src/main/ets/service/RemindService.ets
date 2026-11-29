import preferences from '@ohos.data.preferences';
import notificationManager from '@ohos.notificationManager';
import { Database } from '../model/Database';
import { DateUtil } from '../common/DateUtil';

const PREF_NAME: string = 'harmony_pulse_settings';
const KEY_ENABLED: string = 'reminderEnabled';
const KEY_TIME: string = 'reminderTime';
const KEY_LAST_NOTIFY: string = 'lastNotifyDate';
const KEY_WEIGHT_UNIT: string = 'weightUnit';
const DEFAULT_TIME: string = '08:00';
const DEFAULT_WEIGHT_UNIT: string = 'kg';
const NOTIFY_ID: number = 1001;

/**
 * Daily reminder + settings persistence.
 * Uses runtime notification permission (manifest stays permission-free).
 */
export class RemindService {
  private static pref: preferences.Preferences | null = null;

  private static async getPrefs(): Promise<preferences.Preferences> {
    try {
      if (RemindService.pref !== null) {
        return RemindService.pref;
      }
      const context = Database.getContext();
      const p: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      RemindService.pref = p;
      return p;
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] getPrefs failed: ${e.message}`);
      throw e;
    }
  }

  static async isReminderEnabled(): Promise<boolean> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      const value = await p.get(KEY_ENABLED, false);
      return value as boolean;
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] isReminderEnabled failed: ${e.message}`);
      return false;
    }
  }

  static async setReminderEnabled(enabled: boolean): Promise<void> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      await p.put(KEY_ENABLED, enabled);
      await p.flush();
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] setReminderEnabled failed: ${e.message}`);
      throw e;
    }
  }

  static async getReminderTime(): Promise<string> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      const value = await p.get(KEY_TIME, DEFAULT_TIME);
      return value as string;
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] getReminderTime failed: ${e.message}`);
      return DEFAULT_TIME;
    }
  }

  static async setReminderTime(time: string): Promise<void> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      await p.put(KEY_TIME, time);
      await p.flush();
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] setReminderTime failed: ${e.message}`);
      throw e;
    }
  }

  static async getWeightUnit(): Promise<string> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      const value = await p.get(KEY_WEIGHT_UNIT, DEFAULT_WEIGHT_UNIT);
      return value as string;
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] getWeightUnit failed: ${e.message}`);
      return DEFAULT_WEIGHT_UNIT;
    }
  }

  static async setWeightUnit(unit: string): Promise<void> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      await p.put(KEY_WEIGHT_UNIT, unit);
      await p.flush();
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] setWeightUnit failed: ${e.message}`);
      throw e;
    }
  }

  private static async getLastNotifyDate(): Promise<string> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      const value = await p.get(KEY_LAST_NOTIFY, '');
      return value as string;
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] getLastNotifyDate failed: ${e.message}`);
      return '';
    }
  }

  private static async setLastNotifyDate(date: string): Promise<void> {
    try {
      const p: preferences.Preferences = await RemindService.getPrefs();
      await p.put(KEY_LAST_NOTIFY, date);
      await p.flush();
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] setLastNotifyDate failed: ${e.message}`);
    }
  }

  /** Runtime authorization prompt; returns false if the user declines. */
  static async requestPermission(): Promise<boolean> {
    try {
      const context = Database.getContext();
      await notificationManager.requestEnableNotification(context);
      return true;
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] requestEnableNotification failed: ${e.message}`);
      return false;
    }
  }

  static async isNotificationEnabled(): Promise<boolean> {
    try {
      return await notificationManager.isNotificationEnabled();
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] isNotificationEnabled failed: ${e.message}`);
      return false;
    }
  }

  /**
   * Fire the daily reminder when: enabled, current time is past the configured
   * time, and no notification has been shown yet today.
   */
  static async checkDailyReminder(): Promise<void> {
    try {
      const enabled: boolean = await RemindService.isReminderEnabled();
      if (!enabled) {
        return;
      }
      const timeText: string = await RemindService.getReminderTime();
      const targetMinutes: number = DateUtil.parseTimeToMinutes(timeText);
      const nowMinutes: number = DateUtil.minutesOfDay(Date.now());
      if (nowMinutes < targetMinutes) {
        return;
      }
      const today: string = DateUtil.todayKey();
      const lastDate: string = await RemindService.getLastNotifyDate();
      if (lastDate === today) {
        return;
      }
      await RemindService.publishDailyReminder();
      await RemindService.setLastNotifyDate(today);
    } catch (err) {
      // Permission missing / notification disabled: fail silently, Settings offers the guide.
      const e = err as Error;
      console.error(`[RemindService] checkDailyReminder failed: ${e.message}`);
    }
  }

  private static async publishDailyReminder(): Promise<void> {
    try {
      const normal: notificationManager.NotificationBasicContent = {
        title: 'HarmonyPulse 测量提醒',
        text: '该测量血压 / 血糖 / 体重啦，记得记录今天的数据。'
      };
      const content: notificationManager.NotificationContent = {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: normal
      };
      const request: notificationManager.NotificationRequest = {
        id: NOTIFY_ID,
        content: content
      };
      await notificationManager.publish(request);
    } catch (err) {
      const e = err as Error;
      console.error(`[RemindService] publishDailyReminder failed: ${e.message}`);
      throw e;
    }
  }
}
