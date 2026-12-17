export function statusColor(status: number): string {
  if (status === 1) {
    return '#2E9E6B';
  }
  if (status === 2) {
    return '#F5A623';
  }
  return '#9AA3AD';
}
