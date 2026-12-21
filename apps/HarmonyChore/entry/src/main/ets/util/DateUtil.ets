const DAY_MS: number = 24 * 60 * 60 * 1000;

export class DateUtil {
  static pad2(n: number): string {
    return n < 10 ? '0' + n.toString() : n.toString();
  }

  static dateStr(ts: number): string {
    const d: Date = new Date(ts);
    return d.getFullYear().toString() + '-' + DateUtil.pad2(d.getMonth() + 1) + '-' + DateUtil.pad2(d.getDate());
  }

  static todayStr(): string {
    return DateUtil.dateStr(Date.now());
  }

  static parseDate(dateStr: string): Date {
    const parts: string[] = dateStr.split('-');
    const y: number = parseInt(parts[0], 10);
    const m: number = parseInt(parts[1], 10);
    const d: number = parseInt(parts[2], 10);
    return new Date(y, m - 1, d, 0, 0, 0, 0);
  }

  static addDays(dateStr: string, days: number): string {
    const d: Date = DateUtil.parseDate(dateStr);
    d.setDate(d.getDate() + days);
    return DateUtil.dateStr(d.getTime());
  }

  static diffDays(fromStr: string, toStr: string): number {
    const a: number = DateUtil.parseDate(fromStr).getTime();
    const b: number = DateUtil.parseDate(toStr).getTime();
    return Math.round((b - a) / DAY_MS);
  }

  static dayOrdinal(dateStr: string): number {
    return Math.round(DateUtil.parseDate(dateStr).getTime() / DAY_MS);
  }

  // Monday = 0 ... Sunday = 6
  static weekdayIndex(dateStr: string): number {
    const jsDay: number = DateUtil.parseDate(dateStr).getDay();
    return (jsDay + 6) % 7;
  }

  static weekStart(dateStr: string): string {
    return DateUtil.addDays(dateStr, -DateUtil.weekdayIndex(dateStr));
  }

  static weekDates(dateStr: string): string[] {
    const start: string = DateUtil.weekStart(dateStr);
    const dates: string[] = [];
    for (let i = 0; i < 7; i++) {
      dates.push(DateUtil.addDays(start, i));
    }
    return dates;
  }

  static weekdayLabel(dateStr: string): string {
    const names: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return names[DateUtil.weekdayIndex(dateStr)];
  }

  static weekdayShort(dateStr: string): string {
    const names: string[] = ['一', '二', '三', '四', '五', '六', '日'];
    return names[DateUtil.weekdayIndex(dateStr)];
  }

  // 12月21日
  static monthDayLabel(dateStr: string): string {
    const parts: string[] = dateStr.split('-');
    return parseInt(parts[1], 10).toString() + '月' + parseInt(parts[2], 10).toString() + '日';
  }

  // 12/21
  static shortDate(dateStr: string): string {
    const parts: string[] = dateStr.split('-');
    return parseInt(parts[1], 10).toString() + '/' + parseInt(parts[2], 10).toString();
  }

  static rangeLabel(startStr: string, endStr: string): string {
    return DateUtil.shortDate(startStr) + ' ~ ' + DateUtil.shortDate(endStr);
  }

  static timeHM(ts: number): string {
    const d: Date = new Date(ts);
    return DateUtil.pad2(d.getHours()) + ':' + DateUtil.pad2(d.getMinutes());
  }

  static nowHM(): string {
    return DateUtil.timeHM(Date.now());
  }

  static dateTimeLabel(ts: number): string {
    return DateUtil.shortDate(DateUtil.dateStr(ts)) + ' ' + DateUtil.timeHM(ts);
  }
}
