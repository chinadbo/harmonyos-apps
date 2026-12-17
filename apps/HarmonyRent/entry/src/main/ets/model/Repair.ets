import { RepairStatus } from './Enums';

export class Repair {
  id: number;
  roomId: number;
  title: string;
  status: number;
  cost: number;
  reportDate: string;
  doneDate: string;
  note: string;

  constructor(
    id: number = 0,
    roomId: number = 0,
    title: string = '',
    status: number = RepairStatus.PENDING,
    cost: number = 0,
    reportDate: string = '',
    doneDate: string = '',
    note: string = ''
  ) {
    this.id = id;
    this.roomId = roomId;
    this.title = title;
    this.status = status;
    this.cost = cost;
    this.reportDate = reportDate;
    this.doneDate = doneDate;
    this.note = note;
  }
}
