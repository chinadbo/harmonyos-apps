/**
 * Constants —— 全局常量：Preferences key、AppStorage key、默认值、档位
 */

/** Preferences 存储键（数据持久化） */
export class PrefKeys {
  static readonly SCRIPTS: string = 'scripts';
  static readonly PRACTICES: string = 'practices';
  static readonly TP_FONT_SIZE: string = 'tp_font_size';
  static readonly TP_SPEED: string = 'tp_speed';
  static readonly TP_AUTO_SCROLL: string = 'tp_auto_scroll';
}

/** AppStorage 键（页面内 @StorageLink/@StorageProp 同步） */
export class StorageKeys {
  static readonly SCRIPTS: string = 'scripts';
  static readonly PRACTICES: string = 'practices';
  static readonly TP_FONT_SIZE: string = 'tp_font_size';
  static readonly TP_SPEED: string = 'tp_speed';
  static readonly TP_AUTO_SCROLL: string = 'tp_auto_scroll';
  /** 数据是否已从 Preferences 加载完成 */
  static readonly READY: string = 'store_ready';
}

/** Preferences 文件名 */
export const PREF_STORE_NAME: string = 'harmonyspeak_store';

/** 音频子目录（位于 context.filesDir 下） */
export const AUDIO_DIR_NAME: string = 'audio';

/** 练习记录上限，避免无限增长 */
export const MAX_PRACTICES: number = 500;

/** 提词器字号档位（fp） */
export const DEFAULT_FONT_SIZE: number = 30;
export const FONT_SIZE_MIN: number = 18;
export const FONT_SIZE_MAX: number = 48;
export const FONT_SIZE_OPTIONS: number[] = [22, 26, 30, 34, 40, 46];

/** 提词滚动速度档位（倍速） */
export const DEFAULT_SCROLL_SPEED: number = 1.0;
export const SCROLL_SPEED_MIN: number = 0.5;
export const SCROLL_SPEED_MAX: number = 2.0;
export const SCROLL_SPEED_OPTIONS: number[] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

/** 是否默认自动推进 */
export const DEFAULT_AUTO_SCROLL: boolean = true;

/** 目标时长档位（秒） */
export const DEFAULT_TARGET_SECONDS: number = 180;
export const TARGET_DURATION_OPTIONS: number[] = [60, 180, 300, 600, 900];

/** 日志前缀 */
export const LOG_TAG: string = '[HarmonySpeak]';
