export enum ScoreMode {
  ROUND_SUM = 0,
  WIN_COUNT = 1
}

export enum ScoreDirection {
  HIGH_WIN = 0,
  LOW_WIN = 1
}

export enum SessionStatus {
  RUNNING = 0,
  FINISHED = 1
}

export const MODE_LABELS: string[] = ['回合累加', '单局胜负'];
export const DIRECTION_LABELS: string[] = ['高分胜', '低分胜'];
export const STATUS_LABELS: string[] = ['进行中', '已结束'];
export const STEP_OPTIONS: number[] = [1, 5, 10];

export const CATEGORY_COLORS: Record<string, string> = {
  '牌类': '#E5484D',
  '策略': '#3B6FB6',
  '聚会': '#8E6BD6',
  '骰子': '#2E9E6B',
  '其他': '#7A828C'
};
