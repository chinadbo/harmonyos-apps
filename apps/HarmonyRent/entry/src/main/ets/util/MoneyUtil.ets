export function formatMoney(n: number, withSymbol: boolean = true): string {
  const neg = n < 0;
  const fixed = Math.abs(n).toFixed(2);
  const dot = fixed.indexOf('.');
  const intPart = fixed.substring(0, dot);
  const decPart = fixed.substring(dot);
  let grouped = '';
  let count = 0;
  for (let i = intPart.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 === 0) {
      grouped = ',' + grouped;
    }
    grouped = intPart.charAt(i) + grouped;
    count++;
  }
  const sign = withSymbol ? (neg ? '-¥' : '¥') : (neg ? '-' : '');
  return sign + grouped + decPart;
}

export function sum(arr: number[]): number {
  let total = 0;
  for (let i = 0; i < arr.length; i++) {
    total += arr[i];
  }
  return total;
}

export function percent(part: number, total: number): number {
  if (total <= 0) {
    return 0;
  }
  return Math.round((part / total) * 1000) / 10;
}

export function parseNum(s: string, def: number): number {
  if (s.trim().length === 0) {
    return def;
  }
  const v = Number(s);
  if (isNaN(v) || !isFinite(v)) {
    return def;
  }
  return v;
}
