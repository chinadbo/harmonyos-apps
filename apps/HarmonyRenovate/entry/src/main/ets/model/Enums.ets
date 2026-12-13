export enum StageStatus {
  NOT_STARTED = 0,
  IN_PROGRESS = 1,
  ACCEPTED = 2
}

export enum MaterialStatus {
  TODO = 0,
  ORDERED = 1,
  ARRIVED = 2,
  INSTALLED = 3
}

export const SPACES: string[] = ["客厅", "主卧", "次卧", "厨房", "卫生间", "阳台", "全屋"]

export const BUDGET_CATEGORIES: string[] = ["主材", "辅材", "人工", "家电", "软装"]

export const MATERIAL_STATUS_LABELS: string[] = ["待采购", "已下单", "已到货", "已安装"]
