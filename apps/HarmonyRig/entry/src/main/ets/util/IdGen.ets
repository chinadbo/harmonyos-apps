export class IdGen {
  private static last: number = 0;

  static next(): number {
    const now: number = Date.now();
    if (now > IdGen.last) {
      IdGen.last = now;
    } else {
      IdGen.last = IdGen.last + 1;
    }
    return IdGen.last;
  }
}
