export class RoundLog {
  id: number = 0;
  sessionId: number = 0;
  roundNo: number = 1;
  date: string = '';
  time: string = '';
  note: string = '';

  constructor(id: number = 0, sessionId: number = 0, roundNo: number = 1, date: string = '',
    time: string = '', note: string = '') {
    this.id = id;
    this.sessionId = sessionId;
    this.roundNo = roundNo;
    this.date = date;
    this.time = time;
    this.note = note;
  }
}
