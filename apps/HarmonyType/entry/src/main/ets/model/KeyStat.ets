export interface KeyStat {
  keyChar: string;
  hitCount: number;
  errCount: number;
  lastTs: number;
}

export interface WeakKey {
  key: string;
  hit: number;
  err: number;
  errRate: number;
}

export function displayKey(key: string): string {
  if (key === ' ') {
    return '空格';
  }
  return key;
}
