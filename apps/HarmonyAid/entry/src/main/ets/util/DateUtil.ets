function pad2(n: number): string {
  return n < 10 ? '0' + n : '' + n;
}

export function todayStr(): string {
  return formatDate(new Date());
}

export function formatDate(d: Date): string {
  const y: number = d.getFullYear();
  const m: number = d.getMonth() + 1;
  const day: number = d.getDate();
  return `${y}-${pad2(m)}-${pad2(day)}`;
}

export function parseDate(s: string): Date {
  const y: number = Number(s.slice(0, 4));
  const m: number = Number(s.slice(5, 7));
  const d: number = Number(s.slice(8, 10));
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

export function daysUntil(dateStr: string): number {
  return daysBetween(todayStr(), dateStr);
}

export function isOverdue(dateStr: string): boolean {
  if (dateStr === '') {
    return false;
  }
  return daysUntil(dateStr) < 0;
}

export function weekdayCn(dateStr: string): string {
  const names: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  return names[parseDate(dateStr).getDay()];
}

export function nowHHmm(): string {
  const d: Date = new Date();
  return `${pad2(d.getHours())}:${pad2(d.getMinutes())}`;
}

export function formatDuration(sec: number): string {
  const total: number = Math.max(0, Math.floor(sec));
  const m: number = Math.floor(total / 60);
  const s: number = total % 60;
  return `${pad2(m)}:${pad2(s)}`;
}

export function lastNDays(n: number): string[] {
  const out: string[] = [];
  const today: string = todayStr();
  for (let i: number = n - 1; i >= 0; i--) {
    out.push(addDays(today, -i));
  }
  return out;
}

export function shortDate(dateStr: string): string {
  return dateStr.slice(5, 10);
}

export function monthStr(dateStr: string): string {
  return dateStr.slice(0, 7);
}
