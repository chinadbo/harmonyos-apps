export const MODE_EN: string = 'en';
export const MODE_ZH: string = 'zh';

export interface TestRecord {
  id: number;
  ts: number;
  mode: string;
  difficulty: number;
  wpm: number;
  kpm: number;
  accuracy: number;
  durationMs: number;
  charTotal: number;
  charCorrect: number;
}

export interface NewTestRecord {
  ts: number;
  mode: string;
  difficulty: number;
  wpm: number;
  kpm: number;
  accuracy: number;
  durationMs: number;
  charTotal: number;
  charCorrect: number;
}

export function modeLabel(mode: string): string {
  return mode === MODE_ZH ? '中文' : '英文';
}

export function formatDuration(ms: number): string {
  const totalSec: number = Math.max(0, Math.round(ms / 1000));
  const min: number = Math.floor(totalSec / 60);
  const sec: number = totalSec % 60;
  if (min <= 0) {
    return `${sec} 秒`;
  }
  return `${min} 分 ${sec} 秒`;
}

export function formatDateTime(ts: number): string {
  const d: Date = new Date(ts);
  const month: string = pad2(d.getMonth() + 1);
  const day: string = pad2(d.getDate());
  const hour: string = pad2(d.getHours());
  const minute: string = pad2(d.getMinutes());
  return `${month}-${day} ${hour}:${minute}`;
}

export function pad2(value: number): string {
  return value < 10 ? `0${value}` : `${value}`;
}
