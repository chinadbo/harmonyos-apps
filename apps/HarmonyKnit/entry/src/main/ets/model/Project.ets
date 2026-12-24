export const PROJECT_TYPES: string[] = ["毛衣", "围巾", "帽子", "袜子", "玩偶", "毯子", "披肩", "其他"];
export const PROJECT_STATUS: string[] = ["计划", "进行中", "已完成", "搁置"];

export class Project {
  id: number = 0;
  name: string = "";
  craftType: string = "毛衣";
  status: string = "进行中";
  needleSize: string = "";
  gaugeStitches: number = 0;
  gaugeRows: number = 0;
  castOn: number = 0;
  targetRows: number = 0;
  currentRows: number = 0;
  sectionGoal: number = 0;
  yarnId: number = 0;
  colorTheme: string = "#7A4E2D";
  notes: string = "";
  startedAt: number = 0;
  finishedAt: number = 0;
  createdAt: number = 0;

  constructor(
    id: number = 0,
    name: string = "",
    craftType: string = "毛衣",
    status: string = "进行中",
    needleSize: string = "",
    gaugeStitches: number = 0,
    gaugeRows: number = 0,
    castOn: number = 0,
    targetRows: number = 0,
    currentRows: number = 0,
    sectionGoal: number = 0,
    yarnId: number = 0,
    colorTheme: string = "#7A4E2D",
    notes: string = "",
    startedAt: number = 0,
    finishedAt: number = 0,
    createdAt: number = 0
  ) {
    this.id = id;
    this.name = name;
    this.craftType = craftType;
    this.status = status;
    this.needleSize = needleSize;
    this.gaugeStitches = gaugeStitches;
    this.gaugeRows = gaugeRows;
    this.castOn = castOn;
    this.targetRows = targetRows;
    this.currentRows = currentRows;
    this.sectionGoal = sectionGoal;
    this.yarnId = yarnId;
    this.colorTheme = colorTheme;
    this.notes = notes;
    this.startedAt = startedAt;
    this.finishedAt = finishedAt;
    this.createdAt = createdAt;
  }
}
