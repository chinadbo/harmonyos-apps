export class ParamJudge {
  key: string = "";
  label: string = "";
  value: number = 0;
  unit: string = "";
  level: number = 0;
  rangeText: string = "";
  advice: string = "";
}

export class JudgeResult {
  tankType: string = "";
  score: number = 0;
  items: ParamJudge[] = [];
  risks: string[] = [];
  summary: string = "";
}

export class JudgeInput {
  tankType: string = "淡水";
  temperature: number = 0;
  ph: number = 0;
  ammonia: number = 0;
  nitrite: number = 0;
  nitrate: number = 0;
  gh: number = 0;
  kh: number = 0;
  salinity: number = 0;
}
