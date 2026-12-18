import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const STORE_NAME: string = 'aid_settings';
const RECENT_KEY: string = 'recent_scenes';
const RECENT_MAX: number = 5;

export class Settings {
  private static store: preferences.Preferences | null = null;

  static async init(context: common.UIAbilityContext): Promise<void> {
    try {
      Settings.store = await preferences.getPreferences(context, STORE_NAME);
    } catch (err) {
      console.error('[Settings] init failed: ' + JSON.stringify(err));
    }
  }

  static getNumber(key: string, def: number): number {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v: preferences.ValueType = Settings.store.getSync(key, def);
      return v as number;
    } catch (err) {
      console.error('[Settings] getNumber failed: ' + JSON.stringify(err));
      return def;
    }
  }

  static getBoolean(key: string, def: boolean): boolean {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v: preferences.ValueType = Settings.store.getSync(key, def);
      return v as boolean;
    } catch (err) {
      console.error('[Settings] getBoolean failed: ' + JSON.stringify(err));
      return def;
    }
  }

  static getString(key: string, def: string): string {
    if (Settings.store === null) {
      return def;
    }
    try {
      const v: preferences.ValueType = Settings.store.getSync(key, def);
      return v as string;
    } catch (err) {
      console.error('[Settings] getString failed: ' + JSON.stringify(err));
      return def;
    }
  }

  static async setNumber(key: string, v: number): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    try {
      await Settings.store.put(key, v);
      await Settings.store.flush();
    } catch (err) {
      console.error('[Settings] setNumber failed: ' + JSON.stringify(err));
    }
  }

  static async setBoolean(key: string, v: boolean): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    try {
      await Settings.store.put(key, v);
      await Settings.store.flush();
    } catch (err) {
      console.error('[Settings] setBoolean failed: ' + JSON.stringify(err));
    }
  }

  static async setString(key: string, v: string): Promise<void> {
    if (Settings.store === null) {
      return;
    }
    try {
      await Settings.store.put(key, v);
      await Settings.store.flush();
    } catch (err) {
      console.error('[Settings] setString failed: ' + JSON.stringify(err));
    }
  }

  static async addRecent(sceneId: string): Promise<void> {
    if (Settings.store === null || sceneId === '') {
      return;
    }
    try {
      const existing: string[] = Settings.getRecents();
      const result: string[] = [sceneId];
      for (let i: number = 0; i < existing.length; i++) {
        if (result.length >= RECENT_MAX) {
          break;
        }
        const id: string = existing[i];
        if (id !== '' && id !== sceneId && result.indexOf(id) < 0) {
          result.push(id);
        }
      }
      await Settings.store.put(RECENT_KEY, result.join(','));
      await Settings.store.flush();
    } catch (err) {
      console.error('[Settings] addRecent failed: ' + JSON.stringify(err));
    }
  }

  static getRecents(): string[] {
    const raw: string = Settings.getString(RECENT_KEY, '');
    if (raw === '') {
      return [];
    }
    const parts: string[] = raw.split(',');
    const out: string[] = [];
    for (let i: number = 0; i < parts.length; i++) {
      if (parts[i] !== '') {
        out.push(parts[i]);
      }
    }
    return out;
  }
}

// 取值方式说明：getNumber/getBoolean/getString 使用 Preferences.getSync 同步取值（API 10+ 提供），
// 因此保持同步签名（与架构一致）；写入统一走异步 put + flush 落盘。init 未完成时 store 为 null，
// 所有读取回退到默认值，写入静默跳过。
