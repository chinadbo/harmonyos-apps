export class Chore {
  id: number = 0;
  title: string = '';
  icon: string = '🧹';
  frequency: string = 'daily';
  times: number = 1;
  perDays: number = 1;
  category: string = '其他';
  createdAt: number = 0;
  active: boolean = true;
}

export interface FreqOption {
  value: string;
  label: string;
}

export const FREQ_OPTIONS: FreqOption[] = [
  { value: 'daily', label: '每天' },
  { value: 'weekly', label: '每周' },
  { value: 'monthly', label: '每月' },
  { value: 'custom', label: '自定义' }
];

export function frequencyLabel(chore: Chore): string {
  const times: number = chore.times > 1 ? chore.times : 1;
  if (chore.frequency === 'daily') {
    return times > 1 ? `每天 ${times} 次` : '每天';
  }
  if (chore.frequency === 'weekly') {
    return `每周 ${times} 次`;
  }
  if (chore.frequency === 'monthly') {
    return `每月 ${times} 次`;
  }
  const days: number = chore.perDays > 0 ? chore.perDays : 1;
  return times > 1 ? `每 ${days} 天 ${times} 次` : `每 ${days} 天`;
}

export function frequencyShort(freq: string): string {
  if (freq === 'daily') {
    return '每日';
  }
  if (freq === 'weekly') {
    return '每周';
  }
  if (freq === 'monthly') {
    return '每月';
  }
  return '自定义';
}
