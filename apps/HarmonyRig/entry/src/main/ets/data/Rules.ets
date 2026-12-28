export interface RuleDoc {
  title: string;
  detail: string;
}

export const RULES: RuleDoc[] = [
  { title: "CPU 插槽匹配", detail: "CPU 的插槽型号必须与主板插槽一致" },
  { title: "内存代际匹配", detail: "内存的 DDR 代际必须与主板支持的内存代际一致" },
  { title: "板型不超机箱", detail: "主板板型不得大于机箱支持的最大板型（ITX < M-ATX < ATX < E-ATX）" },
  { title: "电源功率充足", detail: "电源额定功率不得低于整机估算功耗，建议留 1.3 倍以上余量" },
  { title: "关键部件齐全", detail: "CPU / 主板 / 内存 / 存储 / 电源 / 机箱 缺一不可" },
  { title: "预算不超支", detail: "全部部件合计金额不应超过配置单预算" },
  { title: "用途与显卡匹配", detail: "游戏与剪辑用途需要独立显卡，无显卡时请确认使用核显" }
];
