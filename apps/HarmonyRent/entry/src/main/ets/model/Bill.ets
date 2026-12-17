export class Bill {
  id: number;
  leaseId: number;
  period: string;
  dueDate: string;
  amount: number;
  paid: number;
  paidDate: string;
  note: string;

  constructor(
    id: number = 0,
    leaseId: number = 0,
    period: string = '',
    dueDate: string = '',
    amount: number = 0,
    paid: number = 0,
    paidDate: string = '',
    note: string = ''
  ) {
    this.id = id;
    this.leaseId = leaseId;
    this.period = period;
    this.dueDate = dueDate;
    this.amount = amount;
    this.paid = paid;
    this.paidDate = paidDate;
    this.note = note;
  }
}
