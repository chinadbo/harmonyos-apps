export class Favorite {
  id: number = 0;
  sceneId: string = '';
  date: string = '';

  constructor(id: number = 0, sceneId: string = '', date: string = '') {
    this.id = id;
    this.sceneId = sceneId;
    this.date = date;
  }
}
