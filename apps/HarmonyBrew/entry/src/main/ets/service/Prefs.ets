import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

export const PREF_KEYS: { [key: string]: string } = {
  VIBRATION: 'vibration',
  DEFAULT_METHOD: 'default_method',
  DEFAULT_DOSE: 'default_dose',
  DEFAULT_RATIO: 'default_ratio',
  DEFAULT_TEMP: 'default_temp'
};

export class Prefs {
  private static instance: Prefs = new Prefs();
  private static readonly STORE_NAME: string = 'harmony_brew_prefs';
  private context?: common.UIAbilityContext;
  private store?: preferences.Preferences;

  private constructor() {
  }

  static getInstance(): Prefs {
    return Prefs.instance;
  }

  setContext(context: common.UIAbilityContext): void {
    this.context = context;
  }

  private async getPrefs(): Promise<preferences.Preferences> {
    if (this.store) {
      return this.store;
    }
    if (!this.context) {
      throw new Error('Preferences context is not initialized');
    }
    this.store = await preferences.getPreferences(this.context, Prefs.STORE_NAME);
    return this.store;
  }

  async getBool(key: string, defaultValue: boolean): Promise<boolean> {
    const prefs: preferences.Preferences = await this.getPrefs();
    const value: preferences.ValueType = await prefs.get(key, defaultValue);
    return value as boolean;
  }

  async getNumber(key: string, defaultValue: number): Promise<number> {
    const prefs: preferences.Preferences = await this.getPrefs();
    const value: preferences.ValueType = await prefs.get(key, defaultValue);
    return value as number;
  }

  async getString(key: string, defaultValue: string): Promise<string> {
    const prefs: preferences.Preferences = await this.getPrefs();
    const value: preferences.ValueType = await prefs.get(key, defaultValue);
    return value as string;
  }

  async setBool(key: string, value: boolean): Promise<void> {
    const prefs: preferences.Preferences = await this.getPrefs();
    await prefs.put(key, value);
    await prefs.flush();
  }

  async setNumber(key: string, value: number): Promise<void> {
    const prefs: preferences.Preferences = await this.getPrefs();
    await prefs.put(key, value);
    await prefs.flush();
  }

  async setString(key: string, value: string): Promise<void> {
    const prefs: preferences.Preferences = await this.getPrefs();
    await prefs.put(key, value);
    await prefs.flush();
  }
}
