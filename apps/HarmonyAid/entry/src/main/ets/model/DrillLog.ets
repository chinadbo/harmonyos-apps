export class DrillLog {
  id: number = 0;
  target: number = 0;
  bpm: number = 110;
  durationSec: number = 0;
  pressCount: number = 0;
  cycles: number = 0;
  date: string = '';
  time: string = '';

  constructor(id: number = 0, target: number = 0, bpm: number = 110, durationSec: number = 0,
    pressCount: number = 0, cycles: number = 0, date: string = '', time: string = '') {
    this.id = id;
    this.target = target;
    this.bpm = bpm;
    this.durationSec = durationSec;
    this.pressCount = pressCount;
    this.cycles = cycles;
    this.date = date;
    this.time = time;
  }
}
