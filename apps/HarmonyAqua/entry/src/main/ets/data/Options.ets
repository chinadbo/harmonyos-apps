export class Options {
  static readonly TANK_TYPES: string[] = ["淡水", "草缸", "海水", "虾缸"];
  static readonly FILTER_TYPES: string[] = ["上滤", "瀑布过滤", "外挂桶", "底滤", "海绵过滤器（水妖精）", "无过滤"];
  static readonly SUBSTRATES: string[] = ["裸缸", "河砂", "水草泥", "珊瑚砂", "火山石", "砾石"];
  static readonly FISH_STATUSES: string[] = ["在缸", "隔离", "死亡", "转让"];
  static readonly MAINT_KINDS: string[] = ["换水", "洗滤棉", "清底沙", "修剪水草", "除藻", "加硝化菌", "测水", "其他"];
  static readonly SPECIES_GROUPS: string[] = ["灯鱼", "慈鲷", "鲤科", "卵胎生", "虾", "螺", "水草", "其他"];
  static readonly WATER_TYPES: string[] = ["淡水", "汽水", "海水"];

  static waterTypeOf(tankType: string): string {
    return tankType === "海水" ? "海水" : "淡水";
  }

  static typeColor(type: string): string {
    if (type === "淡水") {
      return "#17A2B8";
    }
    if (type === "草缸") {
      return "#2E9E6B";
    }
    if (type === "海水") {
      return "#0B6E8A";
    }
    if (type === "虾缸") {
      return "#D98C1F";
    }
    return "#7A8A99";
  }

  static statusColor(status: string): string {
    if (status === "在缸") {
      return "#2E9E6B";
    }
    if (status === "隔离") {
      return "#D98C1F";
    }
    if (status === "死亡") {
      return "#E5484D";
    }
    if (status === "转让") {
      return "#7A8A99";
    }
    return "#7A8A99";
  }

  static maintainIcon(kind: string): string {
    if (kind === "换水") {
      return "水";
    }
    if (kind === "洗滤棉") {
      return "滤";
    }
    if (kind === "清底沙") {
      return "沙";
    }
    if (kind === "修剪水草") {
      return "草";
    }
    if (kind === "除藻") {
      return "藻";
    }
    if (kind === "加硝化菌") {
      return "菌";
    }
    if (kind === "测水") {
      return "测";
    }
    return "·";
  }

  static temperText(t: number): string {
    if (t === 1) {
      return "温和";
    }
    if (t === 2) {
      return "领地";
    }
    if (t === 3) {
      return "掠食";
    }
    return "未知";
  }

  static difficultyText(d: number): string {
    if (d === 1) {
      return "入门";
    }
    if (d === 2) {
      return "容易";
    }
    if (d === 3) {
      return "中等";
    }
    if (d === 4) {
      return "较难";
    }
    if (d === 5) {
      return "进阶";
    }
    return "未知";
  }

  static levelText(l: number): string {
    if (l === 0) {
      return "可混养";
    }
    if (l === 1) {
      return "需注意";
    }
    if (l === 2) {
      return "不建议";
    }
    return "未知";
  }
}
