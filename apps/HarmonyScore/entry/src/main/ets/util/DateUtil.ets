export function pad2(n: number): string {
  return n < 10 ? '0' + n.toString() : n.toString();
}

export function formatDate(d: Date): string {
  return d.getFullYear().toString() + '-' + pad2(d.getMonth() + 1) + '-' + pad2(d.getDate());
}

export function todayStr(): string {
  return formatDate(new Date());
}

export function parseDate(s: string): Date {
  const y: number = parseInt(s.slice(0, 4), 10);
  const m: number = parseInt(s.slice(5, 7), 10);
  const d: number = parseInt(s.slice(8, 10), 10);
  return new Date(y, m - 1, d);
}

export function addDays(s: string, n: number): string {
  const d: Date = parseDate(s);
  d.setDate(d.getDate() + n);
  return formatDate(d);
}

export function daysBetween(a: string, b: string): number {
  const da: Date = parseDate(a);
  const db: Date = parseDate(b);
  const ua: number = Date.UTC(da.getFullYear(), da.getMonth(), da.getDate());
  const ub: number = Date.UTC(db.getFullYear(), db.getMonth(), db.getDate());
  return Math.round((ub - ua) / 86400000);
}

export function weekdayCn(dateStr: string): string {
  const names: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  const d: Date = parseDate(dateStr);
  return names[d.getDay()];
}

export function nowHHmm(): string {
  const d: Date = new Date();
  return pad2(d.getHours()) + ':' + pad2(d.getMinutes());
}

export function lastNDays(n: number): string[] {
  const res: string[] = [];
  if (n <= 0) {
    return res;
  }
  const today: string = todayStr();
  for (let i: number = n - 1; i >= 0; i--) {
    res.push(addDays(today, -i));
  }
  return res;
}

export function shortDate(dateStr: string): string {
  return dateStr.length >= 10 ? dateStr.slice(5, 10) : dateStr;
}
