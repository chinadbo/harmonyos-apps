export class Player {
  id: number = 0;
  name: string = '';
  createdAt: string = '';

  constructor(id: number = 0, name: string = '', createdAt: string = '') {
    this.id = id;
    this.name = name;
    this.createdAt = createdAt;
  }
}
