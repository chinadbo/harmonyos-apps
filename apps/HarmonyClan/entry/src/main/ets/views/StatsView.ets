import { Person } from '../model/Person';
import { PersonDao } from '../db/PersonDao';
import { ageOf } from '../util/DateUtil';
import { SectionCard } from '../components/SectionCard';
import { StatBar } from '../components/StatBar';
import { StatRing } from '../components/StatRing';

interface LongevityItem {
  person: Person;
  age: number;
}

interface HometownItem {
  name: string;
  count: number;
  percent: number;
}

@Component
export struct StatsView {
  @Prop @Watch('onActiveChange') active: number = 0;
  @Link @Watch('onActiveChange') refreshTick: number;
  @State persons: Person[] = [];

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(): void {
    this.load();
  }

  async load(): Promise<void> {
    this.persons = await PersonDao.queryAll();
  }

  private genOf(p: Person): number {
    return p.generation > 0 ? p.generation : 1;
  }

  private genCount(): number {
    const set: Set<number> = new Set<number>();
    for (let i = 0; i < this.persons.length; i++) {
      set.add(this.genOf(this.persons[i]));
    }
    return set.size;
  }

  private maxGen(): number {
    let max: number = 0;
    for (let i = 0; i < this.persons.length; i++) {
      const g: number = this.genOf(this.persons[i]);
      if (g > max) {
        max = g;
      }
    }
    return max;
  }

  private aliveCount(): number {
    let n: number = 0;
    for (let i = 0; i < this.persons.length; i++) {
      if (this.persons[i].death === '') {
        n++;
      }
    }
    return n;
  }

  private genLabels(): string[] {
    const labels: string[] = [];
    const max: number = this.maxGen();
    for (let g = 1; g <= max; g++) {
      labels.push(`第${g}代`);
    }
    return labels;
  }

  private genValues(): number[] {
    const max: number = this.maxGen();
    const values: number[] = [];
    for (let g = 1; g <= max; g++) {
      values.push(0);
    }
    for (let i = 0; i < this.persons.length; i++) {
      const idx: number = this.genOf(this.persons[i]) - 1;
      if (idx >= 0 && idx < values.length) {
        values[idx]++;
      }
    }
    return values;
  }

  private genderValues(): number[] {
    let male: number = 0;
    let female: number = 0;
    for (let i = 0; i < this.persons.length; i++) {
      if (this.persons[i].gender === 2) {
        female++;
      } else {
        male++;
      }
    }
    return [male, female];
  }

  private longevity(): LongevityItem[] {
    const items: LongevityItem[] = [];
    for (let i = 0; i < this.persons.length; i++) {
      const p: Person = this.persons[i];
      if (p.death === '' || p.birth === '') {
        continue;
      }
      const age: number = ageOf(p.birth, p.death);
      if (age > 0) {
        const item: LongevityItem = { person: p, age: age };
        items.push(item);
      }
    }
    items.sort((a: LongevityItem, b: LongevityItem): number => b.age - a.age);
    return items.slice(0, 5);
  }

  private hometownRows(): HometownItem[] {
    const counts: Map<string, number> = new Map<string, number>();
    let total: number = 0;
    for (let i = 0; i < this.persons.length; i++) {
      const h: string = this.persons[i].hometown.trim();
      if (h === '') {
        continue;
      }
      const c: number | undefined = counts.get(h);
      counts.set(h, c !== undefined ? c + 1 : 1);
      total++;
    }
    if (total === 0) {
      return [];
    }
    const names: string[] = [];
    counts.forEach((value: number, key: string) => {
      names.push(key);
    });
    names.sort((a: string, b: string): number => {
      const ca: number = counts.get(a) !== undefined ? counts.get(a) as number : 0;
      const cb: number = counts.get(b) !== undefined ? counts.get(b) as number : 0;
      if (cb !== ca) {
        return cb - ca;
      }
      return a.localeCompare(b);
    });
    const rows: HometownItem[] = [];
    const limit: number = names.length < 5 ? names.length : 5;
    for (let i = 0; i < limit; i++) {
      const c: number = counts.get(names[i]) !== undefined ? counts.get(names[i]) as number : 0;
      const row: HometownItem = {
        name: names[i],
        count: c,
        percent: Math.round(c * 100 / total)
      };
      rows.push(row);
    }
    return rows;
  }

  private barKey(): string {
    return 'bar-' + this.refreshTick.toString() + '-' + this.genValues().join(',');
  }

  private barKeys(): string[] {
    return [this.barKey()];
  }

  private ringKeys(): string[] {
    return ['ring-' + this.refreshTick.toString() + '-' + this.genderValues().join(',')];
  }

  @Builder
  statCard(num: string, label: string) {
    Column({ space: 4 }) {
      Text(num)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#8B5A2B')
      Text(label)
        .fontSize(12)
        .fontColor('#7A828C')
    }
    .layoutWeight(1)
    .padding({ top: 14, bottom: 14 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  build() {
    Column() {
      Row() {
        Text('统计')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          Row({ space: 8 }) {
            this.statCard(this.persons.length.toString(), '总人数')
            this.statCard(this.genCount().toString(), '世代数')
            this.statCard(this.aliveCount().toString(), '在世人')
          }
          .width('100%')

          SectionCard({ title: '世代分布' }) {
            Column() {
              if (this.persons.length === 0) {
                Text('暂无数据')
                  .fontSize(13)
                  .fontColor('#7A828C')
                  .padding(10)
              } else {
                ForEach(this.barKeys(), (k: string) => {
                  StatBar({
                    labels: this.genLabels(),
                    values: this.genValues()
                  })
                }, (k: string) => k)
              }
            }
            .width('100%')
          }

          SectionCard({ title: '男女比例' }) {
            Column() {
              ForEach(this.ringKeys(), (k: string) => {
                StatRing({
                  items: ['男', '女'],
                  values: this.genderValues(),
                  colors: ['#3B6FB6', '#E08BA8']
                })
              }, (k: string) => k)
            }
            .width('100%')
          }

          SectionCard({ title: '长寿榜 Top5' }) {
            Column() {
              if (this.longevity().length === 0) {
                Text('暂无已故成员记录')
                  .fontSize(13)
                  .fontColor('#7A828C')
                  .padding(6)
              } else {
                ForEach(this.longevity(), (item: LongevityItem, idx: number) => {
                  Row({ space: 10 }) {
                    Text(`${idx + 1}`)
                      .fontSize(12)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(idx < 3 ? '#FFFFFF' : '#7A828C')
                      .backgroundColor(idx < 3 ? '#8B5A2B' : '#F2F4F6')
                      .width(22)
                      .height(22)
                      .textAlign(TextAlign.Center)
                      .borderRadius(11)
                    Text(item.person.name)
                      .fontSize(14)
                      .fontColor('#1B1F24')
                      .layoutWeight(1)
                    Text(`享年 ${item.age} 岁`)
                      .fontSize(13)
                      .fontColor('#8B5A2B')
                  }
                  .width('100%')
                  .padding({ top: 7, bottom: 7 })
                  .alignItems(VerticalAlign.Center)
                }, (item: LongevityItem) => item.person.id.toString())
              }
            }
            .width('100%')
          }

          SectionCard({ title: '籍贯分布' }) {
            Column() {
              if (this.hometownRows().length === 0) {
                Text('暂无籍贯数据')
                  .fontSize(13)
                  .fontColor('#7A828C')
                  .padding(6)
              } else {
                ForEach(this.hometownRows(), (h: HometownItem) => {
                  Row() {
                    Text(h.name)
                      .fontSize(14)
                      .fontColor('#1B1F24')
                      .layoutWeight(1)
                    Text(`${h.count} 人`)
                      .fontSize(13)
                      .fontColor('#1B1F24')
                      .margin({ right: 10 })
                    Text(`${h.percent}%`)
                      .fontSize(12)
                      .fontColor('#7A828C')
                      .width(44)
                      .textAlign(TextAlign.End)
                  }
                  .width('100%')
                  .padding({ top: 7, bottom: 7 })
                  .alignItems(VerticalAlign.Center)
                }, (h: HometownItem) => h.name)
              }
            }
            .width('100%')
          }

          Text('数据仅存本机')
            .fontSize(12)
            .fontColor('#B0B7BF')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 4, bottom: 8 })
        }
        .width('100%')
        .padding({ left: 12, right: 12, bottom: 12 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F1EA')
  }
}
