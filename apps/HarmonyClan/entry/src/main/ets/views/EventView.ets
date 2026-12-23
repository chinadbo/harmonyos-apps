import router from '@ohos.router';
import { FamilyEvent, EVENT_EMOJI } from '../model/FamilyEvent';
import { Person } from '../model/Person';
import { EventDao } from '../db/EventDao';
import { PersonDao } from '../db/PersonDao';
import { EmptyView } from '../components/EmptyView';

@Component
export struct EventView {
  @Prop @Watch('onActiveChange') active: number = 0;
  @Link @Watch('onActiveChange') refreshTick: number;
  @State events: FamilyEvent[] = [];
  @State filterYear: number = 0;
  @State years: number[] = [];
  private all: FamilyEvent[] = [];
  private nameMap: Map<number, string> = new Map<number, string>();

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(): void {
    this.load();
  }

  async load(): Promise<void> {
    this.all = await EventDao.queryAll();
    const years: number[] = await EventDao.years();
    const persons: Person[] = await PersonDao.queryAll();
    const names: Map<number, string> = new Map<number, string>();
    for (let i = 0; i < persons.length; i++) {
      names.set(persons[i].id, persons[i].name);
    }
    this.nameMap = names;
    this.years = years;
    if (this.filterYear !== 0) {
      let exists: boolean = false;
      for (let i = 0; i < years.length; i++) {
        if (years[i] === this.filterYear) {
          exists = true;
          break;
        }
      }
      if (!exists) {
        this.filterYear = 0;
      }
    }
    this.applyFilter();
  }

  private applyFilter(): void {
    if (this.filterYear === 0) {
      this.events = this.all;
      return;
    }
    const list: FamilyEvent[] = [];
    for (let i = 0; i < this.all.length; i++) {
      if (this.all[i].year === this.filterYear) {
        list.push(this.all[i]);
      }
    }
    this.events = list;
  }

  private emojiOf(type: string): string {
    const e: string | undefined = EVENT_EMOJI[type];
    return e !== undefined ? e : '📌';
  }

  private personNameOf(id: number): string {
    const v: string | undefined = this.nameMap.get(id);
    return v !== undefined ? v : '';
  }

  private dateOf(e: FamilyEvent): string {
    if (e.dateStr !== '') {
      return e.dateStr;
    }
    if (e.year > 0) {
      return `${e.year}年`;
    }
    return '';
  }

  build() {
    Column() {
      Row() {
        Text('大事记')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
        Button('+')
          .width(34)
          .height(34)
          .fontSize(20)
          .fontColor('#FFFFFF')
          .backgroundColor('#8B5A2B')
          .padding(0)
          .onClick(() => {
            router.pushUrl({ url: 'pages/EventEdit' });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      Scroll() {
        Row({ space: 8 }) {
          Text('全部')
            .fontSize(13)
            .fontColor(this.filterYear === 0 ? '#FFFFFF' : '#1B1F24')
            .backgroundColor(this.filterYear === 0 ? '#8B5A2B' : '#FFFFFF')
            .borderRadius(14)
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .onClick(() => {
              this.filterYear = 0;
              this.applyFilter();
            })
          ForEach(this.years, (y: number) => {
            Text(`${y}年`)
              .fontSize(13)
              .fontColor(this.filterYear === y ? '#FFFFFF' : '#1B1F24')
              .backgroundColor(this.filterYear === y ? '#8B5A2B' : '#FFFFFF')
              .borderRadius(14)
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick(() => {
                this.filterYear = y;
                this.applyFilter();
              })
          }, (y: number) => y.toString())
        }
        .padding({ left: 16, right: 16 })
      }
      .width('100%')
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .margin({ bottom: 8 })

      if (this.events.length === 0) {
        Column() {
          EmptyView({ icon: '📜', text: '还没有大事', hint: '记录婚嫁、迁徙、建房等家族往事' })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 10 }) {
            ForEach(this.events, (e: FamilyEvent) => {
              Row({ space: 12 }) {
                Text(this.emojiOf(e.type))
                  .fontSize(24)
                  .width(36)
                  .textAlign(TextAlign.Center)
                Column({ space: 3 }) {
                  Text(e.title)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1B1F24')
                  if (this.dateOf(e) !== '') {
                    Text(this.dateOf(e))
                      .fontSize(12)
                      .fontColor('#7A828C')
                  }
                  if (e.note !== '') {
                    Text(e.note)
                      .fontSize(13)
                      .fontColor('#1B1F24')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                if (e.personId > 0 && this.personNameOf(e.personId) !== '') {
                  Text(this.personNameOf(e.personId))
                    .fontSize(12)
                    .fontColor('#8B5A2B')
                    .backgroundColor('#F5EFE4')
                    .borderRadius(8)
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                }
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .alignItems(VerticalAlign.Top)
              .onClick(() => {
                router.pushUrl({ url: 'pages/EventEdit', params: { id: e.id } });
              })
            }, (e: FamilyEvent) => e.id.toString())
          }
          .width('100%')
          .padding({ left: 12, right: 12, bottom: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F1EA')
  }
}
