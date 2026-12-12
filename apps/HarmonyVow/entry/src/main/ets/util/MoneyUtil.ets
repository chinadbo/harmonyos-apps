export function groupThousands(intPart: string): string {
  let grouped: string = '';
  let counter: number = 0;
  for (let i = intPart.length - 1; i >= 0; i--) {
    grouped = intPart.charAt(i) + grouped;
    counter++;
    if (counter % 3 === 0 && i > 0) {
      grouped = ',' + grouped;
    }
  }
  return grouped;
}

export function fmt(n: number): string {
  const negative: boolean = n < 0;
  const abs: number = Math.abs(n);
  const rounded: number = Math.round(abs * 100) / 100;
  const fixed: string = rounded.toFixed(2);
  const dotIndex: number = fixed.indexOf('.');
  const intPart: string = dotIndex >= 0 ? fixed.substring(0, dotIndex) : fixed;
  const decPart: string = dotIndex >= 0 ? fixed.substring(dotIndex + 1) : '00';
  const grouped: string = groupThousands(intPart);
  const dec: string = decPart === '00' ? '' : '.' + decPart;
  return (negative ? '-' : '') + '¥' + grouped + dec;
}

export function pct(a: number, b: number): number {
  if (b <= 0) {
    return 0;
  }
  return Math.round(a / b * 100);
}

export function ratio(a: number, b: number): number {
  if (b <= 0) {
    return 0;
  }
  let v: number = a / b;
  if (v < 0) {
    v = 0;
  }
  if (v > 1) {
    v = 1;
  }
  return v;
}

export function fmtInt(n: number): string {
  const negative: boolean = n < 0;
  const abs: number = Math.round(Math.abs(n));
  return (negative ? '-' : '') + '¥' + groupThousands(abs.toString());
}
