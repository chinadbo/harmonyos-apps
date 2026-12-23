import router from '@ohos.router';
import { Person } from '../model/Person';
import { PersonDao } from '../db/PersonDao';
import { PersonRow } from '../components/PersonRow';
import { SectionCard } from '../components/SectionCard';
import { EmptyView } from '../components/EmptyView';

@Component
export struct PersonView {
  @Prop @Watch('onActiveChange') active: number = 0;
  @Link @Watch('onActiveChange') refreshTick: number;
  @State kw: string = '';
  @State groupKeys: number[] = [];
  @State groupItems: Person[][] = [];
  @State total: number = 0;
  private all: Person[] = [];

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(): void {
    this.load();
  }

  async load(): Promise<void> {
    this.all = await PersonDao.queryAll();
    this.rebuild();
  }

  private matchKeyword(p: Person, k: string): boolean {
    return p.name.toLowerCase().includes(k) ||
      p.title.toLowerCase().includes(k) ||
      p.hometown.toLowerCase().includes(k);
  }

  private rebuild(): void {
    const k: string = this.kw.trim().toLowerCase();
    const map: Map<number, Person[]> = new Map<number, Person[]>();
    let count: number = 0;
    for (let i = 0; i < this.all.length; i++) {
      const p: Person = this.all[i];
      if (k !== '' && !this.matchKeyword(p, k)) {
        continue;
      }
      const gen: number = p.generation > 0 ? p.generation : 1;
      const list: Person[] | undefined = map.get(gen);
      if (list === undefined) {
        const created: Person[] = [];
        created.push(p);
        map.set(gen, created);
      } else {
        list.push(p);
      }
      count++;
    }
    const keys: number[] = [];
    map.forEach((value: Person[], key: number) => {
      keys.push(key);
    });
    keys.sort((a: number, b: number): number => a - b);
    const items: Person[][] = [];
    for (let i = 0; i < keys.length; i++) {
      const l: Person[] | undefined = map.get(keys[i]);
      items.push(l !== undefined ? l : []);
    }
    this.groupKeys = keys;
    this.groupItems = items;
    this.total = count;
  }

  private subOf(p: Person): string {
    if (p.title !== '' && p.hometown !== '') {
      return p.title + ' · ' + p.hometown;
    }
    if (p.title !== '') {
      return p.title;
    }
    return p.hometown;
  }

  @Builder
  groupCard(gen: number, idx: number) {
    SectionCard({ title: `第 ${gen} 世代 · ${this.groupItems[idx].length} 人` }) {
      Column() {
        ForEach(this.groupItems[idx], (p: Person) => {
          Column() {
            PersonRow({ person: p, sub: this.subOf(p) })
          }
          .width('100%')
          .onClick(() => {
            router.pushUrl({ url: 'pages/PersonDetail', params: { id: p.id } });
          })
        }, (p: Person) => p.id.toString())
      }
      .width('100%')
    }
  }

  build() {
    Column() {
      Row() {
        Text('成员')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
        Text(`共 ${this.total} 人`)
          .fontSize(12)
          .fontColor('#7A828C')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      Row({ space: 8 }) {
        TextInput({ placeholder: '搜索姓名 / 字辈 / 籍贯', text: this.kw })
          .layoutWeight(1)
          .height(40)
          .fontSize(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .onChange((value: string) => {
            this.kw = value;
            this.rebuild();
          })
        Button('+ 新增')
          .height(40)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#8B5A2B')
          .onClick(() => {
            router.pushUrl({ url: 'pages/PersonEdit' });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })

      Scroll() {
        Column({ space: 10 }) {
          if (this.total === 0) {
            if (this.kw.trim() !== '') {
              EmptyView({ icon: '🔍', text: '没有找到成员', hint: '换个关键词试试' })
            } else {
              EmptyView({ icon: '👥', text: '还没有成员', hint: '点击「+ 新增」添加第一位成员' })
            }
          } else {
            ForEach(this.groupKeys, (gen: number, idx: number) => {
              this.groupCard(gen, idx)
            }, (gen: number) => gen.toString())
          }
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
