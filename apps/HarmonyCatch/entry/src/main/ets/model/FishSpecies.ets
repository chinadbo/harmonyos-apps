export class FishSpecies {
  name: string = '';
  alias: string = '';
  category: string = '淡水';
  habitat: string = '';
  methods: string = '';
  baits: string = '';
  season: string = '';
  size: string = '';
  habit: string = '';

  constructor(name: string = '', alias: string = '', category: string = '淡水', habitat: string = '',
    methods: string = '', baits: string = '', season: string = '', size: string = '', habit: string = '') {
    this.name = name;
    this.alias = alias;
    this.category = category;
    this.habitat = habitat;
    this.methods = methods;
    this.baits = baits;
    this.season = season;
    this.size = size;
    this.habit = habit;
  }
}
