export interface AidStep {
  title: string;
  detail: string;
  warn: string;
}

export interface AidScene {
  id: string;
  name: string;
  emoji: string;
  category: string;
  severity: number;
  summary: string;
  keywords: string[];
  symptoms: string[];
  steps: AidStep[];
  taboos: string[];
  callNote: string;
}

export const CATEGORY_ALL: string = '全部';
export const CATEGORY_LIST: string[] = ['呼吸', '出血创伤', '中毒', '急症', '意外'];
export const SEVERITY_LABELS: string[] = ['危及生命', '需就医', '可自行处理'];
export const SEVERITY_COLORS: string[] = ['#E5484D', '#F5A623', '#2E9E6B'];
