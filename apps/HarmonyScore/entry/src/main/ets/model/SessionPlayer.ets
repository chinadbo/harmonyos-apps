export class SessionPlayer {
  id: number = 0;
  sessionId: number = 0;
  playerId: number = 0;
  name: string = '';
  total: number = 0;
  wins: number = 0;
  rounds: number = 0;
  active: number = 1;

  constructor(id: number = 0, sessionId: number = 0, playerId: number = 0, name: string = '',
    total: number = 0, wins: number = 0, rounds: number = 0, active: number = 1) {
    this.id = id;
    this.sessionId = sessionId;
    this.playerId = playerId;
    this.name = name;
    this.total = total;
    this.wins = wins;
    this.rounds = rounds;
    this.active = active;
  }
}
