export class Dive {
  id: number;
  diveDate: string;
  siteId: number;
  siteName: string;
  entryType: string;
  diveType: string;
  maxDepth: number;
  avgDepth: number;
  durationMin: number;
  waterTemp: number;
  visibility: number;
  startBar: number;
  endBar: number;
  tankSizeL: number;
  gasType: string;
  o2Percent: number;
  suitMm: number;
  weightKg: number;
  buddy: string;
  rating: number;
  notes: string;
  createdAt: number;

  constructor(id: number = 0, diveDate: string = '', siteId: number = 0, siteName: string = '',
    entryType: string = '船潜', diveType: string = '休闲', maxDepth: number = 0, avgDepth: number = 0,
    durationMin: number = 0, waterTemp: number = 0, visibility: number = 0, startBar: number = 0,
    endBar: number = 0, tankSizeL: number = 12, gasType: string = '空气', o2Percent: number = 21,
    suitMm: number = 0, weightKg: number = 0, buddy: string = '', rating: number = 0,
    notes: string = '', createdAt: number = 0) {
    this.id = id;
    this.diveDate = diveDate;
    this.siteId = siteId;
    this.siteName = siteName;
    this.entryType = entryType;
    this.diveType = diveType;
    this.maxDepth = maxDepth;
    this.avgDepth = avgDepth;
    this.durationMin = durationMin;
    this.waterTemp = waterTemp;
    this.visibility = visibility;
    this.startBar = startBar;
    this.endBar = endBar;
    this.tankSizeL = tankSizeL;
    this.gasType = gasType;
    this.o2Percent = o2Percent;
    this.suitMm = suitMm;
    this.weightKg = weightKg;
    this.buddy = buddy;
    this.rating = rating;
    this.notes = notes;
    this.createdAt = createdAt;
  }
}
