import { MeterKind } from './Enums';

export class Meter {
  id: number;
  roomId: number;
  kind: number;
  period: string;
  prev: number;
  curr: number;
  usage: number;
  price: number;
  cost: number;
  date: string;

  constructor(
    id: number = 0,
    roomId: number = 0,
    kind: number = MeterKind.WATER,
    period: string = '',
    prev: number = 0,
    curr: number = 0,
    usage: number = 0,
    price: number = 0,
    cost: number = 0,
    date: string = ''
  ) {
    this.id = id;
    this.roomId = roomId;
    this.kind = kind;
    this.period = period;
    this.prev = prev;
    this.curr = curr;
    this.usage = usage;
    this.price = price;
    this.cost = cost;
    this.date = date;
  }
}
