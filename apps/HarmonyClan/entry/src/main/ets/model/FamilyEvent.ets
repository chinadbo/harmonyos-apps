export class FamilyEvent {
  id: number = 0;
  personId: number = 0;
  title: string = '';
  type: string = '';
  dateStr: string = '';
  year: number = 0;
  note: string = '';
  createdAt: number = 0;

  constructor(
    id: number = 0,
    personId: number = 0,
    title: string = '',
    type: string = '',
    dateStr: string = '',
    year: number = 0,
    note: string = '',
    createdAt: number = 0
  ) {
    this.id = id;
    this.personId = personId;
    this.title = title;
    this.type = type;
    this.dateStr = dateStr;
    this.year = year;
    this.note = note;
    this.createdAt = createdAt;
  }
}

export const EVENT_TYPES: string[] = ['婚嫁', '生育', '丧葬', '迁徙', '建房', '参军', '求学', '其他'];

export const EVENT_EMOJI: Record<string, string> = {
  '婚嫁': '💍',
  '生育': '👶',
  '丧葬': '🕯️',
  '迁徙': '🏠',
  '建房': '🏗️',
  '参军': '🎖️',
  '求学': '🎓',
  '其他': '📌'
};
