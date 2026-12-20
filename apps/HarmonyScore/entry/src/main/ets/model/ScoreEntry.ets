export class ScoreEntry {
  id: number = 0;
  roundId: number = 0;
  sessionId: number = 0;
  playerId: number = 0;
  name: string = '';
  score: number = 0;
  isWin: number = 0;
  note: string = '';

  constructor(id: number = 0, roundId: number = 0, sessionId: number = 0, playerId: number = 0,
    name: string = '', score: number = 0, isWin: number = 0, note: string = '') {
    this.id = id;
    this.roundId = roundId;
    this.sessionId = sessionId;
    this.playerId = playerId;
    this.name = name;
    this.score = score;
    this.isWin = isWin;
    this.note = note;
  }
}
