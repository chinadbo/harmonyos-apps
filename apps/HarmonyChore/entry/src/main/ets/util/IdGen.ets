export class IdGen {
  private static seq: number = 0;

  static next(): number {
    IdGen.seq = (IdGen.seq + 1) % 1000;
    return Math.floor(Math.random() * 1000000000) + IdGen.seq;
  }

  static key(): string {
    return Date.now().toString() + '-' + IdGen.next().toString();
  }
}
