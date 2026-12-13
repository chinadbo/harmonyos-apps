export interface BudgetPresetItem {
  space: string
  category: string
  name: string
}

export const BUDGET_PRESETS: BudgetPresetItem[] = [
  { space: '客厅', category: '主材', name: '地砖' },
  { space: '客厅', category: '辅材', name: '瓷砖胶' },
  { space: '客厅', category: '人工', name: '地面铺贴人工' },
  { space: '客厅', category: '家电', name: '电视' },
  { space: '客厅', category: '软装', name: '沙发' },

  { space: '主卧', category: '主材', name: '木地板' },
  { space: '主卧', category: '辅材', name: '踢脚线' },
  { space: '主卧', category: '人工', name: '木地板铺装人工' },
  { space: '主卧', category: '家电', name: '空调挂机' },
  { space: '主卧', category: '软装', name: '双人床' },

  { space: '次卧', category: '主材', name: '木地板' },
  { space: '次卧', category: '辅材', name: '防潮垫' },
  { space: '次卧', category: '人工', name: '木地板铺装人工' },
  { space: '次卧', category: '家电', name: '空调挂机' },
  { space: '次卧', category: '软装', name: '单人床' },

  { space: '厨房', category: '主材', name: '橱柜' },
  { space: '厨房', category: '辅材', name: '瓷砖胶' },
  { space: '厨房', category: '人工', name: '橱柜安装人工' },
  { space: '厨房', category: '家电', name: '油烟机' },
  { space: '厨房', category: '软装', name: '厨房收纳拉篮' },

  { space: '卫生间', category: '主材', name: '马桶' },
  { space: '卫生间', category: '辅材', name: '防水涂料' },
  { space: '卫生间', category: '人工', name: '洁具安装人工' },
  { space: '卫生间', category: '家电', name: '热水器' },
  { space: '卫生间', category: '软装', name: '浴帘及五金' },

  { space: '阳台', category: '主材', name: '阳台地砖' },
  { space: '阳台', category: '辅材', name: '防水涂料' },
  { space: '阳台', category: '人工', name: '阳台铺贴人工' },
  { space: '阳台', category: '家电', name: '洗衣机' },
  { space: '阳台', category: '软装', name: '晾衣架' },

  { space: '全屋', category: '主材', name: '乳胶漆' },
  { space: '全屋', category: '辅材', name: '电线电缆' },
  { space: '全屋', category: '人工', name: '瓦工人工' },
  { space: '全屋', category: '家电', name: '中央空调' },
  { space: '全屋', category: '软装', name: '全屋窗帘' }
]
