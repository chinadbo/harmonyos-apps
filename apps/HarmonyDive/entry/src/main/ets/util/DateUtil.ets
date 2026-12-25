export class DateUtil {
  static pad2(n: number): string {
    return n < 10 ? '0' + n : '' + n;
  }

  static todayStr(): string {
    return DateUtil.fmtDate(Date.now());
  }

  static fmtDate(ts: number): string {
    const d = new Date(ts);
    if (isNaN(d.getTime())) {
      return '';
    }
    return d.getFullYear() + '-' + DateUtil.pad2(d.getMonth() + 1) + '-' + DateUtil.pad2(d.getDate());
  }

  static monthKey(ts: number): string {
    const d = new Date(ts);
    if (isNaN(d.getTime())) {
      return '';
    }
    return d.getFullYear() + '-' + DateUtil.pad2(d.getMonth() + 1);
  }

  static lastNMonths(n: number): string[] {
    const result: string[] = [];
    if (n <= 0) {
      return result;
    }
    const now = new Date();
    const base = now.getFullYear() * 12 + now.getMonth();
    for (let i = n - 1; i >= 0; i--) {
      const idx = base - i;
      const y = Math.floor(idx / 12);
      const m = idx % 12 + 1;
      result.push(y + '-' + DateUtil.pad2(m));
    }
    return result;
  }

  static daysBetween(fromStr: string, toStr: string): number {
    const from = DateUtil.parseYmd(fromStr);
    const to = DateUtil.parseYmd(toStr);
    if (isNaN(from.getTime()) || isNaN(to.getTime())) {
      return 0;
    }
    return Math.round((to.getTime() - from.getTime()) / 86400000);
  }

  static addMonths(dateStr: string, months: number): string {
    const d = DateUtil.parseYmd(dateStr);
    if (isNaN(d.getTime())) {
      return '';
    }
    const res = new Date(d.getFullYear(), d.getMonth() + months, d.getDate());
    return res.getFullYear() + '-' + DateUtil.pad2(res.getMonth() + 1) + '-' + DateUtil.pad2(res.getDate());
  }

  static nowTs(): number {
    return Date.now();
  }

  static yearOf(dateStr: string): number {
    const d = DateUtil.parseYmd(dateStr);
    return isNaN(d.getTime()) ? 0 : d.getFullYear();
  }

  private static parseYmd(s: string): Date {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(s)) {
      return new Date(NaN);
    }
    const parts = s.split('-');
    const y = Number(parts[0]);
    const m = Number(parts[1]);
    const d = Number(parts[2]);
    const dt = new Date(y, m - 1, d);
    if (dt.getFullYear() !== y || dt.getMonth() !== m - 1 || dt.getDate() !== d) {
      return new Date(NaN);
    }
    return dt;
  }
}
