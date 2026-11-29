/**
 * AHA blood pressure classification. Pure functions, no side effects.
 * A reading is graded by the higher of the systolic / diastolic category.
 */
export enum BpLevel {
  NORMAL = 0,
  ELEVATED = 1,
  STAGE1 = 2,
  STAGE2 = 3,
  CRISIS = 4
}

export interface GradeResult {
  level: BpLevel;
  label: string;
  shortLabel: string;
  color: string;
  advice: string;
}

export const BP_LEVELS: BpLevel[] = [
  BpLevel.NORMAL,
  BpLevel.ELEVATED,
  BpLevel.STAGE1,
  BpLevel.STAGE2,
  BpLevel.CRISIS
];

export class BpGrader {
  static grade(systolic: number, diastolic: number): GradeResult {
    if (systolic > 180 || diastolic > 120) {
      return {
        level: BpLevel.CRISIS,
        label: '高血压危机',
        shortLabel: '危机',
        color: '#B71C1C',
        advice: '血压极高，建议立即就医或联系急救。'
      };
    }
    if (systolic >= 140 || diastolic >= 90) {
      return {
        level: BpLevel.STAGE2,
        label: '2 级高血压',
        shortLabel: '2期',
        color: '#F44336',
        advice: '血压偏高，请规律监测并咨询医生调整管理方案。'
      };
    }
    if (systolic >= 130 || diastolic >= 80) {
      return {
        level: BpLevel.STAGE1,
        label: '1 级高血压',
        shortLabel: '1期',
        color: '#FF9800',
        advice: '血压偏高，注意低盐饮食、规律作息并持续记录。'
      };
    }
    if (systolic >= 120) {
      return {
        level: BpLevel.ELEVATED,
        label: '血压升高',
        shortLabel: '升高',
        color: '#8BC34A',
        advice: '处于升高区间，请保持健康的生活方式。'
      };
    }
    return {
      level: BpLevel.NORMAL,
      label: '血压正常',
      shortLabel: '正常',
      color: '#4CAF50',
      advice: '血压正常，继续保持良好的生活习惯。'
    };
  }

  static isControlled(systolic: number, diastolic: number): boolean {
    return systolic < 140 && diastolic < 90;
  }

  static labelOf(level: BpLevel): string {
    switch (level) {
      case BpLevel.NORMAL:
        return '正常';
      case BpLevel.ELEVATED:
        return '升高';
      case BpLevel.STAGE1:
        return '1 期';
      case BpLevel.STAGE2:
        return '2 期';
      case BpLevel.CRISIS:
        return '危机';
      default:
        return '未知';
    }
  }

  static colorOf(level: BpLevel): string {
    switch (level) {
      case BpLevel.NORMAL:
        return '#4CAF50';
      case BpLevel.ELEVATED:
        return '#8BC34A';
      case BpLevel.STAGE1:
        return '#FF9800';
      case BpLevel.STAGE2:
        return '#F44336';
      case BpLevel.CRISIS:
        return '#B71C1C';
      default:
        return '#9CA3AF';
    }
  }
}
