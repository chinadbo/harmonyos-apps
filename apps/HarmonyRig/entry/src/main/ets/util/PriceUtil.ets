import { Part } from '../model/Part';

export class PriceUtil {
  static totalPrice(parts: Part[]): number {
    let sum: number = 0;
    for (let i: number = 0; i < parts.length; i++) {
      const p: Part = parts[i];
      sum += p.price * p.qty;
    }
    return Math.round(sum * 100) / 100;
  }

  static totalTdp(parts: Part[]): number {
    let sum: number = 0;
    for (let i: number = 0; i < parts.length; i++) {
      const p: Part = parts[i];
      sum += p.tdp * p.qty;
    }
    return Math.round(sum * 10) / 10;
  }

  static recommendPsu(tdp: number): number {
    return Math.max(300, Math.ceil(tdp * 1.5 / 50) * 50);
  }

  static pct(part: number, total: number): number {
    if (total <= 0) {
      return 0;
    }
    return Math.round(part / total * 100);
  }

  static fmtYuan(v: number): string {
    let n: number = Math.round(v);
    let neg: boolean = false;
    if (n < 0) {
      neg = true;
      n = -n;
    }
    const digits: string = String(n);
    let out: string = "";
    let count: number = 0;
    for (let i: number = digits.length - 1; i >= 0; i--) {
      out = digits.charAt(i) + out;
      count++;
      if (count % 3 === 0 && i > 0) {
        out = "," + out;
      }
    }
    return "¥" + (neg ? "-" : "") + out;
  }
}
