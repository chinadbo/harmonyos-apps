/**
 * Date / time helpers used across services and pages.
 * All functions are pure and timezone-local.
 */
export class DateUtil {
  static pad2(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }

  static formatDate(ts: number): string {
    const d: Date = new Date(ts);
    return `${d.getFullYear()}-${DateUtil.pad2(d.getMonth() + 1)}-${DateUtil.pad2(d.getDate())}`;
  }

  static formatTime(ts: number): string {
    const d: Date = new Date(ts);
    return `${DateUtil.pad2(d.getHours())}:${DateUtil.pad2(d.getMinutes())}`;
  }

  static formatDateTime(ts: number): string {
    return `${DateUtil.formatDate(ts)} ${DateUtil.formatTime(ts)}`;
  }

  static startOfDay(ts: number): number {
    const d: Date = new Date(ts);
    d.setHours(0, 0, 0, 0);
    return d.getTime();
  }

  static todayStart(): number {
    return DateUtil.startOfDay(Date.now());
  }

  static dayKey(ts: number): string {
    return DateUtil.formatDate(ts);
  }

  static todayKey(): string {
    return DateUtil.formatDate(Date.now());
  }

  /** Start timestamp of a window that covers the last `days` calendar days (inclusive of today). */
  static daysAgoStart(days: number): number {
    const span: number = days > 0 ? days - 1 : 0;
    return DateUtil.todayStart() - span * 24 * 60 * 60 * 1000;
  }

  static friendlyDay(ts: number): string {
    const key: string = DateUtil.dayKey(ts);
    if (key === DateUtil.todayKey()) {
      return '今天';
    }
    const yesterdayStart: number = DateUtil.todayStart() - 24 * 60 * 60 * 1000;
    if (key === DateUtil.dayKey(yesterdayStart)) {
      return '昨天';
    }
    const d: Date = new Date(ts);
    return `${d.getMonth() + 1}月${d.getDate()}日 ${DateUtil.weekdayCN(ts)}`;
  }

  static weekdayCN(ts: number): string {
    const names: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    const idx: number = new Date(ts).getDay();
    return names[idx];
  }

  static shortLabel(ts: number): string {
    const d: Date = new Date(ts);
    return `${d.getMonth() + 1}/${d.getDate()}`;
  }

  static combine(base: Date, hour: number, minute: number): number {
    const d: Date = new Date(base.getTime());
    d.setHours(hour, minute, 0, 0);
    return d.getTime();
  }

  static parseTimeToMinutes(time: string): number {
    const parts: string[] = time.split(':');
    if (parts.length < 2) {
      return 8 * 60;
    }
    const h: number = Number(parts[0]);
    const m: number = Number(parts[1]);
    if (Number.isNaN(h) || Number.isNaN(m)) {
      return 8 * 60;
    }
    return h * 60 + m;
  }

  static minutesOfDay(ts: number): number {
    const d: Date = new Date(ts);
    return d.getHours() * 60 + d.getMinutes();
  }
}
