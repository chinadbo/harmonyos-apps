/**
 * SpeedAnalyzer —— 语速计算与评级
 *
 * 语速定义：有效字数 / 分钟。
 * 有效字数 = 去掉空白与标点后的字符数（中文常见口播口径）。
 */

/** 语速评级 */
export interface SpeedRating {
  label: string;
  /** 0 过慢 / 1 偏慢 / 2 舒适 / 3 偏快 / 4 过快 */
  level: number;
  hint: string;
}

/** 一次语速分析结果 */
export interface SpeedResult {
  charCount: number;
  durationMs: number;
  /** 每分钟字数 */
  cpm: number;
  rating: SpeedRating;
}

export const SPEED_TARGET_MIN: number = 180;
export const SPEED_TARGET_MAX: number = 260;

const PUNCT_REGEX: RegExp =
  /[\s　，。！？；：、,.!?;:'"“”‘’（）()《》〈〉【】\[\]{}<>…—\-·~`|/\\#*+_=&^%$@]/g;

const RATING_SLOWEST: SpeedRating = {
  label: '过慢',
  level: 0,
  hint: '停顿过多，听众容易走神，试着连贯一些'
};
const RATING_SLOW: SpeedRating = {
  label: '偏慢',
  level: 1,
  hint: '略低于舒适区，可以稍微提高节奏'
};
const RATING_COMFORT: SpeedRating = {
  label: '舒适',
  level: 2,
  hint: '节奏从容，适合演讲与知识分享'
};
const RATING_FAST: SpeedRating = {
  label: '偏快',
  level: 3,
  hint: '信息密度偏高，注意换气与重音'
};
const RATING_FASTEST: SpeedRating = {
  label: '过快',
  level: 4,
  hint: '听众可能跟不上，建议放慢并加停顿'
};

export class SpeedAnalyzer {
  /** 统计有效字数：去除空白、中英文标点后计数（emoji/生僻字按 1 字计） */
  static countChars(text: string): number {
    if (!text || text.length === 0) {
      return 0;
    }
    const cleaned: string = text.replace(PUNCT_REGEX, '');
    let count: number = 0;
    for (let i = 0; i < cleaned.length; i++) {
      const code: number = cleaned.charCodeAt(i);
      if (code >= 0xD800 && code <= 0xDBFF) {
        // 代理对高位：整体计 1 个字
        count++;
        i++;
      } else if (code >= 0xDC00 && code <= 0xDFFF) {
        // 孤立低位代理，忽略
        continue;
      } else {
        count++;
      }
    }
    return count;
  }

  /** 语速（字/分钟），durationMs <= 0 时返回 0 */
  static calcSpeed(charCount: number, durationMs: number): number {
    if (charCount <= 0 || durationMs <= 0) {
      return 0;
    }
    return Math.round((charCount * 60000) / durationMs);
  }

  /** 按目标语速反推需要的时间（毫秒） */
  static estimateDurationMs(charCount: number, cpm: number): number {
    if (charCount <= 0 || cpm <= 0) {
      return 0;
    }
    return Math.round((charCount * 60000) / cpm);
  }

  /** 语速评级 */
  static rate(cpm: number): SpeedRating {
    if (cpm <= 0) {
      return RATING_SLOWEST;
    }
    if (cpm < 120) {
      return RATING_SLOWEST;
    }
    if (cpm < SPEED_TARGET_MIN) {
      return RATING_SLOW;
    }
    if (cpm <= SPEED_TARGET_MAX) {
      return RATING_COMFORT;
    }
    if (cpm <= 320) {
      return RATING_FAST;
    }
    return RATING_FASTEST;
  }

  /** 一次性分析 */
  static analyze(text: string, durationMs: number): SpeedResult {
    const charCount: number = SpeedAnalyzer.countChars(text);
    const cpm: number = SpeedAnalyzer.calcSpeed(charCount, durationMs);
    return {
      charCount: charCount,
      durationMs: durationMs,
      cpm: cpm,
      rating: SpeedAnalyzer.rate(cpm)
    };
  }

  /** 展示用：“214 字/分” */
  static formatSpeed(cpm: number): string {
    if (cpm <= 0) {
      return '-- 字/分';
    }
    return `${cpm} 字/分`;
  }
}
