export function daysLabel(n: number): string {
  if (n < 0) {
    return '已过 ' + (-n) + ' 天';
  }
  if (n === 0) {
    return '今天';
  }
  if (n === 1) {
    return '明天';
  }
  return n + ' 天后';
}

export function truncate(s: string, max: number): string {
  if (max <= 0) {
    return '';
  }
  if (s.length <= max) {
    return s;
  }
  if (max === 1) {
    return '…';
  }
  return s.substring(0, max - 1) + '…';
}
