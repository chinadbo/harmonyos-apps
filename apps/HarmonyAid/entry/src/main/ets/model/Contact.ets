export class Contact {
  id: number = 0;
  name: string = '';
  relation: string = '';
  phone: string = '';
  primaryFlag: number = 0;

  constructor(id: number = 0, name: string = '', relation: string = '', phone: string = '',
    primaryFlag: number = 0) {
    this.id = id;
    this.name = name;
    this.relation = relation;
    this.phone = phone;
    this.primaryFlag = primaryFlag;
  }
}
