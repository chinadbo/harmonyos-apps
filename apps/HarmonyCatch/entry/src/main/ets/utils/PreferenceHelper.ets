import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const PREF_NAME: string = 'catch_prefs';
const KEY_DEFAULT_METHOD: string = 'default_method';
const KEY_UNIT_SYSTEM: string = 'unit_system';

export class PreferenceHelper {
  private static store: preferences.Preferences | null = null;
  private static initPromise: Promise<void> | null = null;

  static init(context: common.Context): Promise<void> {
    if (PreferenceHelper.initPromise === null) {
      PreferenceHelper.initPromise = PreferenceHelper.doInit(context);
    }
    return PreferenceHelper.initPromise;
  }

  private static async doInit(context: common.Context): Promise<void> {
    PreferenceHelper.store = await preferences.getPreferences(context, PREF_NAME);
  }

  private static get(): preferences.Preferences {
    if (PreferenceHelper.store === null) {
      throw new Error('PreferenceHelper is not initialized. Call init(context) first.');
    }
    return PreferenceHelper.store;
  }

  static async getString(key: string, def: string): Promise<string> {
    const value: preferences.ValueType = await PreferenceHelper.get().get(key, def);
    return value as string;
  }

  static async putString(key: string, value: string): Promise<void> {
    await PreferenceHelper.get().put(key, value);
    await PreferenceHelper.get().flush();
  }

  static async getDefaultMethod(): Promise<string> {
    return await PreferenceHelper.getString(KEY_DEFAULT_METHOD, '台钓');
  }

  static async setDefaultMethod(method: string): Promise<void> {
    await PreferenceHelper.putString(KEY_DEFAULT_METHOD, method);
  }

  static async getUnitSystem(): Promise<string> {
    return await PreferenceHelper.getString(KEY_UNIT_SYSTEM, '公制');
  }

  static async setUnitSystem(unit: string): Promise<void> {
    await PreferenceHelper.putString(KEY_UNIT_SYSTEM, unit);
  }
}
