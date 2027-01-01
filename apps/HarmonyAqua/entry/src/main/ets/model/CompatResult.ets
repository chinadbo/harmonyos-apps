export class CompatPair {
  a: string = "";
  b: string = "";
  level: number = 0;
  reason: string = "";
}

export class CompatResult {
  level: number = 0;
  pairs: CompatPair[] = [];
  reasons: string[] = [];
  minTankL: number = 0;
  title: string = "";
}
