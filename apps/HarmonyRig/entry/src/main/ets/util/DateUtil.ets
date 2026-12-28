export class DateUtil {
  static pad2(n: number): string {
    const v: number = Math.floor(n);
    return v < 10 ? "0" + v : "" + v;
  }

  static todayStr(): string {
    const d: Date = new Date();
    return d.getFullYear() + "-" + DateUtil.pad2(d.getMonth() + 1) + "-" + DateUtil.pad2(d.getDate());
  }

  static fmtDate(ts: number): string {
    const d: Date = new Date(ts);
    return d.getFullYear() + "-" + DateUtil.pad2(d.getMonth() + 1) + "-" + DateUtil.pad2(d.getDate());
  }

  static nowTs(): number {
    return Date.now();
  }
}
