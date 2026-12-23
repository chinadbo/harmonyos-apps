export class Person {
  id: number = 0;
  name: string = '';
  gender: number = 1;
  generation: number = 1;
  title: string = '';
  birth: string = '';
  death: string = '';
  hometown: string = '';
  photo: string = '';
  note: string = '';
  fatherId: number = 0;
  motherId: number = 0;
  spouseId: number = 0;
  createdAt: number = 0;

  constructor(
    id: number = 0,
    name: string = '',
    gender: number = 1,
    generation: number = 1,
    title: string = '',
    birth: string = '',
    death: string = '',
    hometown: string = '',
    photo: string = '',
    note: string = '',
    fatherId: number = 0,
    motherId: number = 0,
    spouseId: number = 0,
    createdAt: number = 0
  ) {
    this.id = id;
    this.name = name;
    this.gender = gender;
    this.generation = generation;
    this.title = title;
    this.birth = birth;
    this.death = death;
    this.hometown = hometown;
    this.photo = photo;
    this.note = note;
    this.fatherId = fatherId;
    this.motherId = motherId;
    this.spouseId = spouseId;
    this.createdAt = createdAt;
  }
}
