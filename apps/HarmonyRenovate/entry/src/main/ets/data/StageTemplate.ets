export interface StageTemplateItem {
  name: string
  days: number
  budgetRatio: number
}

export const STAGE_TEMPLATES: StageTemplateItem[] = [
  { name: '拆改', days: 3, budgetRatio: 0.03 },
  { name: '水电', days: 7, budgetRatio: 0.12 },
  { name: '防水', days: 3, budgetRatio: 0.04 },
  { name: '瓦工', days: 12, budgetRatio: 0.18 },
  { name: '木工', days: 10, budgetRatio: 0.15 },
  { name: '油漆', days: 8, budgetRatio: 0.10 },
  { name: '橱柜', days: 5, budgetRatio: 0.12 },
  { name: '地板', days: 4, budgetRatio: 0.10 },
  { name: '门', days: 3, budgetRatio: 0.06 },
  { name: '灯具', days: 2, budgetRatio: 0.04 },
  { name: '保洁', days: 1, budgetRatio: 0.06 }
]
