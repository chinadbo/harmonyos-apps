export class GameSession {
  id: number = 0;
  templateId: string = '';
  name: string = '';
  mode: number = 0;
  direction: number = 0;
  targetScore: number = 0;
  status: number = 0;
  roundsDone: number = 0;
  startedAt: string = '';
  endedAt: string = '';
  note: string = '';

  constructor(id: number = 0, templateId: string = '', name: string = '', mode: number = 0,
    direction: number = 0, targetScore: number = 0, status: number = 0, roundsDone: number = 0,
    startedAt: string = '', endedAt: string = '', note: string = '') {
    this.id = id;
    this.templateId = templateId;
    this.name = name;
    this.mode = mode;
    this.direction = direction;
    this.targetScore = targetScore;
    this.status = status;
    this.roundsDone = roundsDone;
    this.startedAt = startedAt;
    this.endedAt = endedAt;
    this.note = note;
  }
}
