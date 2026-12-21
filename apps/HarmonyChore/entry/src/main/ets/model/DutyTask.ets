export class DutyTask {
  key: string = '';
  choreId: number = 0;
  slot: number = 0;
  title: string = '';
  icon: string = '🧹';
  category: string = '其他';
  frequency: string = 'daily';
  times: number = 1;
  perDays: number = 1;
  dueInfo: string = '';
  dateStr: string = '';
  assigneeId: number = 0;
  assigneeName: string = '';
  assigneeColor: string = '#4DB6AC';
  done: boolean = false;
  skipped: boolean = false;
  logId: number = 0;
  reason: string = '';
  overridden: boolean = false;
}

export function taskKeyOf(task: DutyTask): string {
  return task.key + '|' + (task.done ? '1' : '0') + '|' + (task.skipped ? '1' : '0') + '|' +
    task.assigneeId.toString() + '|' + (task.overridden ? '1' : '0');
}
