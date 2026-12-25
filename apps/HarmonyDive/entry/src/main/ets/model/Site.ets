export class Site {
  id: number;
  name: string;
  region: string;
  siteType: string;
  maxDepth: number;
  difficulty: string;
  bestSeason: string;
  hazards: string;
  access: string;
  notes: string;
  createdAt: number;

  constructor(id: number = 0, name: string = '', region: string = '', siteType: string = '岸潜',
    maxDepth: number = 0, difficulty: string = '入门', bestSeason: string = '', hazards: string = '',
    access: string = '', notes: string = '', createdAt: number = 0) {
    this.id = id;
    this.name = name;
    this.region = region;
    this.siteType = siteType;
    this.maxDepth = maxDepth;
    this.difficulty = difficulty;
    this.bestSeason = bestSeason;
    this.hazards = hazards;
    this.access = access;
    this.notes = notes;
    this.createdAt = createdAt;
  }
}
