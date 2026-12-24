import { StitchTerm, ChartSymbol } from "../model/StitchTerm";

export const STITCH_TERMS: StitchTerm[] = [
  // 起针法
  { code: "CO", name: "长尾起针", category: "起针法", desc: "用拇指与食指挂线绕出一排有弹性的起针边。" },
  { code: "CCO", name: "麻花起针", category: "起针法", desc: "在起针边每两针之间再挑拧一针，形成厚实耐用的起针。" },
  { code: "MR", name: "环形起针", category: "起针法", desc: "钩针在绕圈线圈上起针并收紧，常用于玩偶的圆形起头。" },
  { code: "CH", name: "锁针起链", category: "起针法", desc: "通过连续绕线拉出锁针形成链状起针，多用于钩针作品。" },
  { code: "TCO", name: "管状起针", category: "起针法", desc: "用废线辅助起出双层中空边，适合罗纹口与袜口。" },

  // 基本针
  { code: "K", name: "下针", category: "基本针", desc: "针从正面插入左针线圈前方，绕线向后拉出。" },
  { code: "P", name: "上针", category: "基本针", desc: "针从线圈前方插入，绕线向前拉出形成凸起横纹。" },
  { code: "YO", name: "空针", category: "基本针", desc: "将线绕到针上形成新线圈，同时制造镂空孔洞。" },
  { code: "K1tbl", name: "扭针", category: "基本针", desc: "从线圈后半侧入针织下针，使针目扭紧不易斜。" },
  { code: "P1tbl", name: "上扭针", category: "基本针", desc: "从线圈后半侧入针织上针，常用于扭针罗纹边缘。" },
  { code: "SL", name: "滑针", category: "基本针", desc: "不织直接把左针线圈原样移到右针上。" },
  { code: "PU", name: "挑针", category: "基本针", desc: "沿已有边缘的针目或行间隙挑出新的线圈。" },

  // 加减针
  { code: "K2tog", name: "左上二并针", category: "加减针", desc: "两针一起织下针，减一针并向左倾斜。" },
  { code: "SSK", name: "右上二并针", category: "加减针", desc: "两针分别滑下再一起织下针，减一针并向右倾斜。" },
  { code: "M1L", name: "左加针", category: "加减针", desc: "挑起两针之间的横线向后扭织下针，加针向左倾斜。" },
  { code: "M1R", name: "右加针", category: "加减针", desc: "挑起两针之间的横线向前扭织下针，加针向右倾斜。" },
  { code: "CDD", name: "三并针", category: "加减针", desc: "三针一起并成一针，中心减针常用于叶形花样。" },
  { code: "K3tog", name: "左上三并针", category: "加减针", desc: "三针一起织下针，一次减两针并向左倾斜。" },
  { code: "SSP", name: "右上三并针", category: "加减针", desc: "三针分别滑下后再一起织上针，一次减两针。" },

  // 收针
  { code: "BO", name: "平收", category: "收针", desc: "逐针织两针并把前一针套过，形成平整不可弹的收边。" },
  { code: "W&T", name: "引退收针", category: "收针", desc: "绕线旋转往返编织，用于形成斜肩或弧形的引退针。" },
  { code: "BO3", name: "三针收针", category: "收针", desc: "三并针后把右针前一针套过，常用于扣眼和装饰边。" },
  { code: "BOE", name: "弹性收针", category: "收针", desc: "边织边加绕线或使用大针号收边，保持收口有弹性。" },

  // 花样
  { code: "C4F", name: "麻花 C4F", category: "花样", desc: "前两针移至麻花针置于前方，织后两针再织麻花针上的针。" },
  { code: "C4B", name: "麻花 C4B", category: "花样", desc: "前两针移至麻花针置于后方，织后两针再织麻花针上的针。" },
  { code: "C6F", name: "麻花 C6F", category: "花样", desc: "前三针移至麻花针置于前方，织后三针再织麻花针上的针。" },
  { code: "LACE", name: "蕾丝网眼", category: "花样", desc: "以空针与并针组合形成透空网眼花纹。" },
  { code: "MOSS", name: "桂花针", category: "花样", desc: "每行上下针交错并逐行换针，形成颗粒状凹凸纹理。" },
  { code: "RIB1x1", name: "罗纹 1x1", category: "花样", desc: "一针下针一针上针交替编织，形成弹性纵向条纹。" },
  { code: "TWRIB", name: "扭针罗纹", category: "花样", desc: "下针织扭针、上针正常织，罗纹更紧致立体。" },
  { code: "FISH", name: "鱼骨针", category: "花样", desc: "两行一组的交叉挂针，形成人字形鱼骨纹路。" },

  // 钩针
  { code: "sc", name: "短针", category: "钩针", desc: "钩针插入针目，绕线拉出后再绕线穿过两个线圈。" },
  { code: "hdc", name: "中长针", category: "钩针", desc: "先绕线一次，插入针目拉出后绕线一次穿过三个线圈。" },
  { code: "dc", name: "长针", category: "钩针", desc: "先绕线一次，插入拉出后分两次绕线穿过线圈。" },
  { code: "tr", name: "长长针", category: "钩针", desc: "先绕线两次，插入拉出后分三次绕线穿过线圈。" },
  { code: "slip", name: "引拔", category: "钩针", desc: "插入针目绕线拉出并直接穿过钩针上的线圈，用于连接。" },
  { code: "puff", name: "枣形针", category: "钩针", desc: "同一针目反复拉出多个线圈后一次性合并成枣形。" },
  { code: "picot", name: "狗牙针", category: "钩针", desc: "钩三针锁针后引拔回起点形成小环装饰边。" },
  { code: "PC", name: "爆米花针", category: "钩针", desc: "同一针目钩多针长针后抽出钩针穿入第一针并锁紧成球。" }
];

export const CHART_SYMBOLS: ChartSymbol[] = [
  { code: "K", glyph: "▤", name: "下针", color: "#3B6FB6" },
  { code: "P", glyph: "－", name: "上针", color: "#7A4E2D" },
  { code: "O", glyph: "○", name: "空针", color: "#C0392B" },
  { code: "A", glyph: "＋", name: "加针", color: "#2E9E6B" },
  { code: "D", glyph: "∧", name: "减针", color: "#E5484D" },
  { code: "C", glyph: "⋈", name: "麻花", color: "#7A52AA" },
  { code: " ", glyph: "·", name: "空白", color: "#DCE3EA" }
];
