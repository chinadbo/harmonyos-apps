import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const STORE_NAME: string = 'clan_settings';

export class Settings {
  private static store: preferences.Preferences | null = null;

  static async init(context: common.Context): Promise<void> {
    try {
      Settings.store = await preferences.getPreferences(context, STORE_NAME);
    } catch (e) {
      console.error(`Settings init failed error=${JSON.stringify(e)}`);
      Settings.store = null;
    }
  }

  static async getBoolean(key: string, def: boolean): Promise<boolean> {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v: preferences.ValueType = await Settings.store.get(key, def);
      return typeof v === 'boolean' ? v : def;
    } catch (e) {
      console.error(`Settings getBoolean failed key=${key} error=${JSON.stringify(e)}`);
      return def;
    }
  }

  static async setBoolean(key: string, value: boolean): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    try {
      await Settings.store.put(key, value);
      await Settings.store.flush();
    } catch (e) {
      console.error(`Settings setBoolean failed key=${key} error=${JSON.stringify(e)}`);
    }
  }

  static async getNumber(key: string, def: number): Promise<number> {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v: preferences.ValueType = await Settings.store.get(key, def);
      return typeof v === 'number' ? v : def;
    } catch (e) {
      console.error(`Settings getNumber failed key=${key} error=${JSON.stringify(e)}`);
      return def;
    }
  }

  static async setNumber(key: string, value: number): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    try {
      await Settings.store.put(key, value);
      await Settings.store.flush();
    } catch (e) {
      console.error(`Settings setNumber failed key=${key} error=${JSON.stringify(e)}`);
    }
  }
}
