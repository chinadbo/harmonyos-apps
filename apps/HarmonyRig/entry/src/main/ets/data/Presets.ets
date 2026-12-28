export class PresetPart {
  category: string = "";
  name: string = "";
  brand: string = "";
  price: number = 0;
  qty: number = 1;
  tdp: number = 0;
  socket: string = "";
  memGen: string = "";
  formFactor: string = "";
  watt: number = 0;
}

export class Preset {
  name: string = "";
  purpose: string = "";
  budget: number = 0;
  notes: string = "";
  parts: PresetPart[] = [];
}

function p(category: string, name: string, brand: string, price: number, tdp: number = 0, qty: number = 1,
  socket: string = "", memGen: string = "", formFactor: string = "", watt: number = 0): PresetPart {
  const part: PresetPart = new PresetPart();
  part.category = category;
  part.name = name;
  part.brand = brand;
  part.price = price;
  part.qty = qty;
  part.tdp = tdp;
  part.socket = socket;
  part.memGen = memGen;
  part.formFactor = formFactor;
  part.watt = watt;
  return part;
}

function mk(name: string, purpose: string, budget: number, notes: string, parts: PresetPart[]): Preset {
  const preset: Preset = new Preset();
  preset.name = name;
  preset.purpose = purpose;
  preset.budget = budget;
  preset.notes = notes;
  preset.parts = parts;
  return preset;
}

function buildPresets(): Preset[] {
  const list: Preset[] = [];

  list.push(mk("入门游戏主机", "游戏", 6000, "1080p 主流网游与单机，性价比优先", [
    p("CPU", "Ryzen 5 7500F", "AMD", 1099, 65, 1, "AM5"),
    p("主板", "B650M 主板", "华硕", 899, 40, 1, "AM5", "DDR5", "M-ATX"),
    p("内存", "DDR5 16GB×2 6000", "金士顿", 599, 6, 2, "", "DDR5"),
    p("显卡", "RTX 4060 8G", "技嘉", 2199, 115),
    p("存储", "1TB NVMe SSD", "致态", 429, 6),
    p("电源", "650W 金牌", "振华", 499, 0, 1, "", "", "", 650),
    p("机箱", "M-ATX 中塔机箱", "酷冷至尊", 299, 0, 1, "", "", "M-ATX"),
    p("散热", "双塔风冷", "九州风神", 159, 5)
  ]));

  list.push(mk("办公生产力", "办公", 4000, "办公与轻度创作，使用核显", [
    p("CPU", "i5-12400", "Intel", 899, 65, 1, "LGA1700"),
    p("主板", "B760M 主板", "微星", 699, 35, 1, "LGA1700", "DDR4", "M-ATX"),
    p("内存", "DDR4 16GB×2 3200", "光威", 379, 5, 2, "", "DDR4"),
    p("存储", "1TB NVMe SSD", "致态", 429, 6),
    p("电源", "500W 白牌", "航嘉", 279, 0, 1, "", "", "", 500),
    p("机箱", "M-ATX 办公机箱", "先马", 199, 0, 1, "", "", "M-ATX"),
    p("散热", "原装散热器", "Intel", 0, 3)
  ]));

  list.push(mk("视频剪辑主机", "剪辑", 12000, "4K 剪辑与调色，大容量内存与高速存储", [
    p("CPU", "Ryzen 7 9700X", "AMD", 2199, 65, 1, "AM5"),
    p("主板", "B650M 主板", "华硕", 1099, 40, 1, "AM5", "DDR5", "M-ATX"),
    p("内存", "DDR5 32GB×2 6000", "金士顿", 1099, 6, 2, "", "DDR5"),
    p("显卡", "RTX 4070 12G", "技嘉", 4199, 200),
    p("存储", "2TB NVMe SSD", "致态", 899, 8),
    p("电源", "850W 金牌", "振华", 699, 0, 1, "", "", "", 850),
    p("机箱", "ATX 中塔机箱", "追风者", 499, 0, 1, "", "", "ATX"),
    p("散热", "240 一体水冷", "利民", 399, 12)
  ]));

  return list;
}

export const PRESETS: Preset[] = buildPresets();
