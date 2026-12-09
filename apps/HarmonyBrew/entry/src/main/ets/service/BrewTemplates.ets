import { BrewStepPlan, makePlan, cloneStepPlans } from '../model/BrewStep';

export interface BrewTemplate {
  method: string;
  subtitle: string;
  dose: number;
  water: number;
  temp: number;
  grind: string;
  steps: BrewStepPlan[];
}

export const BREW_TEMPLATES: BrewTemplate[] = [
  {
    method: 'V60',
    subtitle: '锥形滤杯 · 层次明亮 · 酸质清晰',
    dose: 15,
    water: 250,
    temp: 92,
    grind: '中细（白砂糖）',
    steps: [
      makePlan('闷蒸', 30, 40, 1),
      makePlan('第一段注水', 30, 60, 2),
      makePlan('第二段注水', 30, 70, 3),
      makePlan('第三段注水', 30, 80, 4)
    ]
  },
  {
    method: '法压壶',
    subtitle: '浸泡式 · 醇厚饱满 · 油脂丰富',
    dose: 30,
    water: 450,
    temp: 94,
    grind: '粗（海盐）',
    steps: [
      makePlan('注水搅拌', 40, 450, 1),
      makePlan('静置浸泡', 210, 0, 2),
      makePlan('压滤出液', 30, 0, 3)
    ]
  },
  {
    method: '聪明杯',
    subtitle: '浸泡式滤杯 · 干净平衡 · 容错率高',
    dose: 20,
    water: 300,
    temp: 92,
    grind: '中粗',
    steps: [
      makePlan('注水', 40, 300, 1),
      makePlan('静置浸泡', 120, 0, 2),
      makePlan('释出滤液', 40, 0, 3)
    ]
  },
  {
    method: '摩卡壶',
    subtitle: '意式壶 · 浓缩强劲 · 焦糖尾韵',
    dose: 18,
    water: 150,
    temp: 100,
    grind: '细（面粉）',
    steps: [
      makePlan('注水入壶', 40, 150, 1),
      makePlan('加热出液', 110, 0, 2),
      makePlan('收尾离火', 20, 0, 3)
    ]
  }
];

export const METHOD_OPTIONS: string[] = ['V60', '法压壶', '聪明杯', '摩卡壶'];

export function findTemplate(method: string): BrewTemplate {
  for (let i = 0; i < BREW_TEMPLATES.length; i++) {
    if (BREW_TEMPLATES[i].method === method) {
      return BREW_TEMPLATES[i];
    }
  }
  return BREW_TEMPLATES[0];
}

export function templateSteps(method: string): BrewStepPlan[] {
  return cloneStepPlans(findTemplate(method).steps);
}
