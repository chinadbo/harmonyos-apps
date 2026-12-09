// 数据库行：brew_steps 中的一条注水步骤
export interface BrewStep {
  id: number;
  sessionId: number;
  seq: number;
  label: string;
  durationSec: number;
  waterAmount: number;
}

// 模板 / 计时引擎使用的注水方案（未落库）
export interface BrewStepPlan {
  seq: number;
  label: string;
  durationSec: number;
  waterAmount: number;
}

export function cloneStepPlans(plans: BrewStepPlan[]): BrewStepPlan[] {
  const result: BrewStepPlan[] = [];
  plans.forEach((item: BrewStepPlan) => {
    result.push({
      seq: item.seq,
      label: item.label,
      durationSec: item.durationSec,
      waterAmount: item.waterAmount
    });
  });
  return result;
}

export function makePlan(label: string, durationSec: number, waterAmount: number, seq: number): BrewStepPlan {
  return {
    seq: seq,
    label: label,
    durationSec: durationSec,
    waterAmount: waterAmount
  };
}

export function resequence(plans: BrewStepPlan[]): BrewStepPlan[] {
  const result: BrewStepPlan[] = [];
  plans.forEach((item: BrewStepPlan, index: number) => {
    result.push({
      seq: index + 1,
      label: item.label,
      durationSec: item.durationSec,
      waterAmount: item.waterAmount
    });
  });
  return result;
}

export function totalWaterOf(plans: BrewStepPlan[]): number {
  let sum = 0;
  plans.forEach((item: BrewStepPlan) => {
    sum += item.waterAmount;
  });
  return sum;
}

export function totalDurationOf(plans: BrewStepPlan[]): number {
  let sum = 0;
  plans.forEach((item: BrewStepPlan) => {
    sum += item.durationSec;
  });
  return sum;
}
