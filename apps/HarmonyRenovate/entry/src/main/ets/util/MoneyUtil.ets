export function formatMoney(n: number, withSymbol: boolean = true): string {
  const safe: number = Number.isFinite(n) ? n : 0
  const neg: boolean = safe < 0
  const fixed: string = Math.abs(safe).toFixed(2)
  const dotIndex: number = fixed.indexOf('.')
  const intPart: string = dotIndex >= 0 ? fixed.substring(0, dotIndex) : fixed
  const decPart: string = dotIndex >= 0 ? fixed.substring(dotIndex + 1) : '00'
  let grouped: string = ''
  const len: number = intPart.length
  for (let i = 0; i < len; i++) {
    grouped += intPart.charAt(i)
    const remaining: number = len - i - 1
    if (remaining > 0 && remaining % 3 === 0) {
      grouped += ','
    }
  }
  const sign: string = neg ? '-' : ''
  const symbol: string = withSymbol ? '¥' : ''
  return sign + symbol + grouped + '.' + decPart
}

export function sum(arr: number[]): number {
  let total: number = 0
  for (let i = 0; i < arr.length; i++) {
    total += arr[i]
  }
  return total
}

export function percent(part: number, total: number): number {
  if (total <= 0) {
    return 0
  }
  return part / total * 100
}

export function parseNum(s: string, def: number): number {
  const n: number = Number.parseFloat(s)
  return Number.isNaN(n) ? def : n
}
