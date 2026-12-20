export interface ScoreTemplate {
  id: string;
  name: string;
  emoji: string;
  category: string;
  minPlayers: number;
  maxPlayers: number;
  mode: number;
  direction: number;
  targetScore: number;
  summary: string;
  rules: string[];
  tips: string;
}

export const TEMPLATE_ALL: string = '全部';
export const TEMPLATE_CATS: string[] = ['牌类', '策略', '聚会', '骰子', '其他'];
