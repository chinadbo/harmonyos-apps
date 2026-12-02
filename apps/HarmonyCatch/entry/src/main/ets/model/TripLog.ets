export class TripLog {
  id: number = 0;
  date: string = '';
  spotName: string = '';
  weather: string = '';
  mood: string = '';
  fishCount: number = 0;

  clone(): TripLog {
    const copy = new TripLog();
    copy.id = this.id;
    copy.date = this.date;
    copy.spotName = this.spotName;
    copy.weather = this.weather;
    copy.mood = this.mood;
    copy.fishCount = this.fishCount;
    return copy;
  }
}
