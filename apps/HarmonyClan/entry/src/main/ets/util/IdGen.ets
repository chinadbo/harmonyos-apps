export class IdGen {
  static next(): number {
    const low: number = Date.now() % 1000000;
    const rnd: number = Math.floor(Math.random() * 1000);
    return low * 1000 + rnd;
  }
}
