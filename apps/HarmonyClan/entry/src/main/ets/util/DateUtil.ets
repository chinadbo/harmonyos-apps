function pad2(n: number): string {
  return n < 10 ? '0' + n.toString() : n.toString();
}

export function todayStr(): string {
  const now: Date = new Date();
  return now.getFullYear().toString() + '-' + pad2(now.getMonth() + 1) + '-' + pad2(now.getDate());
}

export function dateStr(date: Date): string {
  return date.getFullYear().toString() + '-' + pad2(date.getMonth() + 1) + '-' + pad2(date.getDate());
}

export function parseDate(s: string): Date {
  if (!s) {
    return new Date();
  }
  const parts: string[] = s.split('-');
  const y: number = parts.length > 0 && parts[0].length > 0 ? parseInt(parts[0], 10) : 1970;
  const m: number = parts.length > 1 && parts[1].length > 0 ? parseInt(parts[1], 10) : 1;
  const d: number = parts.length > 2 && parts[2].length > 0 ? parseInt(parts[2], 10) : 1;
  if (isNaN(y) || isNaN(m) || isNaN(d)) {
    return new Date(1970, 0, 1);
  }
  return new Date(y, m - 1, d);
}

export function fmtYear(dateStrVal: string): string {
  if (!dateStrVal) {
    return '';
  }
  const trimmed: string = dateStrVal.trim();
  if (trimmed.length <= 4) {
    return trimmed;
  }
  return trimmed.slice(0, 4);
}

export function ageOf(birth: string, death: string): number {
  if (!birth) {
    return 0;
  }
  const bParts: string[] = birth.split('-');
  const by: number = parseInt(bParts[0], 10);
  if (isNaN(by)) {
    return 0;
  }
  const deathOrToday: string = death && death.length > 0 ? death : todayStr();
  const eParts: string[] = deathOrToday.split('-');
  const ey: number = parseInt(eParts[0], 10);
  if (isNaN(ey)) {
    return 0;
  }
  const birthYearOnly: boolean = birth.length <= 4 || bParts.length < 2;
  const endYearOnly: boolean = deathOrToday.length <= 4 || eParts.length < 2;
  if (birthYearOnly || endYearOnly) {
    return ey - by;
  }
  const bm: number = parseInt(bParts[1], 10) || 1;
  const bd: number = bParts.length > 2 ? (parseInt(bParts[2], 10) || 1) : 1;
  const em: number = parseInt(eParts[1], 10) || 1;
  const ed: number = eParts.length > 2 ? (parseInt(eParts[2], 10) || 1) : 1;
  let age: number = ey - by;
  if (em < bm || (em === bm && ed < bd)) {
    age -= 1;
  }
  return age;
}

export function nowTs(): number {
  return Date.now();
}
