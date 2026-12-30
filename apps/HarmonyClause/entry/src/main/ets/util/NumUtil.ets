export class NumUtil {
  static round2(v: number): number {
    return Math.round(v * 100) / 100;
  }

  static yuan(v: number): string {
    const neg = v < 0;
    const n = Math.abs(Math.round(v * 100)) / 100;
    const intPart = Math.floor(n);
    const intStr = "" + intPart;
    let grouped = "";
    let count = 0;
    for (let i = intStr.length - 1; i >= 0; i--) {
      grouped = intStr.substring(i, i + 1) + grouped;
      count++;
      if (count % 3 === 0 && i > 0) {
        grouped = "," + grouped;
      }
    }
    let frac = Math.round((n - intPart) * 100);
    let fracStr = frac < 10 ? "0" + frac : "" + frac;
    return (neg ? "-" : "") + grouped + "." + fracStr;
  }

  static wan(v: number): string {
    if (v >= 10000) {
      return NumUtil.round2(v / 10000).toFixed(2) + " 万";
    }
    return NumUtil.yuan(v);
  }

  static num(v: string): number {
    const n = Number(v);
    return isNaN(n) ? 0 : n;
  }
}
