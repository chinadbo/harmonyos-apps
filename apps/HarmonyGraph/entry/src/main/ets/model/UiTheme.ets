/**
 * 页面级配色（与 Canvas 绘图主题保持一致的明暗风格）
 */

export class UiColors {
  static readonly ACCENT: string = '#5B9DFF'
  static readonly ACCENT_DEEP: string = '#3C7BD9'
  static readonly DANGER: string = '#FF6B6B'
  static readonly SUCCESS: string = '#3DDC97'
  static readonly WARNING: string = '#FFB84C'
  static readonly ON_ACCENT: string = '#FFFFFF'

  static isDark(theme: string): boolean {
    return theme !== 'light'
  }

  static background(theme: string): string {
    return UiColors.isDark(theme) ? '#0B0F14' : '#F3F6FA'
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
    return UiColors.isDark(theme) ? '#243A5C' : '#DCE9FC'
  }

  static input(theme: string): string {
    return UiColors.isDark(theme) ? '#101720' : '#F4F7FB'
  }

  static transparent(): string {
    return '#00000000'
  }
}
