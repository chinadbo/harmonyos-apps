export enum CprTarget { ADULT = 0, CHILD = 1, INFANT = 2 }
export enum Severity { CRITICAL = 0, URGENT = 1, MINOR = 2 }

export const CPR_TARGET_LABELS: string[] = ['成人', '儿童', '婴儿'];

export const CPR_TARGET_HINTS: string[] = [
  '双手叠扣压胸骨下半段，深度 5-6cm，频率 100-120 次/分',
  '单手掌根压胸，深度约 5cm（胸廓 1/3）',
  '两指压胸，深度约 4cm（胸廓 1/3）'
];

export const CATEGORY_COLORS: Record<string, string> = {
  '呼吸': '#3B6FB6',
  '出血创伤': '#E5484D',
  '中毒': '#8E6BD6',
  '急症': '#F5A623',
  '意外': '#2E9E6B'
};
