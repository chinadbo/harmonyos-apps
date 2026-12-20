export function containsAny(text: string, keys: string[]): boolean {
  if (keys.length === 0) {
    return false;
  }
  const lower: string = text.toLowerCase();
  for (let i: number = 0; i < keys.length; i++) {
    const k: string = keys[i].toLowerCase();
    if (k.length > 0 && lower.indexOf(k) >= 0) {
      return true;
    }
  }
  return false;
}

export function truncate(s: string, max: number): string {
  if (max < 0) {
    return '';
  }
  if (s.length <= max) {
    return s;
  }
  return s.slice(0, max) + '…';
}

export function playerNameValid(name: string, existing: string[]): boolean {
  const t: string = name.trim();
  if (t.length < 2 || t.length > 12) {
    return false;
  }
  for (let i: number = 0; i < existing.length; i++) {
    if (existing[i].trim() === t) {
      return false;
    }
  }
  return true;
}

export function parseIntSafe(s: string, def: number): number {
  const v: number = parseInt(s, 10);
  return isNaN(v) ? def : v;
}

export function signed(n: number): string {
  return n > 0 ? '+' + n.toString() : n.toString();
}
