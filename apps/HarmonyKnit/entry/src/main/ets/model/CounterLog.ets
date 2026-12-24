export class CounterLog {
  id: number = 0;
  projectId: number = 0;
  delta: number = 0;
  rowsAfter: number = 0;
  day: string = "";
  createdAt: number = 0;

  constructor(
    id: number = 0,
    projectId: number = 0,
    delta: number = 0,
    rowsAfter: number = 0,
    day: string = "",
    createdAt: number = 0
  ) {
    this.id = id;
    this.projectId = projectId;
    this.delta = delta;
    this.rowsAfter = rowsAfter;
    this.day = day;
    this.createdAt = createdAt;
  }
}
