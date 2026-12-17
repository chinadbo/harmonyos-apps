export class Property {
  id: number;
  name: string;
  address: string;
  type: string;
  note: string;

  constructor(id: number = 0, name: string = '', address: string = '', type: string = '住宅', note: string = '') {
    this.id = id;
    this.name = name;
    this.address = address;
    this.type = type;
    this.note = note;
  }
}
