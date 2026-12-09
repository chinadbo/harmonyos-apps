const DAY_MS: number = 24 * 60 * 60 * 1000;

function pad2(value: number): string {
  return value < 10 ? '0' + value : '' + value;
}

export function formatDate(ts: number): string {
  if (ts <= 0) {
    return '';
  }
  const d: Date = new Date(ts);
  return d.getFullYear() + '-' + pad2(d.getMonth() + 1) + '-' + pad2(d.getDate());
}

export function formatDateTime(ts: number): string {
  if (ts <= 0) {
    return '';
  }
  const d: Date = new Date(ts);
  return d.getFullYear() + '-' + pad2(d.getMonth() + 1) + '-' + pad2(d.getDate()) +
    ' ' + pad2(d.getHours()) + ':' + pad2(d.getMinutes());
}

export function todayStr(): string {
  return formatDate(Date.now());
}

// 将 YYYY-MM-DD 解析为当天 0 点的时间戳，非法返回 0
export function parseDateStr(str: string): number {
  if (!str) {
    return 0;
  }
  const parts: string[] = str.split('-');
  if (parts.length !== 3) {
    return 0;
  }
  const year: number = parseInt(parts[0], 10);
  const month: number = parseInt(parts[1], 10);
  const day: number = parseInt(parts[2], 10);
  if (isNaN(year) || isNaN(month) || isNaN(day)) {
    return 0;
  }
  return new Date(year, month - 1, day).getTime();
}

export function isValidDateStr(str: string): boolean {
  return parseDateStr(str) > 0;
}

// 距离某日期的整天数（正=已过去天数，负=未来）
export function daysSince(dateStr: string): number {
  const ts: number = parseDateStr(dateStr);
  if (ts <= 0) {
    return -1;
  }
  const today: Date = new Date();
  const todayStart: number = new Date(today.getFullYear(), today.getMonth(), today.getDate()).getTime();
  return Math.floor((todayStart - ts) / DAY_MS);
}

export function mmss(totalSeconds: number): string {
  const safe: number = totalSeconds < 0 ? 0 : totalSeconds;
  const m: number = Math.floor(safe / 60);
  const s: number = safe % 60;
  return pad2(m) + ':' + pad2(s);
}

export function clamp(value: number, min: number, max: number): number {
  if (value < min) {
    return min;
  }
  if (value > max) {
    return max;
  }
  return value;
}

export function toInt(value: string, fallback: number): number {
  const n: number = parseInt(value, 10);
  return isNaN(n) ? fallback : n;
}

export function toFloat(value: string, fallback: number): number {
  const n: number = parseFloat(value);
  return isNaN(n) ? fallback : n;
}

export function round1(value: number): string {
  return value.toFixed(1);
}
