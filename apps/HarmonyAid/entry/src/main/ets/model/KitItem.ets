export class KitItem {
  id: number = 0;
  name: string = '';
  quantity: number = 0;
  unit: string = '';
  expireDate: string = '';
  location: string = '';
  checked: number = 0;

  constructor(id: number = 0, name: string = '', quantity: number = 0, unit: string = '',
    expireDate: string = '', location: string = '', checked: number = 0) {
    this.id = id;
    this.name = name;
    this.quantity = quantity;
    this.unit = unit;
    this.expireDate = expireDate;
    this.location = location;
    this.checked = checked;
  }
}
