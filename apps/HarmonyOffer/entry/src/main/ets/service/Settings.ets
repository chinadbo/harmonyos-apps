import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import hilog from '@ohos.hilog';
import { BusinessError } from '@ohos.base';

const DOMAIN: number = 0x0000;
const TAG: string = 'Settings';
const STORE_NAME: string = 'offer_settings';
const KEY_REMIND_MINUTES: string = 'remindMinutes';
const KEY_DEFAULT_MONTHS: string = 'defaultMonths';
const KEY_CITY_FACTOR_PREFIX: string = 'cityFactor_';

export class Settings {
  private static store: preferences.Preferences | null = null;

  static async init(context: common.UIAbilityContext): Promise<void> {
    try {
      Settings.store = await preferences.getPreferences(context, STORE_NAME);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      hilog.error(DOMAIN, TAG, 'init failed: %{public}s', err.message);
    }
  }

  private static getNumberValue(key: string, def: number): number {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v: preferences.ValueType = Settings.store.getSync(key, def);
      if (typeof v === 'number') {
        return v;
      }
      return def;
    } catch (e) {
      return def;
    }
  }

  private static getStringValue(key: string, def: string): string {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v: preferences.ValueType = Settings.store.getSync(key, def);
      if (typeof v === 'string') {
        return v;
      }
      return def;
    } catch (e) {
      return def;
    }
  }

  static getRemindMinutes(): number {
    return Settings.getNumberValue(KEY_REMIND_MINUTES, 60);
  }

  static getDefaultMonths(): number {
    return Settings.getNumberValue(KEY_DEFAULT_MONTHS, 13);
  }

  static getCityFactor(city: string): number {
    let def: number = 1.0;
    if (city === '北京' || city === '上海' || city === '深圳') {
      def = 1.3;
    } else if (city === '杭州') {
      def = 1.15;
    } else if (city === '成都' || city === '西安') {
      def = 0.85;
    }
    const raw: string = Settings.getStringValue(KEY_CITY_FACTOR_PREFIX + city, '');
    if (raw.length === 0) {
      return def;
    }
    const parsed: number = Number(raw);
    if (isNaN(parsed) || parsed <= 0) {
      return def;
    }
    return parsed;
  }

  static async setNumber(key: string, v: number): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    try {
      await Settings.store.put(key, v);
      await Settings.store.flush();
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      hilog.error(DOMAIN, TAG, 'setNumber failed: %{public}s', err.message);
    }
  }

  static async setString(key: string, v: string): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    try {
      await Settings.store.put(key, v);
      await Settings.store.flush();
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      hilog.error(DOMAIN, TAG, 'setString failed: %{public}s', err.message);
    }
  }
}
