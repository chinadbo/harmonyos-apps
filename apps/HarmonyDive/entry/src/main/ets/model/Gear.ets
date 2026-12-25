export class Gear {
  id: number;
  name: string;
  category: string;
  brand: string;
  purchaseDate: string;
  serviceInterval: number;
  lastService: string;
  note: string;
  createdAt: number;

  constructor(id: number = 0, name: string = '', category: string = '其他', brand: string = '',
    purchaseDate: string = '', serviceInterval: number = 0, lastService: string = '',
    note: string = '', createdAt: number = 0) {
    this.id = id;
    this.name = name;
    this.category = category;
    this.brand = brand;
    this.purchaseDate = purchaseDate;
    this.serviceInterval = serviceInterval;
    this.lastService = lastService;
    this.note = note;
    this.createdAt = createdAt;
  }
}
