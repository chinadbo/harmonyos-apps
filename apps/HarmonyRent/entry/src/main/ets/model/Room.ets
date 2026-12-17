import { RoomStatus } from './Enums';

export class Room {
  id: number;
  propertyId: number;
  name: string;
  area: number;
  rent: number;
  status: number;
  note: string;

  constructor(
    id: number = 0,
    propertyId: number = 0,
    name: string = '',
    area: number = 0,
    rent: number = 0,
    status: number = RoomStatus.VACANT,
    note: string = ''
  ) {
    this.id = id;
    this.propertyId = propertyId;
    this.name = name;
    this.area = area;
    this.rent = rent;
    this.status = status;
    this.note = note;
  }
}
