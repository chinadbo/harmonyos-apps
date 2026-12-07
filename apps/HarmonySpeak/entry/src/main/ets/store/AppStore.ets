import dataPreferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import { Script, parseScripts, serializeScripts, sortScripts } from '../model/ScriptModel';
import { Practice, parsePractices, serializePractices, sortPractices } from '../model/PracticeModel';
import {
  DEFAULT_AUTO_SCROLL,
  DEFAULT_FONT_SIZE,
  DEFAULT_SCROLL_SPEED,
  FONT_SIZE_MAX,
  FONT_SIZE_MIN,
  LOG_TAG,
  MAX_PRACTICES,
  PREF_STORE_NAME,
  PrefKeys,
  SCROLL_SPEED_MAX,
  SCROLL_SPEED_MIN,
  StorageKeys
} from '../model/Constants';

/**
 * AppStore —— 应用唯一数据源
 *
 * 职责：
 * - 用 Preferences 持久化稿件 / 练习记录 / 提词器设置（JSON 字符串）
 * - 全部数据同步到 AppStorage，页面用 @StorageLink / @StorageProp 订阅
 * - 所有写操作先更新 AppStorage（UI 立即刷新）再落盘
 *
 * 使用：在页面 aboutToAppear 中 await AppStore.getInstance().init(getContext(this))
 */
export class AppStore {
  private static instance: AppStore | null = null;
  private prefs: dataPreferences.Preferences | null = null;
  private initPromise: Promise<boolean> | null = null;

  static getInstance(): AppStore {
    if (AppStore.instance === null) {
      AppStore.instance = new AppStore();
    }
    return AppStore.instance;
  }

  /** 幂等初始化：并发调用共享同一个加载 Promise */
  async init(context: common.Context): Promise<boolean> {
    if (this.prefs !== null && AppStorage.get<boolean>(StorageKeys.READY) === true) {
      return true;
    }
    if (this.initPromise === null) {
      this.initPromise = this.doInit(context);
    }
    return this.initPromise;
  }

  isReady(): boolean {
    return AppStorage.get<boolean>(StorageKeys.READY) === true;
  }

  private async doInit(context: common.Context): Promise<boolean> {
    try {
      const store: dataPreferences.Preferences =
        await dataPreferences.getPreferences(context, PREF_STORE_NAME);
      this.prefs = store;

      const scriptsText: string = (await store.get(PrefKeys.SCRIPTS, '[]')).toString();
      this.applyScripts(sortScripts(parseScripts(scriptsText)));

      const practicesText: string = (await store.get(PrefKeys.PRACTICES, '[]')).toString();
      this.applyPractices(sortPractices(parsePractices(practicesText)));

      const fontSize: number = AppStore.clampFontSize(
        Number((await store.get(PrefKeys.TP_FONT_SIZE, DEFAULT_FONT_SIZE)).toString()));
      this.applyFontSize(fontSize);

      const speed: number = AppStore.clampScrollSpeed(
        Number((await store.get(PrefKeys.TP_SPEED, DEFAULT_SCROLL_SPEED)).toString()));
      this.applyScrollSpeed(speed);

      const autoScroll: boolean = (await store.get(PrefKeys.TP_AUTO_SCROLL, DEFAULT_AUTO_SCROLL)) === true;
      this.applyAutoScroll(autoScroll);

      AppStorage.setOrCreate<boolean>(StorageKeys.READY, true);
      console.info(`${LOG_TAG} store init success`);
      return true;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} store init failed: ${e.code} ${e.message}`);
      // 降级为可用空数据，保证页面不空白
      this.applyScripts([]);
      this.applyPractices([]);
      this.applyFontSize(DEFAULT_FONT_SIZE);
      this.applyScrollSpeed(DEFAULT_SCROLL_SPEED);
      this.applyAutoScroll(DEFAULT_AUTO_SCROLL);
      AppStorage.setOrCreate<boolean>(StorageKeys.READY, false);
      return false;
    } finally {
      this.initPromise = null;
    }
  }

  // ------------------------- 稿件 -------------------------

  getScripts(): Script[] {
    return AppStorage.get<Script[]>(StorageKeys.SCRIPTS) ?? [];
  }

  getScriptById(id: string): Script | null {
    const list: Script[] = this.getScripts();
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id) {
        return list[i];
      }
    }
    return null;
  }

  /** 新建或更新（已存在则替换并置顶），立即落盘 */
  async saveScript(script: Script): Promise<void> {
    const list: Script[] = this.getScripts().slice();
    const remained: Script[] = [];
    for (let i = 0; i < list.length; i++) {
      if (list[i].id !== script.id) {
        remained.push(list[i]);
      }
    }
    remained.unshift(script);
    const sorted: Script[] = sortScripts(remained);
    this.applyScripts(sorted);
    await this.persistScripts(sorted);
  }

  /** 删除稿件，并级联删除其练习记录（录音文件由页面清理） */
  async deleteScript(id: string): Promise<void> {
    const scripts: Script[] = [];
    const source: Script[] = this.getScripts();
    for (let i = 0; i < source.length; i++) {
      if (source[i].id !== id) {
        scripts.push(source[i]);
      }
    }
    this.applyScripts(scripts);
    await this.persistScripts(scripts);

    const removed: Practice[] = [];
    const practices: Practice[] = [];
    const allPractices: Practice[] = this.getPractices();
    for (let i = 0; i < allPractices.length; i++) {
      if (allPractices[i].scriptId === id) {
        removed.push(allPractices[i]);
      } else {
        practices.push(allPractices[i]);
      }
    }
    if (removed.length > 0) {
      this.applyPractices(practices);
      await this.persistPractices(practices);
    }
  }

  // ------------------------- 练习记录 -------------------------

  getPractices(): Practice[] {
    return AppStorage.get<Practice[]>(StorageKeys.PRACTICES) ?? [];
  }

  getPracticesByScript(scriptId: string): Practice[] {
    const list: Practice[] = [];
    const all: Practice[] = this.getPractices();
    for (let i = 0; i < all.length; i++) {
      if (all[i].scriptId === scriptId) {
        list.push(all[i]);
      }
    }
    return list;
  }

  getPracticeById(id: string): Practice | null {
    const all: Practice[] = this.getPractices();
    for (let i = 0; i < all.length; i++) {
      if (all[i].id === id) {
        return all[i];
      }
    }
    return null;
  }

  getLatestPractice(scriptId: string): Practice | null {
    const list: Practice[] = this.getPracticesByScript(scriptId);
    return list.length > 0 ? list[0] : null;
  }

  /** 新增练习记录（置顶，超过上限淘汰最旧） */
  async addPractice(practice: Practice): Promise<void> {
    const list: Practice[] = this.getPractices().slice();
    list.unshift(practice);
    const sorted: Practice[] = sortPractices(list);
    while (sorted.length > MAX_PRACTICES) {
      sorted.pop();
    }
    this.applyPractices(sorted);
    await this.persistPractices(sorted);
  }

  /** 更新已有练习（如补备注），不存在则新增 */
  async savePractice(practice: Practice): Promise<void> {
    const source: Practice[] = this.getPractices();
    const list: Practice[] = [];
    let replaced: boolean = false;
    for (let i = 0; i < source.length; i++) {
      if (source[i].id === practice.id) {
        list.push(practice);
        replaced = true;
      } else {
        list.push(source[i]);
      }
    }
    if (!replaced) {
      list.push(practice);
    }
    const sorted: Practice[] = sortPractices(list);
    this.applyPractices(sorted);
    await this.persistPractices(sorted);
  }

  async deletePractice(id: string): Promise<void> {
    const source: Practice[] = this.getPractices();
    const list: Practice[] = [];
    for (let i = 0; i < source.length; i++) {
      if (source[i].id !== id) {
        list.push(source[i]);
      }
    }
    this.applyPractices(list);
    await this.persistPractices(list);
  }

  // ------------------------- 提词器设置 -------------------------

  getFontSize(): number {
    const value: number | undefined = AppStorage.get<number>(StorageKeys.TP_FONT_SIZE);
    return typeof value === 'number' ? value : DEFAULT_FONT_SIZE;
  }

  async setFontSize(size: number): Promise<void> {
    const clamped: number = AppStore.clampFontSize(size);
    this.applyFontSize(clamped);
    await this.persistValue(PrefKeys.TP_FONT_SIZE, clamped);
  }

  getScrollSpeed(): number {
    const value: number | undefined = AppStorage.get<number>(StorageKeys.TP_SPEED);
    return typeof value === 'number' ? value : DEFAULT_SCROLL_SPEED;
  }

  async setScrollSpeed(speed: number): Promise<void> {
    const clamped: number = AppStore.clampScrollSpeed(speed);
    this.applyScrollSpeed(clamped);
    await this.persistValue(PrefKeys.TP_SPEED, clamped);
  }

  getAutoScroll(): boolean {
    const value: boolean | undefined = AppStorage.get<boolean>(StorageKeys.TP_AUTO_SCROLL);
    return typeof value === 'boolean' ? value : DEFAULT_AUTO_SCROLL;
  }

  async setAutoScroll(enabled: boolean): Promise<void> {
    this.applyAutoScroll(enabled);
    await this.persistValue(PrefKeys.TP_AUTO_SCROLL, enabled);
  }

  // ------------------------- 清空 -------------------------

  /** 清空全部稿件与练习记录（提词器设置保留） */
  async clearAll(): Promise<void> {
    this.applyScripts([]);
    this.applyPractices([]);
    await this.persistScripts([]);
    await this.persistPractices([]);
  }

  // ------------------------- 数值校正 -------------------------

  private static clampFontSize(size: number): number {
    if (!Number.isFinite(size) || size <= 0) {
      return DEFAULT_FONT_SIZE;
    }
    return Math.min(FONT_SIZE_MAX, Math.max(FONT_SIZE_MIN, Math.round(size)));
  }

  private static clampScrollSpeed(speed: number): number {
    if (!Number.isFinite(speed) || speed <= 0) {
      return DEFAULT_SCROLL_SPEED;
    }
    return Math.min(SCROLL_SPEED_MAX, Math.max(SCROLL_SPEED_MIN, speed));
  }

  // ------------------------- AppStorage 同步 -------------------------

  private applyScripts(list: Script[]): void {
    AppStorage.setOrCreate<Script[]>(StorageKeys.SCRIPTS, list);
  }

  private applyPractices(list: Practice[]): void {
    AppStorage.setOrCreate<Practice[]>(StorageKeys.PRACTICES, list);
  }

  private applyFontSize(size: number): void {
    AppStorage.setOrCreate<number>(StorageKeys.TP_FONT_SIZE, size);
  }

  private applyScrollSpeed(speed: number): void {
    AppStorage.setOrCreate<number>(StorageKeys.TP_SPEED, speed);
  }

  private applyAutoScroll(enabled: boolean): void {
    AppStorage.setOrCreate<boolean>(StorageKeys.TP_AUTO_SCROLL, enabled);
  }

  // ------------------------- 落盘 -------------------------

  private async persistScripts(list: Script[]): Promise<void> {
    await this.persistValue(PrefKeys.SCRIPTS, serializeScripts(list));
  }

  private async persistPractices(list: Practice[]): Promise<void> {
    await this.persistValue(PrefKeys.PRACTICES, serializePractices(list));
  }

  private async persistValue(key: string, value: string | number | boolean): Promise<void> {
    const store: dataPreferences.Preferences | null = this.prefs;
    if (store === null) {
      console.warn(`${LOG_TAG} persist skipped (store not ready): ${key}`);
      return;
    }
    try {
      await store.put(key, value);
      await store.flush();
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} persist failed: ${key} ${e.code} ${e.message}`);
    }
  }
}
