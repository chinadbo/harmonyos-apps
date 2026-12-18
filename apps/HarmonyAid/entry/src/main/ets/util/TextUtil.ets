export function daysLabel(n: number): string {
  if (n < 0) {
    return `已过 ${Math.abs(n)} 天`;
  }
  if (n === 0) {
    return '今天';
  }
  if (n === 1) {
    return '明天';
  }
  return `${n} 天后`;
}

export function truncate(s: string, max: number): string {
  if (s.length <= max) {
    return s;
  }
  return s.slice(0, max) + '…';
}

export function containsAny(text: string, keys: string[]): boolean {
  const lower: string = text.toLowerCase();
  for (let i: number = 0; i < keys.length; i++) {
    if (lower.indexOf(keys[i].toLowerCase()) >= 0) {
      return true;
    }
  }
  return false;
}

export function phoneValid(s: string): boolean {
  return s.length >= 6 && s.length <= 20 && /^[0-9+\-]+$/.test(s);
}
