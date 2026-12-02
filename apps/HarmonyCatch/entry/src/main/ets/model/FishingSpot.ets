export class FishingSpot {
  id: number = 0;
  name: string = '';
  waterType: string = '江河';
  location: string = '';
  rating: number = 3;

  clone(): FishingSpot {
    const copy = new FishingSpot();
    copy.id = this.id;
    copy.name = this.name;
    copy.waterType = this.waterType;
    copy.location = this.location;
    copy.rating = this.rating;
    return copy;
  }
}
