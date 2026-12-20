export class PlayerStat {
  name: string = '';
  sessions: number = 0;
  wins: number = 0;
  total: number = 0;
  rounds: number = 0;
  winRate: number = 0;

  constructor(name: string = '', sessions: number = 0, wins: number = 0, total: number = 0,
    rounds: number = 0, winRate: number = 0) {
    this.name = name;
    this.sessions = sessions;
    this.wins = wins;
    this.total = total;
    this.rounds = rounds;
    this.winRate = winRate;
  }
}
