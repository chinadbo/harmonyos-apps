export function pad2(n: number): string {
  return n < 10 ? "0" + n.toString() : n.toString();
}

export function todayStr(): string {
  const d: Date = new Date();
  return d.getFullYear().toString() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate());
}

export function fmtDate(ts: number): string {
  const d: Date = new Date(ts);
  return d.getFullYear().toString() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate());
}

export function monthKey(ts: number): string {
  const d: Date = new Date(ts);
  return d.getFullYear().toString() + "-" + pad2(d.getMonth() + 1);
}

export function lastNMonths(n: number): string[] {
  const result: string[] = [];
  if (n <= 0) {
    return result;
  }
  const now: Date = new Date();
  for (let i = n - 1; i >= 0; i--) {
    const d: Date = new Date(now.getFullYear(), now.getMonth() - i, 1);
    result.push(d.getFullYear().toString() + "-" + pad2(d.getMonth() + 1));
  }
  return result;
}

export function yearOf(dateStr: string): number {
  if (!dateStr || dateStr.length < 4) {
    return 0;
  }
  const year: number = parseInt(dateStr.substring(0, 4), 10);
  return isNaN(year) ? 0 : year;
}

export function nowTs(): number {
  return Date.now();
}
