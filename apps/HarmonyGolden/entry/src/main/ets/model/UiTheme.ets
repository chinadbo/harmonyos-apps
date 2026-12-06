/**
 * 页面配色：明暗两套主题，并与时刻类型颜色保持一致。
 */

export class UiColors {
  static readonly ACCENT: string = '#F6B94B'
  static readonly ACCENT_DEEP: string = '#D99A2B'
  static readonly GOLD: string = '#F6B94B'
  static readonly GOLD_DEEP: string = '#E09A24'
  static readonly BLUE: string = '#5B8DEF'
  static readonly BLUE_DEEP: string = '#3B6FD4'
  static readonly TWILIGHT: string = '#8A7BE0'
  static readonly SUN: string = '#FFD166'
  static readonly ORANGE: string = '#FF9F5A'
  static readonly RED: string = '#FF7A59'
  static readonly DANGER: string = '#FF6B6B'
  static readonly SUCCESS: string = '#3DDC97'
  static readonly ON_ACCENT: string = '#1B1305'

  static isDark(theme: string): boolean {
    return theme !== 'light'
  }

  static background(theme: string): string {
    return UiColors.isDark(theme) ? '#0B0F14' : '#F3F6FA'
  }

  static backgroundSoft(theme: string): string {
    return UiColors.isDark(theme) ? '#0E141C' : '#F8FAFD'
  }

  static card(theme: string): string {
    return UiColors.isDark(theme) ? '#151C25' : '#FFFFFF'
  }

  static cardElevated(theme: string): string {
    return UiColors.isDark(theme) ? '#1B2430' : '#F7FAFD'
  }

  static border(theme: string): string {
    return UiColors.isDark(theme) ? '#26313F' : '#E1E8F0'
  }

  static text(theme: string): string {
    return UiColors.isDark(theme) ? '#E6EDF3' : '#1F2A37'
  }

  static subText(theme: string): string {
    return UiColors.isDark(theme) ? '#93A6BA' : '#5B6B7E'
  }

  static faintText(theme: string): string {
    return UiColors.isDark(theme) ? '#5C6C7F' : '#8C9AAB'
  }

  static chip(theme: string): string {
    return UiColors.isDark(theme) ? '#1E2733' : '#EEF3F9'
  }

  static chipActive(theme: string): string {
    return UiColors.isDark(theme) ? '#3A3020' : '#FBEBC8'
  }

  static input(theme: string): string {
    return UiColors.isDark(theme) ? '#101720' : '#F4F7FB'
  }

  static transparent(): string {
    return '#00000000'
  }

  /** 时刻类型对应的强调色 */
  static eventColor(type: string): string {
    if (type === 'golden') {
      return UiColors.GOLD
    }
    if (type === 'blue') {
      return UiColors.BLUE
    }
    if (type === 'sunrise') {
      return UiColors.ORANGE
    }
    if (type === 'sunset') {
      return UiColors.RED
    }
    if (type === 'noon') {
      return UiColors.SUN
    }
    return UiColors.ACCENT
  }

  /** 时刻类型对应的浅底色 */
  static eventSoft(type: string, theme: string): string {
    const dark = UiColors.isDark(theme)
    if (type === 'golden') {
      return dark ? '#2C2415' : '#FDF3DC'
    }
    if (type === 'blue') {
      return dark ? '#17243A' : '#E5EEFC'
    }
    if (type === 'sunrise') {
      return dark ? '#2C211A' : '#FDEEE4'
    }
    if (type === 'sunset') {
      return dark ? '#2C1B18' : '#FCE9E4'
    }
    if (type === 'noon') {
      return dark ? '#2A2818' : '#FCF6DE'
    }
    return dark ? '#1E2733' : '#EEF3F9'
  }
}
