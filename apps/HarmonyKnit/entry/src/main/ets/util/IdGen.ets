export class IdGen {
  static next(): number {
    return Math.floor(Date.now()) + Math.floor(Math.random() * 1000);
  }
}
