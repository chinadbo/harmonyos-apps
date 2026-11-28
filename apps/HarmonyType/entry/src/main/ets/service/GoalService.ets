import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const PREF_NAME: string = 'harmony_type_pref';
const KEY_DAILY_MINUTES: string = 'dailyMinutes';
const KEY_DAILY_SESSIONS: string = 'dailySessions';
const KEY_REMINDER_ENABLED: string = 'reminderEnabled';
const KEY_REMINDER_HOUR: string = 'reminderHour';
const KEY_REMINDER_MINUTE: string = 'reminderMinute';
const KEY_SOUND_ENABLED: string = 'soundEnabled';
const KEY_STREAK: string = 'streakDays';
const KEY_LAST_PRACTICE: string = 'lastPracticeDate';
const KEY_LAST_NOTIFY: string = 'lastNotifyDate';

export interface UserSettings {
  dailyMinutes: number;
  dailySessions: number;
  reminderEnabled: boolean;
  reminderHour: number;
  reminderMinute: number;
  soundEnabled: boolean;
}

export const DEFAULT_SETTINGS: UserSettings = {
  dailyMinutes: 10,
  dailySessions: 3,
  reminderEnabled: false,
  reminderHour: 20,
  reminderMinute: 0,
  soundEnabled: true
};

export function dateKey(ts: number): string {
  const d: Date = new Date(ts);
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

function pad(value: number): string {
  return value < 10 ? `0${value}` : `${value}`;
}

export class GoalService {
  private static async getPrefs(context: common.Context): Promise<preferences.Preferences> {
    return await preferences.getPreferences(context, PREF_NAME);
  }

  private static async getNumber(context: common.Context, key: string, def: number): Promise<number> {
    const prefs: preferences.Preferences = await GoalService.getPrefs(context);
    const value: preferences.ValueType = await prefs.get(key, def);
    if (typeof value === 'number') {
      return value;
    }
    return def;
  }

  private static async getBool(context: common.Context, key: string, def: boolean): Promise<boolean> {
    const prefs: preferences.Preferences = await GoalService.getPrefs(context);
    const value: preferences.ValueType = await prefs.get(key, def);
    if (typeof value === 'boolean') {
      return value;
    }
    return def;
  }

  private static async getString(context: common.Context, key: string, def: string): Promise<string> {
    const prefs: preferences.Preferences = await GoalService.getPrefs(context);
    const value: preferences.ValueType = await prefs.get(key, def);
    if (typeof value === 'string') {
      return value;
    }
    return def;
  }

  static async getSettings(context: common.Context): Promise<UserSettings> {
    const settings: UserSettings = {
      dailyMinutes: await GoalService.getNumber(context, KEY_DAILY_MINUTES, DEFAULT_SETTINGS.dailyMinutes),
      dailySessions: await GoalService.getNumber(context, KEY_DAILY_SESSIONS, DEFAULT_SETTINGS.dailySessions),
      reminderEnabled: await GoalService.getBool(context, KEY_REMINDER_ENABLED, DEFAULT_SETTINGS.reminderEnabled),
      reminderHour: await GoalService.getNumber(context, KEY_REMINDER_HOUR, DEFAULT_SETTINGS.reminderHour),
      reminderMinute: await GoalService.getNumber(context, KEY_REMINDER_MINUTE, DEFAULT_SETTINGS.reminderMinute),
      soundEnabled: await GoalService.getBool(context, KEY_SOUND_ENABLED, DEFAULT_SETTINGS.soundEnabled)
    };
    return settings;
  }

  static async saveSettings(context: common.Context, settings: UserSettings): Promise<void> {
    const prefs: preferences.Preferences = await GoalService.getPrefs(context);
    await prefs.put(KEY_DAILY_MINUTES, settings.dailyMinutes);
    await prefs.put(KEY_DAILY_SESSIONS, settings.dailySessions);
    await prefs.put(KEY_REMINDER_ENABLED, settings.reminderEnabled);
    await prefs.put(KEY_REMINDER_HOUR, settings.reminderHour);
    await prefs.put(KEY_REMINDER_MINUTE, settings.reminderMinute);
    await prefs.put(KEY_SOUND_ENABLED, settings.soundEnabled);
    await prefs.flush();
  }

  static async getStreak(context: common.Context): Promise<number> {
    const last: string = await GoalService.getString(context, KEY_LAST_PRACTICE, '');
    const today: string = dateKey(Date.now());
    const yesterday: string = dateKey(Date.now() - 86400000);
    if (last !== today && last !== yesterday) {
      return 0;
    }
    return await GoalService.getNumber(context, KEY_STREAK, 0);
  }

  static async markPractice(context: common.Context): Promise<number> {
    const prefs: preferences.Preferences = await GoalService.getPrefs(context);
    const today: string = dateKey(Date.now());
    const yesterday: string = dateKey(Date.now() - 86400000);
    const lastValue: preferences.ValueType = await prefs.get(KEY_LAST_PRACTICE, '');
    const last: string = typeof lastValue === 'string' ? lastValue : '';
    const streakValue: preferences.ValueType = await prefs.get(KEY_STREAK, 0);
    let streak: number = typeof streakValue === 'number' ? streakValue : 0;
    if (last !== today) {
      if (last === yesterday) {
        streak += 1;
      } else {
        streak = 1;
      }
      await prefs.put(KEY_STREAK, streak);
      await prefs.put(KEY_LAST_PRACTICE, today);
      await prefs.flush();
    }
    return streak;
  }

  static async getLastNotifyDate(context: common.Context): Promise<string> {
    return await GoalService.getString(context, KEY_LAST_NOTIFY, '');
  }

  static async setLastNotifyDate(context: common.Context, value: string): Promise<void> {
    const prefs: preferences.Preferences = await GoalService.getPrefs(context);
    await prefs.put(KEY_LAST_NOTIFY, value);
    await prefs.flush();
  }

  static async reset(context: common.Context): Promise<void> {
    const prefs: preferences.Preferences = await GoalService.getPrefs(context);
    await prefs.clear();
    await prefs.flush();
  }
}
