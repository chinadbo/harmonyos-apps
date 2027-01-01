export interface SpeciesItem {
  id: string;
  name: string;
  latin: string;
  group: string;
  waterType: string;
  adultCm: number;
  minTankL: number;
  tempMin: number;
  tempMax: number;
  phMin: number;
  phMax: number;
  ghMin: number;
  ghMax: number;
  temper: number;
  difficulty: number;
  tip: string;
  desc: string;
}

export const SPECIES: SpeciesItem[] = [
  {
    id: "s01", name: "孔雀鱼", latin: "Poecilia reticulata", group: "卵胎生", waterType: "淡水",
    adultCm: 4, minTankL: 20, tempMin: 22, tempMax: 28, phMin: 6.8, phMax: 8.0,
    ghMin: 8, ghMax: 15, temper: 1, difficulty: 1,
    tip: "皮实好养适合新手，繁殖快需控制数量，避免与大型掠食鱼混养",
    desc: "最常见的热带观赏鱼之一，尾鳍色彩绚丽、品种繁多，适应力强、繁殖容易，是新手入门首选。"
  },
  {
    id: "s02", name: "宝莲灯", latin: "Paracheirodon axelrodi", group: "灯鱼", waterType: "淡水",
    adultCm: 4, minTankL: 40, tempMin: 23, tempMax: 27, phMin: 5.5, phMax: 7.0,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 2,
    tip: "喜弱酸性软水，成群游动更出彩，避免与大口径鱼混养",
    desc: "体侧红蓝双色纵带艳而不俗，是草缸群游经典种，对水质与温度波动较敏感，需稳定弱酸软水环境。"
  },
  {
    id: "s03", name: "红绿灯", latin: "Paracheirodon innesi", group: "灯鱼", waterType: "淡水",
    adultCm: 4, minTankL: 40, tempMin: 22, tempMax: 26, phMin: 5.5, phMax: 7.0,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 2,
    tip: "性情温和群游，喜欢偏酸软水，新手注意温度别过高",
    desc: "通体红蓝霓虹色带，是历史最悠久的热带灯鱼之一，成群在草缸中游动极具观赏性，适合中小型社区缸。"
  },
  {
    id: "s04", name: "红鼻剪刀", latin: "Hemigrammus bleheri", group: "灯鱼", waterType: "淡水",
    adultCm: 5, minTankL: 60, tempMin: 24, tempMax: 28, phMin: 5.5, phMax: 7.0,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 2,
    tip: "群游性极强，建议六条以上同养，避免与抢食快的鱼混养",
    desc: "头部鲜红如酒糟鼻，尾鳍有黑白条纹，群游时整齐划一，是草缸造景的经典群游鱼，需要足够长度游动空间。"
  },
  {
    id: "s05", name: "三角灯", latin: "Trigonostigma heteromorpha", group: "灯鱼", waterType: "淡水",
    adultCm: 4, minTankL: 40, tempMin: 23, tempMax: 28, phMin: 5.5, phMax: 7.0,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 1,
    tip: "温和易养，喜欢有遮蔽的水草环境，适合混养灯鱼与鼠鱼",
    desc: "体侧有标志性的黑色三角斑，体色带橙红光泽，性情温和、皮实耐养，适合草缸或水草造景的中层群游。"
  },
  {
    id: "s06", name: "斑马鱼", latin: "Danio rerio", group: "鲤科", waterType: "淡水",
    adultCm: 5, minTankL: 40, tempMin: 18, tempMax: 26, phMin: 6.5, phMax: 7.5,
    ghMin: 5, ghMax: 12, temper: 1, difficulty: 1,
    tip: "活力强耐低温，几乎不挑水质，注意防跳缸",
    desc: "体侧带蓝白相间横纹，游动迅速活泼，耐受范围广、饲养极容易，也常用于科学实验，是新手入门经典鱼种。"
  },
  {
    id: "s07", name: "珍珠马甲", latin: "Trichopodus leerii", group: "其他", waterType: "淡水",
    adultCm: 10, minTankL: 100, tempMin: 25, tempMax: 30, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 1, difficulty: 2,
    tip: "体表珍珠斑需温暖水温，避免与爱咬鳍的虎皮鱼混养",
    desc: "全身布满珍珠般的银色斑点，喉部带红色，雄鱼体色更艳丽，性情温和但胆小，适合安静的大型水草缸。"
  },
  {
    id: "s08", name: "斗鱼", latin: "Betta splendens", group: "其他", waterType: "淡水",
    adultCm: 6, minTankL: 20, tempMin: 24, tempMax: 30, phMin: 6.5, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 2, difficulty: 1,
    tip: "公鱼同缸会打架，需单独或隔养，避免与爱咬鳍鱼混养",
    desc: "以夸张的鳍形与浓郁体色著称，缓流浅水环境最适宜，耐低氧，可单养在小缸中，是极具人气的桌面观赏鱼。"
  },
  {
    id: "s09", name: "金鱼", latin: "Carassius auratus", group: "鲤科", waterType: "淡水",
    adultCm: 20, minTankL: 120, tempMin: 18, tempMax: 24, phMin: 6.5, phMax: 8.0,
    ghMin: 5, ghMax: 15, temper: 1, difficulty: 1,
    tip: "冷水鱼怕高温，排出量大需强过滤，避免与热带鱼同缸",
    desc: "传统观赏鱼，品种繁多，圆润体态与飘逸尾鳍受人喜爱，耐寒耐粗养，但排泄量较大，需要较大水体与良好过滤。"
  },
  {
    id: "s10", name: "锦鲤", latin: "Cyprinus carpio", group: "鲤科", waterType: "淡水",
    adultCm: 50, minTankL: 500, tempMin: 18, tempMax: 26, phMin: 6.5, phMax: 8.0,
    ghMin: 6, ghMax: 15, temper: 1, difficulty: 2,
    tip: "体型巨大适合池塘，室内需超大缸，切忌小缸饲养",
    desc: "大型观赏鲤，体色红白黑斑纹多变，生命力强、寓意吉祥，需要宽敞水体与强过滤，多养于庭院池塘。"
  },
  {
    id: "s11", name: "月光鱼", latin: "Xiphophorus maculatus", group: "卵胎生", waterType: "淡水",
    adultCm: 6, minTankL: 40, tempMin: 22, tempMax: 28, phMin: 7.0, phMax: 8.0,
    ghMin: 8, ghMax: 15, temper: 1, difficulty: 1,
    tip: "温和好养易繁殖，适合新手，避免与掠食性鱼混养",
    desc: "体型小巧、体色柔和，有红、黄、蓝等多种品系，性情温顺且繁殖容易，喜微碱性硬水，是入门卵胎生鱼类。"
  },
  {
    id: "s12", name: "玛丽鱼", latin: "Poecilia latipinna", group: "卵胎生", waterType: "淡水",
    adultCm: 8, minTankL: 60, tempMin: 24, tempMax: 28, phMin: 7.2, phMax: 8.2,
    ghMin: 8, ghMax: 18, temper: 1, difficulty: 1,
    tip: "喜偏硬微碱水质，耐盐性较好，注意避免水温骤降",
    desc: "体格健壮，有黑、白、金等多种颜色，能啃食部分藻类，适应力强且繁殖快，适合新手饲养的卵胎生鱼种。"
  },
  {
    id: "s13", name: "红剑", latin: "Xiphophorus hellerii", group: "卵胎生", waterType: "淡水",
    adultCm: 12, minTankL: 100, tempMin: 22, tempMax: 28, phMin: 7.0, phMax: 8.0,
    ghMin: 8, ghMax: 15, temper: 1, difficulty: 1,
    tip: "公鱼较长剑尾可能被咬，避免与虎皮、斗鱼等混养",
    desc: "雄鱼尾鳍下叶延伸成剑状，体色鲜红醒目，性格活泼好动，繁殖容易，喜硬水偏碱，是经典的中型卵胎生观赏鱼。"
  },
  {
    id: "s14", name: "黑尾大勾", latin: "Moenkhausia costae", group: "灯鱼", waterType: "淡水",
    adultCm: 6, minTankL: 60, tempMin: 22, tempMax: 28, phMin: 5.8, phMax: 7.2,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 1,
    tip: "群游效果佳，建议多条同养，适合与温和鱼混养",
    desc: "体侧银亮，尾柄有醒目的黑色大斑，臀鳍带黄色，游动活跃、群游意识强，是草缸中大型群游灯鱼的优选。"
  },
  {
    id: "s15", name: "银屏灯", latin: "Moenkhausia sanctaefilomenae", group: "灯鱼", waterType: "淡水",
    adultCm: 6, minTankL: 60, tempMin: 22, tempMax: 28, phMin: 5.8, phMax: 7.2,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 1,
    tip: "皮实好养，群游性强，建议六条以上成群饲养",
    desc: "体表银白似镜，尾柄有黑斑，眼部上方带红圈，身体线条简洁大方，性情温和、适应力强，适合社区草缸群养。"
  },
  {
    id: "s16", name: "柠檬灯", latin: "Hyphessobrycon pulchripinnis", group: "灯鱼", waterType: "淡水",
    adultCm: 5, minTankL: 50, tempMin: 23, tempMax: 28, phMin: 5.5, phMax: 7.0,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 1,
    tip: "性情温和易养，体色随水质变化，避免惊扰与强光刺激",
    desc: "体色呈半透明柠檬黄色，背鳍与臀鳍边缘带黑黄相间点缀，体态小巧优雅，适合水草缸中成小群饲养。"
  },
  {
    id: "s17", name: "蓝眼灯", latin: "Pseudomugil furcatus", group: "灯鱼", waterType: "淡水",
    adultCm: 4, minTankL: 40, tempMin: 23, tempMax: 28, phMin: 6.5, phMax: 7.8,
    ghMin: 4, ghMax: 12, temper: 1, difficulty: 2,
    tip: "喜缓流与略有硬度水，发情雄鱼有攻击性，注意混养密度",
    desc: "眼部泛蓝光，背鳍与臀鳍带黄红边，游姿活泼灵动，适合小型造景缸，对水质稳定有一定要求。"
  },
  {
    id: "s18", name: "鼠鱼", latin: "Corydoras paleatus", group: "其他", waterType: "淡水",
    adultCm: 6, minTankL: 60, tempMin: 20, tempMax: 26, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 12, temper: 1, difficulty: 1,
    tip: "性情温和群居，需沙质底床，避免与底栖争斗型鱼混养",
    desc: "底栖性鱼类，体表有斑驳花纹，嘴边具须，喜成群活动在缸底觅食残饵，性格温顺、十分可爱，是清理缸底的好帮手。"
  },
  {
    id: "s19", name: "熊猫鼠", latin: "Corydoras panda", group: "其他", waterType: "淡水",
    adultCm: 5, minTankL: 50, tempMin: 22, tempMax: 26, phMin: 6.0, phMax: 7.4,
    ghMin: 2, ghMax: 10, temper: 1, difficulty: 1,
    tip: "温和胆小建议群养，底部留沙，避免与躁动鱼混养",
    desc: "头部与尾柄有黑斑，体色黄白，模样酷似熊猫，是最受喜爱的小型鼠鱼之一，喜欢在沙底翻找食物，适合草缸底层。"
  },
  {
    id: "s20", name: "小精灵鱼", latin: "Otocinclus vittatus", group: "其他", waterType: "淡水",
    adultCm: 4, minTankL: 40, tempMin: 22, tempMax: 28, phMin: 6.0, phMax: 7.5,
    ghMin: 2, ghMax: 10, temper: 1, difficulty: 2,
    tip: "擅长清理藻类，需有藻源或藻片，避免与掠食鱼混养",
    desc: "体型纤细的小型底栖鱼，常用口盘啃食缸壁和叶片上的藻类，性情温和，是水草缸中优秀的除藻帮手。"
  },
  {
    id: "s21", name: "胡子异型", latin: "Ancistrus sp.", group: "其他", waterType: "淡水",
    adultCm: 12, minTankL: 100, tempMin: 24, tempMax: 28, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 12, temper: 1, difficulty: 2,
    tip: "雄鱼头部有胡子，需沉木与躲避物，别与大型掠食鱼混养",
    desc: "体表布满骨板，雄鱼口鼻处长有分叉的肉质触须，善于啃食藻类与沉木表层，需较大水体与充足躲藏空间。"
  },
  {
    id: "s22", name: "七彩神仙", latin: "Symphysodon discus", group: "慈鲷", waterType: "淡水",
    adultCm: 15, minTankL: 200, tempMin: 28, tempMax: 31, phMin: 5.5, phMax: 6.8,
    ghMin: 1, ghMax: 6, temper: 1, difficulty: 4,
    tip: "高温软酸水要求高，建议单独群养，水质不稳易生病",
    desc: "圆盘状体形配以绚丽的花纹，被誉为热带鱼之王，对水温与水质要求苛刻，需要高温、极软偏酸水与稳定护理。"
  },
  {
    id: "s23", name: "燕鱼", latin: "Pterophyllum scalare", group: "慈鲷", waterType: "淡水",
    adultCm: 15, minTankL: 150, tempMin: 24, tempMax: 28, phMin: 6.0, phMax: 7.4,
    ghMin: 2, ghMax: 8, temper: 2, difficulty: 2,
    tip: "体型高长需深缸，成鱼可能啄食小灯鱼，注意搭配",
    desc: "侧扁的菱形身材配高耸背鳍与臀鳍，游姿优雅，可群养于大型水草缸，但需预留充足水体深度，避免与小型鱼混养。"
  },
  {
    id: "s24", name: "荷兰凤凰", latin: "Mikrogeophagus ramirezi", group: "慈鲷", waterType: "淡水",
    adultCm: 7, minTankL: 80, tempMin: 25, tempMax: 29, phMin: 5.0, phMax: 6.5,
    ghMin: 1, ghMax: 6, temper: 2, difficulty: 3,
    tip: "喜高温软酸水，繁殖期有领地意识，需躲避与细沙底",
    desc: "体色鲜蓝并点缀红斑，体型小巧华美，是受欢迎的南美短鲷，对水质水温较挑剔，需要稳定的软酸水环境。"
  },
  {
    id: "s25", name: "波子鱼", latin: "Papiliochromis altispinosa", group: "慈鲷", waterType: "淡水",
    adultCm: 7, minTankL: 80, tempMin: 24, tempMax: 28, phMin: 5.5, phMax: 7.0,
    ghMin: 1, ghMax: 6, temper: 2, difficulty: 2,
    tip: "性格略温和但有领地性，需躲避物，避免与躁动鱼同缸",
    desc: "体态圆润娇小，体侧泛蓝银光泽，背鳍高扬，喜欢在细沙底觅食，性情略具领地性，适合安静的小型草缸。"
  },
  {
    id: "s26", name: "红肚凤凰", latin: "Pelvicachromis pulcher", group: "慈鲷", waterType: "淡水",
    adultCm: 9, minTankL: 100, tempMin: 24, tempMax: 27, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 2, difficulty: 2,
    tip: "繁殖期配对护幼较凶，其他鱼需避让，提供洞穴躲避",
    desc: "体侧带黑斑，腹部与鳍缘泛红紫色，是产自非洲的小型慈鲷，喜欢洞穴繁殖，性情较温和但有领域意识。"
  },
  {
    id: "s27", name: "罗汉鱼", latin: "Heros efasciatus", group: "慈鲷", waterType: "淡水",
    adultCm: 30, minTankL: 300, tempMin: 26, tempMax: 30, phMin: 6.0, phMax: 7.5,
    ghMin: 6, ghMax: 15, temper: 2, difficulty: 3,
    tip: "凶猛护域单养佳，需大缸与强过滤，水流要足",
    desc: "头部隆起如寿星，体色红艳带珠点，性格凶猛有领域意识，适合单独饲养或配大型鱼，需要宽敞水体与强大过滤。"
  },
  {
    id: "s28", name: "地图鱼", latin: "Astronotus ocellatus", group: "慈鲷", waterType: "淡水",
    adultCm: 30, minTankL: 400, tempMin: 24, tempMax: 28, phMin: 6.0, phMax: 7.5,
    ghMin: 6, ghMax: 15, temper: 3, difficulty: 2,
    tip: "大型掠食，会吞食小鱼，只与同体量鱼混养，排泄量大",
    desc: "体侧有不规则橙红斑纹如地图，性情凶猛且贪食，成长迅速，需要大水体与强过滤，能满足其捕食本性与空间需求。"
  },
  {
    id: "s29", name: "龙鱼", latin: "Scleropages formosus", group: "其他", waterType: "淡水",
    adultCm: 60, minTankL: 800, tempMin: 24, tempMax: 30, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 3, difficulty: 4,
    tip: "大型掠食，只与同体量鱼混养，小灯鱼会被吃光",
    desc: "鳞片闪亮似铠甲，身形修长霸气，为上层大型鱼，性格凶猛且善跳，需要超大缸、强盖与长期稳定的水质。"
  },
  {
    id: "s30", name: "招财鱼", latin: "Osphronemus goramy", group: "其他", waterType: "淡水",
    adultCm: 45, minTankL: 600, tempMin: 25, tempMax: 30, phMin: 6.5, phMax: 7.8,
    ghMin: 6, ghMax: 14, temper: 3, difficulty: 3,
    tip: "体型硕大且具攻击性，需超大缸，避免与小鱼混养",
    desc: "体型高大厚实，成熟后头瘤隆起，性格霸道且食量大，成长迅速，需要宽大水体与强劲过滤系统支撑。"
  },
  {
    id: "s31", name: "蓝曼龙", latin: "Trichopodus trichopterus", group: "其他", waterType: "淡水",
    adultCm: 10, minTankL: 100, tempMin: 24, tempMax: 30, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 2, difficulty: 1,
    tip: "皮实耐低氧，但爱追咬长鳍鱼，避免与斗鱼、燕鱼混养",
    desc: "体色银蓝带斑点，胸鳍呈丝状，生命力顽强、耐低氧，能养在较小水体，但领域性较强，会追咬长鳍的鱼。"
  },
  {
    id: "s32", name: "珍珠灯", latin: "Paracheirodon simulans", group: "灯鱼", waterType: "淡水",
    adultCm: 3, minTankL: 30, tempMin: 24, tempMax: 28, phMin: 5.0, phMax: 6.5,
    ghMin: 2, ghMax: 6, temper: 1, difficulty: 2,
    tip: "体型娇小喜弱酸软水，避免与大口径鱼混养",
    desc: "体形纤细，体侧红蓝纵带比红绿灯更细长，色彩清透灵动，喜欢茂密水草与稳定的弱酸性软水环境。"
  },
  {
    id: "s33", name: "帝王灯", latin: "Nematobrycon palmeri", group: "灯鱼", waterType: "淡水",
    adultCm: 5, minTankL: 50, tempMin: 22, tempMax: 28, phMin: 5.5, phMax: 7.0,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 2,
    tip: "雄鱼之间会有小争斗，建议群养并多种水草躲藏",
    desc: "体侧带蓝紫金属光泽，尾鳍中央延长如针，游姿舒展华贵，雄鱼之间会有轻微打斗，适合群养于水草缸中。"
  },
  {
    id: "s34", name: "一眉道人", latin: "Sahyadria denisonii", group: "鲤科", waterType: "淡水",
    adultCm: 12, minTankL: 200, tempMin: 15, tempMax: 25, phMin: 6.5, phMax: 8.0,
    ghMin: 6, ghMax: 15, temper: 1, difficulty: 3,
    tip: "体型修长活跃需长缸，喜凉爽高氧，避免高温密养",
    desc: "体侧有一道醒目的红黑横纹，游动迅速、群游性强，需要较长水体与高溶氧，喜偏凉温度，适合大缸群养。"
  },
  {
    id: "s35", name: "白云金丝", latin: "Tanichthys albonubes", group: "鲤科", waterType: "淡水",
    adultCm: 3, minTankL: 30, tempMin: 15, tempMax: 25, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 1, difficulty: 1,
    tip: "耐低温好养，适合小缸群游，是最皮实的入门灯鱼之一",
    desc: "体型小巧，体侧带金红色纵线，耐受低温且适应力强，能在小型水草缸中成群游动，是新手入门的经济选择。"
  },
  {
    id: "s36", name: "虎皮鱼", latin: "Puntigrus tetrazona", group: "鲤科", waterType: "淡水",
    adultCm: 6, minTankL: 60, tempMin: 22, tempMax: 27, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 2, difficulty: 1,
    tip: "爱咬长鳍鱼，避免与斗鱼、孔雀鱼同缸，群养可减冲突",
    desc: "体侧有四道黑色横纹配橙红底色，活泼好动，但喜欢追咬长鳍鱼，需要群养来分散注意，适合与体格结实的鱼同缸。"
  },
  {
    id: "s37", name: "黄金大胡子", latin: "Ancistrus sp.", group: "其他", waterType: "淡水",
    adultCm: 12, minTankL: 100, tempMin: 24, tempMax: 28, phMin: 6.0, phMax: 7.5,
    ghMin: 4, ghMax: 12, temper: 1, difficulty: 2,
    tip: "黄色变异型，除藻好手，需沉木躲避，避免与掠食鱼混养",
    desc: "通体金黄，雄鱼口鼻有分叉触须，体表鳞片明亮，偏底栖且善啃藻类，需要沉木与洞穴，是草缸里的清藻能手。"
  },
  {
    id: "s38", name: "孔雀鲈", latin: "Cichla ocellaris", group: "慈鲷", waterType: "淡水",
    adultCm: 40, minTankL: 600, tempMin: 24, tempMax: 28, phMin: 5.5, phMax: 7.0,
    ghMin: 4, ghMax: 10, temper: 3, difficulty: 4,
    tip: "顶级掠食者，只能与大鱼混养，需要超大缸与强过滤",
    desc: "体侧有三个黑色环斑，尾鳍带眼斑，游速快尽头足，是南美大型掠食慈鲷，对空间与水质要求极高。"
  },
  {
    id: "s39", name: "泰国斗鱼", latin: "Betta smaragdina", group: "其他", waterType: "淡水",
    adultCm: 6, minTankL: 20, tempMin: 24, tempMax: 28, phMin: 6.0, phMax: 7.5,
    ghMin: 2, ghMax: 8, temper: 2, difficulty: 2,
    tip: "公鱼同类会互斗，需单独或隔养，注意防跳缸",
    desc: "体色呈金属绿或蓝绿，鳍形较短而利落，比家养斗鱼更能体现野性，领地意识强，适合单独或小群分养在缓流环境中。"
  },
  {
    id: "s40", name: "斑马神仙", latin: "Pterophyllum scalare", group: "慈鲷", waterType: "淡水",
    adultCm: 12, minTankL: 150, tempMin: 24, tempMax: 28, phMin: 6.0, phMax: 7.4,
    ghMin: 2, ghMax: 8, temper: 2, difficulty: 2,
    tip: "成鱼会吞食小灯鱼，适合与中型温和鱼搭配",
    desc: "体侧带数道垂直黑条纹宛如斑马，鳍形高耸修长，游姿端庄大方，是经典的大型草缸观赏慈鲷，需要较深水体。"
  },
  {
    id: "s41", name: "黑壳虾", latin: "Neocaridina davidi", group: "虾", waterType: "淡水",
    adultCm: 3, minTankL: 20, tempMin: 18, tempMax: 26, phMin: 6.5, phMax: 7.8,
    ghMin: 4, ghMax: 10, temper: 1, difficulty: 1,
    tip: "除藻主力，注意与掠食鱼和鳌虾分开",
    desc: "体型小巧的淡水观赏虾，体色多变，性情温和且善于清理残饵与藻类，适合水草缸，注意避开会捕食的鱼种。"
  },
  {
    id: "s42", name: "樱花虾", latin: "Neocaridina davidi var.", group: "虾", waterType: "淡水",
    adultCm: 3, minTankL: 20, tempMin: 18, tempMax: 26, phMin: 6.5, phMax: 7.8,
    ghMin: 4, ghMax: 10, temper: 1, difficulty: 1,
    tip: "繁殖容易适合新手，注意与掠食鱼、鳌虾隔离",
    desc: "体色鲜红似樱花，是黑壳虾的选育品系，性情温和、繁殖快，能啃食藻类与残饵，适合做水草缸的清洁小帮手。"
  },
  {
    id: "s43", name: "大和藻虾", latin: "Caridina multidentata", group: "虾", waterType: "淡水",
    adultCm: 4, minTankL: 30, tempMin: 18, tempMax: 26, phMin: 6.5, phMax: 7.5,
    ghMin: 4, ghMax: 10, temper: 1, difficulty: 1,
    tip: "除藻高手但怕高温，避免与掠食鱼和鳌虾同缸",
    desc: "身体透明带细小斑点，以除藻能力闻名，食藻能力强且性情温顺，是草缸除藻的常用虾种，对水质与温度敏感。"
  },
  {
    id: "s44", name: "水晶虾", latin: "Caridina cantonensis", group: "虾", waterType: "淡水",
    adultCm: 3, minTankL: 20, tempMin: 20, tempMax: 24, phMin: 5.8, phMax: 6.8,
    ghMin: 3, ghMax: 6, temper: 1, difficulty: 3,
    tip: "水质要求高，怕高温与波动，需独立虾缸更稳妥",
    desc: "红白相间的斑纹十分醒目，是精挑细选的观赏虾品系，对水质清洁度与稳定性要求高，适合单独精心护理的软酸虾缸。"
  },
  {
    id: "s45", name: "鳌虾", latin: "Procambarus clarkii", group: "虾", waterType: "淡水",
    adultCm: 10, minTankL: 60, tempMin: 18, tempMax: 26, phMin: 6.5, phMax: 7.8,
    ghMin: 4, ghMax: 12, temper: 3, difficulty: 1,
    tip: "会捕食小鱼虾且爱挖洞，避免与水草密植及小鱼混养",
    desc: "具一对大螯，体色多变，适应力强、食性杂，但生性好斗且爱掘洞，适合单独饲养或与体型相近的鱼混养。"
  },
  {
    id: "s46", name: "蓝眼大帆虾", latin: "Lysmata debelius", group: "虾", waterType: "海水",
    adultCm: 4, minTankL: 40, tempMin: 24, tempMax: 28, phMin: 8.0, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 1, difficulty: 3,
    tip: "海水种需稳定盐度与礁石躲避，避免与掠食鱼混养",
    desc: "通体鲜红并带白色斑点，复眼呈蓝色，是优雅的海水观赏虾，性情温和，能清洁鱼体寄生虫，需要稳定海水与躲藏处。"
  },
  {
    id: "s47", name: "清洁虾", latin: "Lysmata amboinensis", group: "虾", waterType: "海水",
    adultCm: 5, minTankL: 50, tempMin: 24, tempMax: 28, phMin: 8.0, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 1, difficulty: 2,
    tip: "能清洁鱼体寄生虫，需礁石环境，避免与掠食鱼同缸",
    desc: "体色红白相间，尾端带白色，以给鱼只清洁死皮与寄生虫闻名，是海水礁岩缸中受欢迎的功能性观赏虾。"
  },
  {
    id: "s48", name: "美人虾", latin: "Stenopus hispidus", group: "虾", waterType: "海水",
    adultCm: 5, minTankL: 50, tempMin: 24, tempMax: 28, phMin: 8.0, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 2, difficulty: 2,
    tip: "有领地性且略具攻击，需礁石躲避，避免放小虾同缸",
    desc: "红色身躯配白色横纹，一双大螯醒目，游动时如舞者般优雅，具领地意识，适合放在有礁石的海水缸中。"
  },
  {
    id: "s49", name: "斑马螺", latin: "Neritina natalensis", group: "螺", waterType: "淡水",
    adultCm: 2, minTankL: 20, tempMin: 20, tempMax: 28, phMin: 6.5, phMax: 8.0,
    ghMin: 4, ghMax: 12, temper: 1, difficulty: 1,
    tip: "啃食缸壁藻类效果好，避免与吃螺的鱼或鳌虾同缸",
    desc: "壳面布满黑色条纹似斑马，能高效啃食缸壁与石上的藻类，性情温和不啃水草，是水草缸常用的清洁螺。"
  },
  {
    id: "s50", name: "神秘螺", latin: "Pomacea diffusa", group: "螺", waterType: "淡水",
    adultCm: 5, minTankL: 40, tempMin: 20, tempMax: 28, phMin: 6.5, phMax: 8.0,
    ghMin: 4, ghMax: 12, temper: 1, difficulty: 1,
    tip: "体型较大吃得多，避免与吃螺的鱼混养，繁殖需注意",
    desc: "壳形圆润，颜色有金黄、紫、白等多种，性情平和、食性广，能清理残饵与藻类，观赏性较高，适合较大水体。"
  },
  {
    id: "s51", name: "苹果螺", latin: "Planorbella duryi", group: "螺", waterType: "淡水",
    adultCm: 2, minTankL: 20, tempMin: 18, tempMax: 28, phMin: 6.5, phMax: 8.0,
    ghMin: 4, ghMax: 12, temper: 1, difficulty: 1,
    tip: "繁殖迅速易爆缸，注意控制数量，避免与掠食鱼同缸",
    desc: "壳体扁平呈圆盘状，多为红褐色或红色，生命力强、繁殖快，是清理残饵的小能手，但需注意数量以免泛滥。"
  },
  {
    id: "s52", name: "小丑鱼", latin: "Amphiprion ocellaris", group: "其他", waterType: "海水",
    adultCm: 8, minTankL: 100, tempMin: 24, tempMax: 28, phMin: 7.9, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 2, difficulty: 2,
    tip: "需海水与海葵共生，避免与大型掠食鱼同缸",
    desc: "橙白相间的条纹十分经典，与海葵共生是其标志习性，需要稳定的海水环境与共生生物，是海水缸的明星鱼种。"
  },
  {
    id: "s53", name: "蓝吊", latin: "Paracanthurus hepatus", group: "其他", waterType: "海水",
    adultCm: 15, minTankL: 200, tempMin: 24, tempMax: 28, phMin: 7.9, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 1, difficulty: 3,
    tip: "需要较大水体与游动空间，易生白点，避免与躁动鱼挤压",
    desc: "体色湛蓝配黑色纹路，尾鳍呈亮黄，游姿优雅，是海水观赏鱼的代表之一，但体型大、需较大水体与稳定环境。"
  },
  {
    id: "s54", name: "黄金吊", latin: "Zebrasoma flavescens", group: "其他", waterType: "海水",
    adultCm: 15, minTankL: 200, tempMin: 24, tempMax: 28, phMin: 7.9, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 2, difficulty: 2,
    tip: "以藻为食需补充海藻，避免与同类或争地盘鱼混养",
    desc: "通体亮黄色，体呈侧扁的椭圆形，性情略有领地意识，喜欢啃食藻类，是海水礁岩缸中色彩明快的人气鱼种。"
  },
  {
    id: "s55", name: "青魔", latin: "Chromis viridis", group: "其他", waterType: "海水",
    adultCm: 5, minTankL: 60, tempMin: 24, tempMax: 28, phMin: 7.9, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 1, difficulty: 1,
    tip: "成群游动观赏佳，建议多条同养，适合海水新缸",
    desc: "体色淡青绿如苹果，成群游动时水色灵动，性情温和且耐养，是海水缸中最易上手的群游鱼种之一。"
  },
  {
    id: "s56", name: "三点白", latin: "Dascyllus trimaculatus", group: "其他", waterType: "海水",
    adultCm: 7, minTankL: 100, tempMin: 24, tempMax: 28, phMin: 7.9, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 1, difficulty: 1,
    tip: "幼鱼三点白斑会淡化，成群适度混养，避免过度拥挤",
    desc: "黑色体侧有三处白色斑点，稚鱼期尤其明显，喜躲藏于海葵或珊瑚间，性情活泼，是海水缸常见的入门观赏鱼。"
  },
  {
    id: "s57", name: "六线龙", latin: "Pseudocheilinus hexataenia", group: "其他", waterType: "海水",
    adultCm: 7, minTankL: 100, tempMin: 24, tempMax: 28, phMin: 7.9, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 2, difficulty: 2,
    tip: "会啄食小虾与扁虫，需礁石躲避，避免与胆小虾类混养",
    desc: "体侧有六条橙紫相间的纵纹，游动灵活、藏身礁石，能啄食部分有害小生物，性情略活跃，适合礁岩海水缸。"
  },
  {
    id: "s58", name: "火焰仙", latin: "Centropyge loriculus", group: "其他", waterType: "海水",
    adultCm: 9, minTankL: 150, tempMin: 24, tempMax: 28, phMin: 7.9, phMax: 8.4,
    ghMin: 8, ghMax: 12, temper: 1, difficulty: 3,
    tip: "会啃食部分珊瑚，适合礁岩缸，避免与大型掠食鱼混养",
    desc: "体色橙红似火焰，体侧点缀蓝紫条纹，是小型海水神仙鱼，性情较温和但可能会啃食部分珊瑚，需较大礁岩环境。"
  },
  {
    id: "s59", name: "迷你矮珍珠", latin: "Hemianthus callitrichoides", group: "水草", waterType: "淡水",
    adultCm: 3, minTankL: 30, tempMin: 20, tempMax: 28, phMin: 5.8, phMax: 7.2,
    ghMin: 2, ghMax: 8, temper: 1, difficulty: 3,
    tip: "前景草需强光与二氧化碳，注意遮阴控藻，适合草缸铺底",
    desc: "叶片极小密铺如地毯，是水草造景中经典的前景草，需要强光与二氧化碳供应，对水质与营养管理有一定要求。"
  },
  {
    id: "s60", name: "爪哇莫丝", latin: "Taxiphyllum barbieri", group: "水草", waterType: "淡水",
    adultCm: 5, minTankL: 20, tempMin: 18, tempMax: 28, phMin: 5.5, phMax: 7.5,
    ghMin: 2, ghMax: 10, temper: 1, difficulty: 1,
    tip: "耐阴易活可绑沉木，注意避免强光与藻类蔓生",
    desc: "分枝细密呈羽毛状，生命力强、对光线要求不高，可绑附在沉木或石上，是新手造景和培育虾窝的实用水草。"
  }
];

export class SpeciesRepo {
  static all(): SpeciesItem[] {
    return SPECIES;
  }

  static byId(id: string): SpeciesItem | null {
    for (let i = 0; i < SPECIES.length; i++) {
      if (SPECIES[i].id === id) {
        return SPECIES[i];
      }
    }
    return null;
  }

  static search(keyword: string): SpeciesItem[] {
    const kw = keyword.toLowerCase();
    if (kw === "") {
      return SPECIES;
    }
    const result: SpeciesItem[] = [];
    for (let i = 0; i < SPECIES.length; i++) {
      const s = SPECIES[i];
      if (s.name.toLowerCase().indexOf(kw) >= 0 ||
        s.latin.toLowerCase().indexOf(kw) >= 0 ||
        s.group.toLowerCase().indexOf(kw) >= 0) {
        result.push(s);
      }
    }
    return result;
  }

  static byGroup(group: string): SpeciesItem[] {
    if (group === "") {
      return SPECIES;
    }
    const result: SpeciesItem[] = [];
    for (let i = 0; i < SPECIES.length; i++) {
      if (SPECIES[i].group === group) {
        result.push(SPECIES[i]);
      }
    }
    return result;
  }

  static byWater(wt: string): SpeciesItem[] {
    if (wt === "") {
      return SPECIES;
    }
    const result: SpeciesItem[] = [];
    for (let i = 0; i < SPECIES.length; i++) {
      if (SPECIES[i].waterType === wt) {
        result.push(SPECIES[i]);
      }
    }
    return result;
  }

  static count(): number {
    return SPECIES.length;
  }
}
