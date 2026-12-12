const MS_PER_DAY: number = 24 * 60 * 60 * 1000;

function pad2(n: number): string {
  return n < 10 ? '0' + n.toString() : n.toString();
}

export function formatDate(d: Date): string {
  const y: number = d.getFullYear();
  const m: number = d.getMonth() + 1;
  const day: number = d.getDate();
  return y.toString() + '-' + pad2(m) + '-' + pad2(day);
}

export function parseDate(s: string): Date {
  const normalized: string = s.trim().replace(/\//g, '-');
  const parts: string[] = normalized.split('-');
  if (parts.length !== 3) {
    return new Date();
  }
  const y: number = Number(parts[0]);
  const m: number = Number(parts[1]);
  const d: number = Number(parts[2]);
  if (Number.isNaN(y) || Number.isNaN(m) || Number.isNaN(d)) {
    return new Date();
  }
  return new Date(y, m - 1, d);
}

export function daysBetween(from: Date, to: Date): number {
  const a: number = Date.UTC(from.getFullYear(), from.getMonth(), from.getDate());
  const b: number = Date.UTC(to.getFullYear(), to.getMonth(), to.getDate());
  return Math.round((b - a) / MS_PER_DAY);
}

export function diffDaysFromToday(target: string): number {
  if (target === '') {
    return 0;
  }
  return daysBetween(new Date(), parseDate(target));
}

export function todayStr(): string {
  return formatDate(new Date());
}

export function addDays(d: Date, n: number): Date {
  const result: Date = new Date(d.getFullYear(), d.getMonth(), d.getDate());
  result.setDate(result.getDate() + n);
  return result;
}

export function addDaysFromToday(n: number): string {
  return formatDate(addDays(new Date(), n));
}

export function weekdayCn(d: Date): string {
  const names: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  return names[d.getDay()];
}

export function formatCn(d: Date): string {
  return d.getFullYear().toString() + '年' + (d.getMonth() + 1).toString() + '月' +
    d.getDate().toString() + '日';
}

export function formatCnFromStr(s: string): string {
  if (s === '') {
    return '';
  }
  return formatCn(parseDate(s));
}

export function countdownText(target: string): string {
  if (target === '') {
    return '未设置婚期';
  }
  const diff: number = diffDaysFromToday(target);
  if (diff > 0) {
    return '距离婚礼还有 ' + diff.toString() + ' 天';
  }
  if (diff === 0) {
    return '今天就是婚礼';
  }
  return '婚礼已过去 ' + Math.abs(diff).toString() + ' 天';
}
