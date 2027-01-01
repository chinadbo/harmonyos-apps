export class NumUtil {
  static round2(n: number): number {
    return Math.round(n * 100) / 100;
  }

  static round1(n: number): number {
    return Math.round(n * 10) / 10;
  }

  static fmt(n: number, digits: number): string {
    if (!Number.isFinite(n)) {
      return "-";
    }
    let d = digits;
    if (d < 0) {
      d = 0;
    }
    if (d > 10) {
      d = 10;
    }
    let s = n.toFixed(d);
    if (s.indexOf(".") >= 0) {
      while (s.endsWith("0")) {
        s = s.substring(0, s.length - 1);
      }
      if (s.endsWith(".")) {
        s = s.substring(0, s.length - 1);
      }
    }
    return s;
  }

  static clamp(n: number, min: number, max: number): number {
    if (n < min) {
      return min;
    }
    if (n > max) {
      return max;
    }
    return n;
  }
}
