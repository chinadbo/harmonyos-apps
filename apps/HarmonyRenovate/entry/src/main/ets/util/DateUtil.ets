function pad2(n: number): string {
  return n < 10 ? '0' + n : '' + n
}

function toUtcMs(s: string): number {
  const parts: string[] = s.split('-')
  if (parts.length < 3) {
    return NaN
  }
  const y: number = Number.parseInt(parts[0], 10)
  const m: number = Number.parseInt(parts[1], 10)
  const d: number = Number.parseInt(parts[2], 10)
  if (Number.isNaN(y) || Number.isNaN(m) || Number.isNaN(d)) {
    return NaN
  }
  return Date.UTC(y, m - 1, d)
}

export function formatDate(date: Date): string {
  const y: number = date.getFullYear()
  const m: string = pad2(date.getMonth() + 1)
  const d: string = pad2(date.getDate())
  return y + '-' + m + '-' + d
}

export function todayStr(): string {
  return formatDate(new Date())
}

export function parseDate(s: string): Date {
  const parts: string[] = s.split('-')
  if (parts.length < 3) {
    return new Date(NaN)
  }
  const y: number = Number.parseInt(parts[0], 10)
  const m: number = Number.parseInt(parts[1], 10)
  const d: number = Number.parseInt(parts[2], 10)
  if (Number.isNaN(y) || Number.isNaN(m) || Number.isNaN(d)) {
    return new Date(NaN)
  }
  return new Date(y, m - 1, d)
}

// 返回 b 相对 a 的整天数（b - a），任一日期非法时返回 0
export function daysBetween(a: string, b: string): number {
  const ma: number = toUtcMs(a)
  const mb: number = toUtcMs(b)
  if (Number.isNaN(ma) || Number.isNaN(mb)) {
    return 0
  }
  return Math.round((mb - ma) / 86400000)
}

export function addDays(s: string, n: number): string {
  const d: Date = parseDate(s)
  if (Number.isNaN(d.getTime())) {
    return s
  }
  d.setDate(d.getDate() + n)
  return formatDate(d)
}

export function isOverdue(planEnd: string): boolean {
  if (planEnd.length === 0) {
    return false
  }
  return todayStr() > planEnd
}

export function formatMonthDay(s: string): string {
  const parts: string[] = s.split('-')
  if (parts.length < 3) {
    return s
  }
  return parts[1] + '-' + parts[2]
}
