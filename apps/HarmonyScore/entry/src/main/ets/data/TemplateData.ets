import { ScoreTemplate } from '../model/Template';

export const TEMPLATES: ScoreTemplate[] = [
  {
    id: 'uno',
    name: 'UNO',
    emoji: '🃏',
    category: '牌类',
    minPlayers: 2,
    maxPlayers: 10,
    mode: 0,
    direction: 1,
    targetScore: 500,
    summary: '谁先出完牌谁拿低分，累计 500 分结束比拼最低分',
    rules: [
      '先出完牌者本局不得分，其余玩家手牌点数计入各自分数',
      '数字牌按牌面点数计分，功能牌也按对应点数计入分数',
      '累计分数达到 500 分结束整场，总分最低者获胜'
    ],
    tips: '剩一张牌时要记得喊 UNO，别忘报牌'
  },
  {
    id: 'doudizhu',
    name: '斗地主',
    emoji: '🀄',
    category: '牌类',
    minPlayers: 3,
    maxPlayers: 4,
    mode: 0,
    direction: 0,
    targetScore: 0,
    summary: '地主与农民阵营对抗，按倍数结算每局得分',
    rules: [
      '地主获胜时向每位农民收取底分乘以倍数，反之农民各得分',
      '每出现炸弹或火箭倍数翻倍，春天和反春再翻倍',
      '多局累加各自得分，不设目标分，总分最高者获胜'
    ],
    tips: '记清剩余炸弹，倍数越高越要谨慎叫分'
  },
  {
    id: 'mahjong',
    name: '麻将',
    emoji: '🀫',
    category: '牌类',
    minPlayers: 4,
    maxPlayers: 4,
    mode: 0,
    direction: 0,
    targetScore: 0,
    summary: '四人对局按番种计分，胡牌得分累加比拼总分',
    rules: [
      '胡牌者按牌型番数计算底分，再乘以场上倍数得分',
      '自摸时三家各付番数分，点炮者包付全部胡牌分数',
      '流局不计分，多局累加总分，分数最高者获胜'
    ],
    tips: '开局先约定番种表和封顶番数，减少争议'
  },
  {
    id: 'coup',
    name: '政变',
    emoji: '🎭',
    category: '牌类',
    minPlayers: 2,
    maxPlayers: 6,
    mode: 1,
    direction: 0,
    targetScore: 5,
    summary: '虚张声势与刺杀对决，率先赢下 5 局者获胜',
    rules: [
      '每局存活的最后一名玩家获胜，该局记 1 个胜场',
      '被质疑或暗杀失去影响力，影响力归零即出局',
      '先累计 5 个胜场的玩家赢得整场对局'
    ],
    tips: '虚张声势要自然，别让对手轻易质疑'
  },
  {
    id: 'catan',
    name: '卡坦岛',
    emoji: '🏝️',
    category: '策略',
    minPlayers: 3,
    maxPlayers: 4,
    mode: 0,
    direction: 0,
    targetScore: 10,
    summary: '建路建城与交易积累胜利点，先到 10 分获胜',
    rules: [
      '建造定居点得 1 分，升级城市再得 1 分，道路不计分',
      '最长道路和最大骑士各加 2 分，可被他人抢占',
      '率先累计到 10 分的玩家立刻获胜并结束对局'
    ],
    tips: '时刻关注对手胜利点，别只顾自己发展'
  },
  {
    id: 'splendor',
    name: '璀璨宝石',
    emoji: '💎',
    category: '策略',
    minPlayers: 2,
    maxPlayers: 4,
    mode: 0,
    direction: 0,
    targetScore: 15,
    summary: '收集宝石发展卡牌，累计 15 分胜出',
    rules: [
      '发展卡提供胜利点，贵族访问会额外赠送胜利点',
      '每回合可拿取宝石、购买发展卡或预留卡牌',
      '有人达到 15 分后本轮结束，分数最高者获胜'
    ],
    tips: '先锁定低价卡牌，尽早招募贵族拉开分差'
  },
  {
    id: 'sevenwonders',
    name: '七大奇迹',
    emoji: '🏛️',
    category: '策略',
    minPlayers: 3,
    maxPlayers: 7,
    mode: 0,
    direction: 0,
    targetScore: 0,
    summary: '轮抽卡牌建造奇迹，三个时代结束按维度计分',
    rules: [
      '军事冲突按双方军事标记差值结算分数',
      '蓝色民用卡直接计分，绿色科技卡按符号组合计分',
      '奇迹与公会卡额外加分，三时代后总分最高者胜'
    ],
    tips: '注意左右邻居军事，别被夹击丢掉大量分数'
  },
  {
    id: 'avalon',
    name: '阿瓦隆',
    emoji: '⚔️',
    category: '聚会',
    minPlayers: 5,
    maxPlayers: 10,
    mode: 1,
    direction: 0,
    targetScore: 3,
    summary: '蓝红阵营任务对抗，先赢 3 局的一方获胜',
    rules: [
      '每局任务成功或失败，获胜阵营每位玩家记 1 胜场',
      '任务三次失败或三次成功即分出该局阵营胜负',
      '累计 3 个胜场的玩家赢得整场排名，败方不计分'
    ],
    tips: '梅林要隐藏身份，派西维尔注意辨别真假'
  },
  {
    id: 'werewolf',
    name: '狼人杀',
    emoji: '🐺',
    category: '聚会',
    minPlayers: 6,
    maxPlayers: 18,
    mode: 1,
    direction: 0,
    targetScore: 0,
    summary: '狼人与好人阵营对抗，按阵营胜场累计',
    rules: [
      '每局狼人阵营或好人阵营获胜，胜方玩家各记 1 胜',
      '失败阵营不记分，个人胜场随每局结果累加',
      '不设目标分，多局后个人胜场最多者排名第一'
    ],
    tips: '发言逻辑清晰，别被带节奏暴露神职身份'
  },
  {
    id: 'qwixx',
    name: '快可思',
    emoji: '🎲',
    category: '骰子',
    minPlayers: 2,
    maxPlayers: 5,
    mode: 0,
    direction: 0,
    targetScore: 0,
    summary: '掷骰划掉对应数字，行内标记越多得分越高',
    rules: [
      '每行划掉的数字个数对应分数，依次为 1 到 78 分',
      '白骰相加可选划，彩色骰配白骰仅本人可划',
      '两行被锁定时游戏结束，四行总分最高者获胜'
    ],
    tips: '高数值区划掉越多收益越大，别过早锁行'
  },
  {
    id: 'yahtzee',
    name: '快艇骰子',
    emoji: '🎯',
    category: '骰子',
    minPlayers: 1,
    maxPlayers: 6,
    mode: 0,
    direction: 0,
    targetScore: 0,
    summary: '掷骰选择牌型计分，十三轮后总分最高获胜',
    rules: [
      '每轮按牌型填入 13 个计分格，最多可掷骰三次',
      '上区点数总分达 63 分额外加 35 分奖励',
      '再掷出快艇可得 100 分奖励，十三轮后比总分'
    ],
    tips: '前期优先保住上区奖励，快艇分要果断抢'
  },
  {
    id: 'custom',
    name: '通用计分',
    emoji: '📋',
    category: '其他',
    minPlayers: 2,
    maxPlayers: 20,
    mode: 0,
    direction: 0,
    targetScore: 0,
    summary: '自由记录每回合分数，适合任意自定义玩法',
    rules: [
      '每回合为每位玩家手动输入得分，可正可负',
      '单局分数自动累加到总分，实时展示排名',
      '不设目标分，随时结束并结算最终总分最高者'
    ],
    tips: '开始前先约定好计分规则，免得中途起争议'
  }
];
