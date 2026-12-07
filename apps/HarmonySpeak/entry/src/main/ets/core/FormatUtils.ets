/**
 * FormatUtils —— 时间/日期格式化工具（无第三方依赖）
 */

const MINUTE_MS: number = 60 * 1000;
const HOUR_MS: number = 60 * MINUTE_MS;
const DAY_MS: number = 24 * HOUR_MS;

export class FormatUtils {
  /** 两位数补零 */
  static pad2(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }

  /** 毫秒 → mm:ss；超过 1 小时 → h:mm:ss */
  static formatDuration(ms: number): string {
    const totalSeconds: number = Math.max(0, Math.floor(ms / 1000));
    const hours: number = Math.floor(totalSeconds / 3600);
    const minutes: number = Math.floor((totalSeconds % 3600) / 60);
    const seconds: number = totalSeconds % 60;
    if (hours > 0) {
      return `${hours}:${FormatUtils.pad2(minutes)}:${FormatUtils.pad2(seconds)}`;
    }
    return `${FormatUtils.pad2(minutes)}:${FormatUtils.pad2(seconds)}`;
  }

  /** 秒 → mm:ss（计时器/倒计时用） */
  static formatClock(totalSeconds: number): string {
    return FormatUtils.formatDuration(Math.max(0, totalSeconds) * 1000);
  }

  /** 毫秒 → 中文可读：“2 分 05 秒”“48 秒”“1 小时 03 分” */
  static formatDurationCn(ms: number): string {
    const totalSeconds: number = Math.max(0, Math.round(ms / 1000));
    if (totalSeconds < 60) {
      return `${totalSeconds} 秒`;
    }
    const hours: number = Math.floor(totalSeconds / 3600);
    const minutes: number = Math.floor((totalSeconds % 3600) / 60);
    const seconds: number = totalSeconds % 60;
    if (hours > 0) {
      return `${hours} 小时 ${FormatUtils.pad2(minutes)} 分`;
    }
    if (seconds === 0) {
      return `${minutes} 分`;
    }
    return `${minutes} 分 ${FormatUtils.pad2(seconds)} 秒`;
  }

  /** 时间戳 → YYYY-MM-DD */
  static formatDate(timestamp: number): string {
    const date: Date = new Date(timestamp);
    return `${date.getFullYear()}-${FormatUtils.pad2(date.getMonth() + 1)}-${FormatUtils.pad2(date.getDate())}`;
  }

  /** 时间戳 → HH:mm */
  static formatTime(timestamp: number): string {
    const date: Date = new Date(timestamp);
    return `${FormatUtils.pad2(date.getHours())}:${FormatUtils.pad2(date.getMinutes())}`;
  }

  /** 时间戳 → YYYY-MM-DD HH:mm */
  static formatDateTime(timestamp: number): string {
    return `${FormatUtils.formatDate(timestamp)} ${FormatUtils.formatTime(timestamp)}`;
  }

  /** 日期分组 key：YYYY-MM-DD */
  static dayKey(timestamp: number): string {
    return FormatUtils.formatDate(timestamp);
  }

  /** 当天 00:00 的时间戳 */
  static startOfDay(timestamp: number): number {
    const date: Date = new Date(timestamp);
    return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
  }

  /** 相对日期：“今天 14:03”“昨天 09:20”“3 天前”“2026-11-30” */
  static relativeTime(timestamp: number, now: number = Date.now()): string {
    const diffDays: number = Math.round(
      (FormatUtils.startOfDay(now) - FormatUtils.startOfDay(timestamp)) / DAY_MS
    );
    if (diffDays === 0) {
      return `今天 ${FormatUtils.formatTime(timestamp)}`;
    }
    if (diffDays === 1) {
      return `昨天 ${FormatUtils.formatTime(timestamp)}`;
    }
    if (diffDays > 1 && diffDays < 7) {
      return `${diffDays} 天前`;
    }
    return FormatUtils.formatDate(timestamp);
  }

  /** 两个时间戳相差的自然日数（按日期边界，非 24h 整除） */
  static dayDiff(from: number, to: number): number {
    return Math.round((FormatUtils.startOfDay(to) - FormatUtils.startOfDay(from)) / DAY_MS);
  }

  /** 本周一 00:00 的时间戳（周一为一周起点） */
  static startOfWeek(now: number = Date.now()): number {
    const base: number = FormatUtils.startOfDay(now);
    const day: number = new Date(base).getDay();
    const offset: number = day === 0 ? 6 : day - 1;
    return base - offset * DAY_MS;
  }

  /** 近 N 天的日期 key 列表（含今天，升序） */
  static recentDayKeys(days: number, now: number = Date.now()): string[] {
    const keys: string[] = [];
    const todayStart: number = FormatUtils.startOfDay(now);
    for (let i = days - 1; i >= 0; i--) {
      keys.push(FormatUtils.formatDate(todayStart - i * DAY_MS));
    }
    return keys;
  }

  /** 星期中文简写 */
  static weekdayShort(timestamp: number): string {
    const names: string[] = ['日', '一', '二', '三', '四', '五', '六'];
    return `周${names[new Date(timestamp).getDay()]}`;
  }
}
