import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const STORE_NAME: string = 'rent_settings';
const KEY_PRICE_WATER: string = 'priceWater';
const KEY_PRICE_ELEC: string = 'priceElec';
const KEY_PRICE_GAS: string = 'priceGas';

export class Settings {
  static store: preferences.Preferences | null = null;

  static async init(context: common.UIAbilityContext): Promise<void> {
    Settings.store = await preferences.getPreferences(context, STORE_NAME);
  }

  private static getNumber(key: string, def: number): number {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v = Settings.store.getSync(key, def);
      if (typeof v === 'number') {
        return v as number;
      }
      return def;
    } catch (e) {
      return def;
    }
  }

  static getPriceWater(): number {
    return Settings.getNumber(KEY_PRICE_WATER, 4.5);
  }

  static getPriceElec(): number {
    return Settings.getNumber(KEY_PRICE_ELEC, 0.6);
  }

  static getPriceGas(): number {
    return Settings.getNumber(KEY_PRICE_GAS, 2.8);
  }

  static async setNumber(key: string, v: number): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    await Settings.store.put(key, v);
    await Settings.store.flush();
  }
}
