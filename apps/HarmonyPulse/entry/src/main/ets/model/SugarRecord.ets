/** Blood sugar record entity + measurement phase definitions. */
export interface SugarRecord {
  id: number;
  value: number;
  phase: number;
  measureTime: number;
  note: string;
  createdAt: number;
}

export enum SugarPhase {
  FASTING = 0,
  AFTER_BREAKFAST = 1,
  BEFORE_LUNCH = 2,
  AFTER_LUNCH = 3,
  BEFORE_DINNER = 4,
  AFTER_DINNER = 5,
  BEFORE_SLEEP = 6
}

export const SUGAR_PHASE_LABELS: string[] = [
  '空腹',
  '早餐后',
  '午餐前',
  '午餐后',
  '晚餐前',
  '晚餐后',
  '睡前'
];

export const SUGAR_PHASE_OPTIONS: number[] = [0, 1, 2, 3, 4, 5, 6];

export function sugarPhaseLabel(phase: number): string {
  if (phase >= 0 && phase < SUGAR_PHASE_LABELS.length) {
    return SUGAR_PHASE_LABELS[phase];
  }
  return '未知';
}

/** Reference text shown as a hint (not a diagnosis). */
export function sugarPhaseRangeText(phase: number): string {
  if (phase === SugarPhase.AFTER_BREAKFAST || phase === SugarPhase.AFTER_LUNCH ||
    phase === SugarPhase.AFTER_DINNER) {
    return '参考：餐后 2 小时 < 7.8 mmol/L';
  }
  return '参考：空腹 3.9 - 6.1 mmol/L';
}

/** True when a value falls in the common reference range for the phase. */
export function isSugarInRange(value: number, phase: number): boolean {
  if (phase === SugarPhase.AFTER_BREAKFAST || phase === SugarPhase.AFTER_LUNCH ||
    phase === SugarPhase.AFTER_DINNER) {
    return value >= 3.9 && value < 7.8;
  }
  return value >= 3.9 && value <= 6.1;
}

export function emptySugarRecord(): SugarRecord {
  return {
    id: 0,
    value: 0,
    phase: SugarPhase.FASTING,
    measureTime: 0,
    note: '',
    createdAt: 0
  };
}
