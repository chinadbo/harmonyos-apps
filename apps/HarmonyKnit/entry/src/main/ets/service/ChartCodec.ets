import { CHART_SYMBOLS, ChartSymbol } from "../data/StitchTerms";

export class ChartCodec {
  static readonly GRID: number = 20;

  static emptyGrid(): string[][] {
    const grid: string[][] = [];
    for (let r: number = 0; r < ChartCodec.GRID; r++) {
      const row: string[] = [];
      for (let c: number = 0; c < ChartCodec.GRID; c++) {
        row.push(" ");
      }
      grid.push(row);
    }
    return grid;
  }

  static encode(rows: string[][]): string {
    let out: string = "";
    for (let r: number = 0; r < ChartCodec.GRID; r++) {
      for (let c: number = 0; c < ChartCodec.GRID; c++) {
        let code: string = " ";
        if (r < rows.length && c < rows[r].length) {
          const cell: string = rows[r][c];
          if (cell.length > 0) {
            code = cell;
          }
        }
        out += code.charAt(0);
      }
    }
    return out;
  }

  static decode(s: string): string[][] {
    const grid: string[][] = [];
    for (let r: number = 0; r < ChartCodec.GRID; r++) {
      const row: string[] = [];
      for (let c: number = 0; c < ChartCodec.GRID; c++) {
        const idx: number = r * ChartCodec.GRID + c;
        row.push(idx < s.length ? s.charAt(idx) : " ");
      }
      grid.push(row);
    }
    return grid;
  }

  static symbolOf(code: string): ChartSymbol {
    for (let i: number = 0; i < CHART_SYMBOLS.length; i++) {
      if (CHART_SYMBOLS[i].code === code) {
        return CHART_SYMBOLS[i];
      }
    }
    return CHART_SYMBOLS[CHART_SYMBOLS.length - 1];
  }

  static isValid(code: string): boolean {
    for (let i: number = 0; i < CHART_SYMBOLS.length; i++) {
      if (CHART_SYMBOLS[i].code === code) {
        return true;
      }
    }
    return false;
  }
}
