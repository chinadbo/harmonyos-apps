export interface BudgetPresetItem {
  category: string;
  name: string;
  ratio: number;
  note: string;
}

export const BUDGET_PRESETS: BudgetPresetItem[] = [
  { category: '场地', name: '婚宴场地', ratio: 18, note: '场地租赁、草坪仪式与仪式堂费用' },
  { category: '餐饮', name: '婚宴餐饮', ratio: 25, note: '婚宴桌餐、酒水饮料与服务费' },
  { category: '婚纱礼服', name: '婚纱礼服', ratio: 12, note: '主纱、敬酒服、西装与伴娘服' },
  { category: '婚纱摄影', name: '婚纱摄影', ratio: 12, note: '婚纱照拍摄、相册与婚礼跟拍' },
  { category: '婚庆布置', name: '婚庆布置', ratio: 10, note: '花艺、舞台、灯光与迎宾区布置' },
  { category: '司仪主持', name: '司仪主持', ratio: 6, note: '司仪、督导与仪式执行团队' },
  { category: '喜糖喜帖', name: '喜糖喜帖', ratio: 5, note: '喜糖、喜帖、伴手礼与回礼' },
  { category: '蜜月旅行', name: '蜜月旅行', ratio: 8, note: '蜜月机票、酒店与当地行程' },
  { category: '其他', name: '其他杂项', ratio: 4, note: '婚车、证件、应急与不可预见支出' }
];
