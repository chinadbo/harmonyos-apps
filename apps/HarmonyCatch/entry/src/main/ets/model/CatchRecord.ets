export class CatchRecord {
  id: number = 0;
  species: string = '';
  lengthCm: number = 0;
  weightG: number = 0;
  count: number = 1;
  method: string = '';
  spotId: number = 0;
  date: string = '';
  weather: string = '';
  note: string = '';

  totalWeightG(): number {
    return this.weightG * this.count;
  }

  clone(): CatchRecord {
    const copy = new CatchRecord();
    copy.id = this.id;
    copy.species = this.species;
    copy.lengthCm = this.lengthCm;
    copy.weightG = this.weightG;
    copy.count = this.count;
    copy.method = this.method;
    copy.spotId = this.spotId;
    copy.date = this.date;
    copy.weather = this.weather;
    copy.note = this.note;
    return copy;
  }
}
