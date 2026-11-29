/**
 * Shared visual theme tokens. All colors live here so pages stay consistent.
 */
export interface AppTheme {
  bg: string;
  card: string;
  textPrimary: string;
  textSecondary: string;
  textMuted: string;
  primary: string;
  primaryDark: string;
  primaryLight: string;
  border: string;
  divider: string;
  bpColor: string;
  sugarColor: string;
  weightColor: string;
  danger: string;
  success: string;
  warning: string;
}

export const Theme: AppTheme = {
  bg: '#F5F6FA',
  card: '#FFFFFF',
  textPrimary: '#1A1A2E',
  textSecondary: '#6B7280',
  textMuted: '#9CA3AF',
  primary: '#3B82F6',
  primaryDark: '#2563EB',
  primaryLight: '#DBEAFE',
  border: '#E5E7EB',
  divider: '#EEF0F4',
  bpColor: '#EF4444',
  sugarColor: '#F59E0B',
  weightColor: '#10B981',
  danger: '#EF4444',
  success: '#22C55E',
  warning: '#F59E0B'
};
