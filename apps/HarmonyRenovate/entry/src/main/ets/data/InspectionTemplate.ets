export interface InspectionTemplateItem {
  stageName: string
  title: string
}

export const INSPECTION_TEMPLATES: InspectionTemplateItem[] = [
  { stageName: '拆改', title: '拆改前确认承重墙位置，严禁拆除承重结构' },
  { stageName: '拆改', title: '新旧墙体交接处植入拉结筋，间距不大于 500mm' },
  { stageName: '拆改', title: '新建墙体垂直度偏差不大于 3mm' },
  { stageName: '拆改', title: '门洞尺寸预留符合设计要求，偏差不大于 10mm' },
  { stageName: '拆改', title: '拆除垃圾当日清运，现场无堆积' },
  { stageName: '拆改', title: '下水管道口封堵保护，防止建渣堵塞' },

  { stageName: '水电', title: '水管打压测试 0.8MPa 保压 30min 无渗漏' },
  { stageName: '水电', title: '插座接线左零右火上接地' },
  { stageName: '水电', title: '强弱电间距不小于 30cm，交叉处做屏蔽处理' },
  { stageName: '水电', title: '线管穿线率不大于 40%，管内无接头' },
  { stageName: '水电', title: '配电箱回路标识清晰，漏保动作正常' },
  { stageName: '水电', title: '冷热水管左热右冷，间距不小于 150mm' },
  { stageName: '水电', title: '水管走顶，连接处无渗漏，保温棉包裹到位' },

  { stageName: '防水', title: '闭水试验 24h 无渗漏' },
  { stageName: '防水', title: '淋浴区防水高度不小于 1.8m' },
  { stageName: '防水', title: '阴阳角做圆弧处理并附加防水层' },
  { stageName: '防水', title: '防水涂料涂刷不少于两遍，厚度均匀' },
  { stageName: '防水', title: '管根、地漏周边加强处理，无开裂' },
  { stageName: '防水', title: '门口挡水条完整，防水层高度不小于 300mm' },

  { stageName: '瓦工', title: '空鼓率不大于 5%' },
  { stageName: '瓦工', title: '砖缝均匀，宽度 1.5-2mm' },
  { stageName: '瓦工', title: '地漏坡度朝向地漏，无积水' },
  { stageName: '瓦工', title: '墙面垂直度偏差不大于 3mm' },
  { stageName: '瓦工', title: '阴阳角方正，偏差不大于 3mm' },
  { stageName: '瓦工', title: '瓷砖对缝整齐，无色差、无崩边' },
  { stageName: '瓦工', title: '地砖表面平整度偏差不大于 2mm' },

  { stageName: '木工', title: '龙骨间距不大于 400mm' },
  { stageName: '木工', title: '柜体垂直度偏差不大于 2mm' },
  { stageName: '木工', title: '五金开合顺畅，无异响' },
  { stageName: '木工', title: '石膏板接缝处留 3-5mm 缝并做防裂处理' },
  { stageName: '木工', title: '吊顶标高符合设计，水平偏差不大于 5mm' },
  { stageName: '木工', title: '柜门缝隙均匀，偏差不大于 1mm' },

  { stageName: '油漆', title: '墙面平整度偏差不大于 3mm' },
  { stageName: '油漆', title: '无流挂、刷痕、透底现象' },
  { stageName: '油漆', title: '阴阳角顺直，无弯曲' },
  { stageName: '油漆', title: '色差目视一致，无接茬印' },
  { stageName: '油漆', title: '腻子干透后打磨，无砂眼、无起皮' },
  { stageName: '油漆', title: '乳胶漆涂刷均匀，表面无流坠、无颗粒' },

  { stageName: '橱柜', title: '柜体安装水平，偏差不大于 2mm' },
  { stageName: '橱柜', title: '台面接缝平整，打胶均匀顺直' },
  { stageName: '橱柜', title: '柜门开合顺畅，缝隙均匀' },
  { stageName: '橱柜', title: '五金件安装牢固，无松动' },
  { stageName: '橱柜', title: '拉篮、铰链承重正常，回弹到位' },
  { stageName: '橱柜', title: '水槽与台面交接处密封良好，无渗水' },

  { stageName: '地板', title: '地板铺设平整，无空鼓、无翘边' },
  { stageName: '地板', title: '相邻地板高低差偏差不大于 0.5mm' },
  { stageName: '地板', title: '地板与墙面预留 8-10mm 伸缩缝' },
  { stageName: '地板', title: '踢脚线安装顺直，接头严密' },
  { stageName: '地板', title: '地板花色拼接自然，无明显色差' },
  { stageName: '地板', title: '踩踏无异响，锁扣严密' },

  { stageName: '门', title: '门框安装垂直度偏差不大于 2mm' },
  { stageName: '门', title: '门扇开启顺畅，无摩擦、无自开' },
  { stageName: '门', title: '门缝均匀，上缝、侧缝偏差不大于 2mm' },
  { stageName: '门', title: '门锁安装牢固，开合顺畅' },
  { stageName: '门', title: '门吸位置准确，吸附牢固' },
  { stageName: '门', title: '门套与墙面交界打胶顺直，无缝隙' },

  { stageName: '灯具', title: '灯具安装牢固，无松动' },
  { stageName: '灯具', title: '开关控制回路正确，与灯位一一对应' },
  { stageName: '灯具', title: '灯具标高一致，成排灯具偏差不大于 5mm' },
  { stageName: '灯具', title: '灯带出光均匀，无暗区、无频闪' },
  { stageName: '灯具', title: '接线规范，绝缘良好，无裸露铜线' },
  { stageName: '灯具', title: '筒灯开孔尺寸匹配，无缝隙' },

  { stageName: '保洁', title: '地面无水泥点、无胶迹、无浮灰' },
  { stageName: '保洁', title: '玻璃透亮，无指纹、无水痕' },
  { stageName: '保洁', title: '厨卫五金光亮，无污渍、无水垢' },
  { stageName: '保洁', title: '柜体内外清洁到位，无粉尘' },
  { stageName: '保洁', title: '地漏、下水畅通，无异味' },
  { stageName: '保洁', title: '全屋逐一复检，垃圾清运完毕' }
]
