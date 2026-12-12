import dataPreferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

export class Store {
  private static pref: dataPreferences.Preferences | null = null;

  static readonly KEY_WEDDING_DATE: string = 'weddingDate';
  static readonly KEY_TOTAL_BUDGET: string = 'totalBudget';
  static readonly KEY_TASKS_SEEDED: string = 'tasksSeeded';
  static readonly KEY_GROOM_NAME: string = 'groomName';
  static readonly KEY_BRIDE_NAME: string = 'brideName';
  static readonly KEY_VENUE: string = 'venue';

  static async init(context: common.UIAbilityContext): Promise<void> {
    if (Store.pref === null) {
      Store.pref = await dataPreferences.getPreferences(context, 'vow_store');
    }
  }

  static isReady(): boolean {
    return Store.pref !== null;
  }

  static async getStr(key: string, def: string): Promise<string> {
    const v = await Store.pref!.get(key, def);
    return v as string;
  }

  static async putStr(key: string, val: string): Promise<void> {
    await Store.pref!.put(key, val);
    await Store.pref!.flush();
  }

  static async getNum(key: string, def: number): Promise<number> {
    const v = await Store.pref!.get(key, def);
    return v as number;
  }

  static async putNum(key: string, val: number): Promise<void> {
    await Store.pref!.put(key, val);
    await Store.pref!.flush();
  }

  static async getBool(key: string, def: boolean): Promise<boolean> {
    const v = await Store.pref!.get(key, def);
    return v as boolean;
  }

  static async putBool(key: string, val: boolean): Promise<void> {
    await Store.pref!.put(key, val);
    await Store.pref!.flush();
  }

  static async getWeddingDate(): Promise<string> {
    return await Store.getStr(Store.KEY_WEDDING_DATE, '');
  }

  static async setWeddingDate(val: string): Promise<void> {
    await Store.putStr(Store.KEY_WEDDING_DATE, val);
  }

  static async getTotalBudget(): Promise<number> {
    return await Store.getNum(Store.KEY_TOTAL_BUDGET, 0);
  }

  static async setTotalBudget(val: number): Promise<void> {
    await Store.putNum(Store.KEY_TOTAL_BUDGET, val);
  }

  static async getGroomName(): Promise<string> {
    return await Store.getStr(Store.KEY_GROOM_NAME, '');
  }

  static async setGroomName(val: string): Promise<void> {
    await Store.putStr(Store.KEY_GROOM_NAME, val);
  }

  static async getBrideName(): Promise<string> {
    return await Store.getStr(Store.KEY_BRIDE_NAME, '');
  }

  static async setBrideName(val: string): Promise<void> {
    await Store.putStr(Store.KEY_BRIDE_NAME, val);
  }

  static async getVenue(): Promise<string> {
    return await Store.getStr(Store.KEY_VENUE, '');
  }

  static async setVenue(val: string): Promise<void> {
    await Store.putStr(Store.KEY_VENUE, val);
  }

  static async isTasksSeeded(): Promise<boolean> {
    return await Store.getBool(Store.KEY_TASKS_SEEDED, false);
  }

  static async clearAll(): Promise<void> {
    if (Store.pref === null) {
      return;
    }
    await Store.pref.clear();
    await Store.pref.flush();
  }
}
