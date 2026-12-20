import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

export class Settings {
  private static store: preferences.Preferences | null = null;

  static async init(context: common.UIAbilityContext): Promise<void> {
    try {
      Settings.store = await preferences.getPreferences(context, 'score_settings');
    } catch (e) {
      console.error('Settings init failed: ' + JSON.stringify(e));
      Settings.store = null;
    }
  }

  static async getNumber(key: string, def: number): Promise<number> {
    const s: preferences.Preferences | null = Settings.store;
    if (s === null) {
      return def;
    }
    try {
      return await s.get(key, def) as number;
    } catch (e) {
      console.error('Settings getNumber failed: ' + key);
      return def;
    }
  }

  static async getString(key: string, def: string): Promise<string> {
    const s: preferences.Preferences | null = Settings.store;
    if (s === null) {
      return def;
    }
    try {
      return await s.get(key, def) as string;
    } catch (e) {
      console.error('Settings getString failed: ' + key);
      return def;
    }
  }

  static async getBoolean(key: string, def: boolean): Promise<boolean> {
    const s: preferences.Preferences | null = Settings.store;
    if (s === null) {
      return def;
    }
    try {
      return await s.get(key, def) as boolean;
    } catch (e) {
      console.error('Settings getBoolean failed: ' + key);
      return def;
    }
  }

  static async setNumber(key: string, v: number): Promise<void> {
    const s: preferences.Preferences | null = Settings.store;
    if (s === null) {
      return;
    }
    try {
      await s.put(key, v);
      await s.flush();
    } catch (e) {
      console.error('Settings setNumber failed: ' + key);
    }
  }

  static async setString(key: string, v: string): Promise<void> {
    const s: preferences.Preferences | null = Settings.store;
    if (s === null) {
      return;
    }
    try {
      await s.put(key, v);
      await s.flush();
    } catch (e) {
      console.error('Settings setString failed: ' + key);
    }
  }

  static async setBoolean(key: string, v: boolean): Promise<void> {
    const s: preferences.Preferences | null = Settings.store;
    if (s === null) {
      return;
    }
    try {
      await s.put(key, v);
      await s.flush();
    } catch (e) {
      console.error('Settings setBoolean failed: ' + key);
    }
  }
}

// preferences.get 为异步 API，所有取值方法均为 async
