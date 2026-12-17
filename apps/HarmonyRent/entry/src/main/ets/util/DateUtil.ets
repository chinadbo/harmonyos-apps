const DAY_MS: number = 24 * 60 * 60 * 1000;

function pad2(n: number): string {
  return n < 10 ? '0' + n : '' + n;
}

export function formatDate(d: Date): string {
  const y = d.getFullYear();
  const m = d.getMonth() + 1;
  const day = d.getDate();
  return y + '-' + pad2(m) + '-' + pad2(day);
}

export function todayStr(): string {
  return formatDate(new Date());
}

export function parseDate(s: string): Date {
  const parts = s.split('-');
  const y = Number(parts[0]);
  const m = Number(parts[1]);
  const d = Number(parts[2]);
  return new Date(y, m - 1, d);
}

export function daysBetween(a: string, b: string): number {
  const ta = parseDate(a).getTime();
  const tb = parseDate(b).getTime();
  return Math.round((tb - ta) / DAY_MS);
}

export function addDays(s: string, n: number): string {
  const d = parseDate(s);
  d.setDate(d.getDate() + n);
  return formatDate(d);
}

export function addMonths(s: string, n: number): string {
  const parts = s.split('-');
  const y = Number(parts[0]);
  const m = Number(parts[1]);
  const day = Number(parts[2]);
  const total = y * 12 + (m - 1) + n;
  const ty = Math.floor(total / 12);
  const tm = total - ty * 12;
  const lastDay = new Date(ty, tm + 1, 0).getDate();
  const td = day < lastDay ? day : lastDay;
  return ty + '-' + pad2(tm + 1) + '-' + pad2(td);
}

export function isOverdue(due: string): boolean {
  if (due.length === 0) {
    return false;
  }
  return due < todayStr();
}

export function formatMonth(period: string): string {
  const monthMatch = period.match(/^(\d{4})-(\d{1,2})$/);
  if (monthMatch) {
    return monthMatch[1] + '年' + Number(monthMatch[2]) + '月';
  }
  const quarterMatch = period.match(/^(\d{4})-Q([1-4])$/);
  if (quarterMatch) {
    return quarterMatch[1] + '年第' + quarterMatch[2] + '季度';
  }
  if (/^\d{4}$/.test(period)) {
    return period + '年';
  }
  return period;
}
