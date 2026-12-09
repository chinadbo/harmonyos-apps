export interface BrewSession {
  id: number;
  beanId: number;
  method: string;
  dose: number;
  water: number;
  temp: number;
  grind: string;
  ratio: string;
  scoreOverall: number;
  scoreAcid: number;
  scoreSweet: number;
  scoreBitter: number;
  scoreBody: number;
  scoreAftertaste: number;
  flavorTags: string;
  notes: string;
  brewDate: number;
}

// 历史列表 / 统计里使用的展示模型（附带豆子名称）
export interface BrewSessionView extends BrewSession {
  beanName: string;
}

export const SCORE_DIMENSIONS: string[] = ['酸度', '甜感', '苦感', '醇厚度', '余韵'];

export const EMPTY_SESSION: BrewSession = {
  id: 0,
  beanId: 0,
  method: '',
  dose: 0,
  water: 0,
  temp: 0,
  grind: '',
  ratio: '',
  scoreOverall: 0,
  scoreAcid: 0,
  scoreSweet: 0,
  scoreBitter: 0,
  scoreBody: 0,
  scoreAftertaste: 0,
  flavorTags: '[]',
  notes: '',
  brewDate: 0
};

export function scoreArrayOf(session: BrewSession): number[] {
  return [
    session.scoreAcid,
    session.scoreSweet,
    session.scoreBitter,
    session.scoreBody,
    session.scoreAftertaste
  ];
}

export function averageScoreOf(session: BrewSession): number {
  const arr: number[] = scoreArrayOf(session);
  let sum = 0;
  arr.forEach((v: number) => {
    sum += v;
  });
  return sum / arr.length;
}

export function calcRatio(dose: number, water: number): string {
  if (dose <= 0) {
    return '1:0';
  }
  return '1:' + (water / dose).toFixed(1);
}
