export class FormatUtils {
  static pad2(value: number): string {
    return value < 10 ? `0${value}` : value.toString();
  }

  static today(): string {
    const now = new Date();
    return `${now.getFullYear()}-${FormatUtils.pad2(now.getMonth() + 1)}-${FormatUtils.pad2(now.getDate())}`;
  }

  static monthKey(): string {
    const now = new Date();
    return `${now.getFullYear()}-${FormatUtils.pad2(now.getMonth() + 1)}`;
  }

  static toDate(value: string): Date | null {
    if (value === '') {
      return null;
    }
    // 日期字符串（YYYY-MM-DD）按本地时区解析，避免 new Date(iso) 的 UTC 偏移
    const datePart: string = value.length >= 10 ? value.substring(0, 10) : value;
    const parts: string[] = datePart.split('-');
    if (parts.length === 3) {
      const year = parseInt(parts[0], 10);
      const month = parseInt(parts[1], 10);
      const day = parseInt(parts[2], 10);
      if (!Number.isNaN(year) && !Number.isNaN(month) && !Number.isNaN(day)) {
        const local = new Date(year, month - 1, day);
        if (!Number.isNaN(local.getTime())) {
          return local;
        }
      }
    }
    const fallback = new Date(value);
    if (Number.isNaN(fallback.getTime())) {
      return null;
    }
    return fallback;
  }

  static weekday(value: string): string {
    const date = FormatUtils.toDate(value);
    if (date === null) {
      return '';
    }
    const names: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return names[date.getDay()];
  }

  static shortDate(value: string): string {
    const date = FormatUtils.toDate(value);
    if (date === null) {
      return value;
    }
    return `${date.getMonth() + 1}/${date.getDate()}`;
  }

  static monthDay(value: string): string {
    const date = FormatUtils.toDate(value);
    if (date === null) {
      return value;
    }
    return `${date.getMonth() + 1}月${date.getDate()}日`;
  }

  static fullDate(value: string): string {
    const date = FormatUtils.toDate(value);
    if (date === null) {
      return value;
    }
    return `${date.getFullYear()}-${FormatUtils.pad2(date.getMonth() + 1)}-${FormatUtils.pad2(date.getDate())}`;
  }

  static monthLabel(ym: string): string {
    const parts: string[] = ym.split('-');
    if (parts.length !== 2) {
      return ym;
    }
    return `${parseInt(parts[1], 10)}月`;
  }

  static fmtNumber(value: number): string {
    if (Math.abs(value - Math.round(value)) < 0.05) {
      return Math.round(value).toString();
    }
    return value.toFixed(1);
  }

  static fmtLength(cm: number): string {
    if (cm <= 0) {
      return '—';
    }
    return `${FormatUtils.fmtNumber(cm)} cm`;
  }

  static fmtWeightMetric(g: number): string {
    if (g <= 0) {
      return '—';
    }
    if (g >= 1000) {
      const kg = g / 1000;
      return `${kg.toFixed(2)} kg`;
    }
    return `${Math.round(g)} g`;
  }

  static fmtWeightShi(g: number): string {
    if (g <= 0) {
      return '—';
    }
    if (g >= 500) {
      return `${(g / 500).toFixed(2)} 斤`;
    }
    return `${Math.round(g / 50 * 10) / 10} 两`;
  }

  static fmtWeight(g: number, unit: string): string {
    if (unit === '市制') {
      return FormatUtils.fmtWeightShi(g);
    }
    return FormatUtils.fmtWeightMetric(g);
  }

  static methodColor(method: string): string {
    if (method === '路亚') {
      return '#3D8FBF';
    }
    if (method === '海钓') {
      return '#2F7E86';
    }
    if (method === '抛竿') {
      return '#D98342';
    }
    return '#4F9D72';
  }
}
