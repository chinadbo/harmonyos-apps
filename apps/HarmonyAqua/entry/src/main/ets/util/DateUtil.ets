export class DateUtil {
  static nowTs(): number {
    return Date.now();
  }

  static pad(n: number): string {
    return n < 10 ? "0" + n : "" + n;
  }

  static fmtDate(ts: number): string {
    const d = new Date(ts);
    return d.getFullYear() + "-" + DateUtil.pad(d.getMonth() + 1) + "-" + DateUtil.pad(d.getDate());
  }

  static fmtDateTime(ts: number): string {
    const d = new Date(ts);
    return d.getFullYear() + "-" + DateUtil.pad(d.getMonth() + 1) + "-" + DateUtil.pad(d.getDate()) +
      " " + DateUtil.pad(d.getHours()) + ":" + DateUtil.pad(d.getMinutes());
  }

  static today(): string {
    return DateUtil.fmtDate(Date.now());
  }

  static parseDate(s: string): Date | null {
    if (s === "") {
      return null;
    }
    const parts: string[] = s.split("-");
    if (parts.length < 3) {
      return null;
    }
    const y = Number(parts[0]);
    const m = Number(parts[1]);
    const d = Number(parts[2]);
    if (isNaN(y) || isNaN(m) || isNaN(d)) {
      return null;
    }
    return new Date(y, m - 1, d);
  }

  static daysBetween(a: string, b: string): number {
    const da = DateUtil.parseDate(a);
    const db = DateUtil.parseDate(b);
    if (da === null || db === null) {
      return 0;
    }
    return Math.round((db.getTime() - da.getTime()) / 86400000);
  }

  static isValidDate(s: string): boolean {
    const d = DateUtil.parseDate(s);
    if (d === null) {
      return false;
    }
    return DateUtil.fmtDate(d.getTime()) === s;
  }

  static daysSince(date: string): number {
    if (date === "" || !DateUtil.isValidDate(date)) {
      return -1;
    }
    return DateUtil.daysBetween(date, DateUtil.today());
  }

  static addDays(date: string, days: number): string {
    const d = DateUtil.parseDate(date);
    if (d === null) {
      return "";
    }
    const r = new Date(d.getFullYear(), d.getMonth(), d.getDate() + days);
    return DateUtil.fmtDate(r.getTime());
  }
}
