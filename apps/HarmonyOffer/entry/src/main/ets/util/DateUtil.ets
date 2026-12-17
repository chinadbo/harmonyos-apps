const MS_PER_DAY: number = 24 * 60 * 60 * 1000;
const WEEKDAYS_CN: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];

function pad2(n: number): string {
  return n < 10 ? '0' + n : '' + n;
}

export function formatDate(d: Date): string {
  return d.getFullYear() + '-' + pad2(d.getMonth() + 1) + '-' + pad2(d.getDate());
}

export function todayStr(): string {
  return formatDate(new Date());
}

export function parseDate(s: string): Date {
  const parts: string[] = s.split('-');
  if (parts.length < 3) {
    return new Date();
  }
  const y: number = parseInt(parts[0], 10);
  const m: number = parseInt(parts[1], 10);
  const d: number = parseInt(parts[2], 10);
  if (isNaN(y) || isNaN(m) || isNaN(d)) {
    return new Date();
  }
  return new Date(y, m - 1, d);
}

export function addDays(s: string, n: number): string {
  const d: Date = parseDate(s);
  d.setDate(d.getDate() + n);
  return formatDate(d);
}

export function daysBetween(a: string, b: string): number {
  const ta: number = parseDate(a).getTime();
  const tb: number = parseDate(b).getTime();
  return Math.ceil((tb - ta) / MS_PER_DAY);
}

export function daysUntil(dateStr: string): number {
  return daysBetween(todayStr(), dateStr);
}

export function isOverdue(dateStr: string): boolean {
  return daysUntil(dateStr) < 0;
}

export function monthStr(dateStr: string): string {
  return formatDate(parseDate(dateStr)).substring(0, 7);
}

export function weekdayCn(dateStr: string): string {
  return WEEKDAYS_CN[parseDate(dateStr).getDay()];
}

export function minutesUntil(dateStr: string, timeStr: string): number {
  const target: Date = parseDate(dateStr);
  const parts: string[] = timeStr.split(':');
  const h: number = parts.length > 0 ? parseInt(parts[0], 10) : 0;
  const m: number = parts.length > 1 ? parseInt(parts[1], 10) : 0;
  target.setHours(isNaN(h) ? 0 : h, isNaN(m) ? 0 : m, 0, 0);
  return Math.floor((target.getTime() - Date.now()) / 60000);
}

export function nowHHmm(): string {
  const now: Date = new Date();
  return pad2(now.getHours()) + ':' + pad2(now.getMinutes());
}
