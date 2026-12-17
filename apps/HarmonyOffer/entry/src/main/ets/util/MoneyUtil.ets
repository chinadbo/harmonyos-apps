export function formatK(n: number): string {
  const v: number = Math.round(n * 10) / 10;
  return v + 'K';
}

export function formatWan(n: number): string {
  const v: number = Math.round(n * 100 / 10) / 10;
  return v.toFixed(1) + ' 万';
}

export function annualPackage(salaryMonth: number, monthsPerYear: number, bonus: number, stockPerYear: number): number {
  return salaryMonth * monthsPerYear + bonus + stockPerYear;
}

export function annualReal(salaryMonth: number, monthsPerYear: number, bonus: number, stockPerYear: number, cityFactor: number): number {
  const pkg: number = annualPackage(salaryMonth, monthsPerYear, bonus, stockPerYear);
  if (cityFactor <= 0) {
    return pkg;
  }
  return pkg / cityFactor;
}

export function realPkg(salaryMonth: number, monthsPerYear: number, bonus: number, stockPerYear: number, cityFactor: number): number {
  return annualReal(salaryMonth, monthsPerYear, bonus, stockPerYear, cityFactor);
}

export function offerScore(annual: number, scoreGrowth: number, scoreStable: number, priority: number): number {
  const annualPart: number = Math.min(Math.max(annual, 0) / 60, 1) * 40;
  const growthPart: number = Math.min(Math.max(scoreGrowth, 0), 10) / 10 * 30;
  const stablePart: number = Math.min(Math.max(scoreStable, 0), 10) / 10 * 20;
  const priorityPart: number = Math.min(Math.max(priority, 0), 3) / 3 * 10;
  return Math.round(annualPart + growthPart + stablePart + priorityPart);
}

export function formatMoney(n: number): string {
  const negative: boolean = n < 0;
  const fixed: string = Math.abs(n).toFixed(2);
  const parts: string[] = fixed.split('.');
  const intPart: string = parts[0];
  let grouped: string = '';
  let count: number = 0;
  for (let i = intPart.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 === 0) {
      grouped = ',' + grouped;
    }
    grouped = intPart.charAt(i) + grouped;
    count++;
  }
  return (negative ? '-' : '') + grouped + '.' + parts[1];
}

export function parseNum(s: string, def: number): number {
  const trimmed: string = s.trim();
  if (trimmed.length === 0) {
    return def;
  }
  const v: number = Number(trimmed);
  if (isNaN(v) || !isFinite(v)) {
    return def;
  }
  return v;
}

export function percent(part: number, total: number): number {
  if (total <= 0) {
    return 0;
  }
  return Math.round(part / total * 100);
}
