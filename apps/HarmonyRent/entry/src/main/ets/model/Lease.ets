import { PayCycle } from './Enums';

export class Lease {
  id: number;
  roomId: number;
  tenant: string;
  phone: string;
  startDate: string;
  endDate: string;
  rent: number;
  deposit: number;
  cycle: number;
  payDay: number;
  active: number;
  note: string;

  constructor(
    id: number = 0,
    roomId: number = 0,
    tenant: string = '',
    phone: string = '',
    startDate: string = '',
    endDate: string = '',
    rent: number = 0,
    deposit: number = 0,
    cycle: number = PayCycle.MONTH,
    payDay: number = 1,
    active: number = 1,
    note: string = ''
  ) {
    this.id = id;
    this.roomId = roomId;
    this.tenant = tenant;
    this.phone = phone;
    this.startDate = startDate;
    this.endDate = endDate;
    this.rent = rent;
    this.deposit = deposit;
    this.cycle = cycle;
    this.payDay = payDay;
    this.active = active;
    this.note = note;
  }
}
