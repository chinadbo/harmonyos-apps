import router from '@ohos.router';
import { promptAction } from '@ohos.promptAction';
import { Person } from '../model/Person';
import { FamilyEvent, EVENT_EMOJI } from '../model/FamilyEvent';
import { PersonDao } from '../db/PersonDao';
import { EventDao } from '../db/EventDao';
import { ageOf, nowTs } from '../util/DateUtil';
import { SectionCard } from '../components/SectionCard';
import { PersonRow } from '../components/PersonRow';
import { EmptyView } from '../components/EmptyView';

@Entry
@Component
struct PersonDetail {
  @State person: Person = new Person();
  @State father: Person | null = null;
  @State mother: Person | null = null;
  @State spouse: Person | null = null;
  @State children: Person[] = [];
  @State events: FamilyEvent[] = [];
  @State loaded: boolean = false;
  @State notFound: boolean = false;
  private personId: number = 0;
  private pageShown: boolean = false;

  aboutToAppear(): void {
    const params: Record<string, Object> = router.getParams() as Record<string, Object>;
    let id: number = 0;
    if (params !== null && params !== undefined) {
      const raw: Object | undefined = params['id'];
      if (raw !== undefined) {
        const n: number = parseInt(raw.toString(), 10);
        if (!isNaN(n)) {
          id = n;
        }
      }
    }
    this.personId = id;
    this.load();
  }

  onPageShow(): void {
    if (this.pageShown) {
      this.load();
    }
    this.pageShown = true;
  }

  async load(): Promise<void> {
    if (this.personId <= 0) {
      this.notFound = true;
      this.loaded = true;
      return;
    }
    const p: Person | null = await PersonDao.queryById(this.personId);
    if (p === null) {
      this.notFound = true;
      this.loaded = true;
      return;
    }
    this.notFound = false;
    this.person = p;
    let father: Person | null = null;
    if (p.fatherId > 0) {
      father = await PersonDao.queryById(p.fatherId);
    }
    let mother: Person | null = null;
    if (p.motherId > 0) {
      mother = await PersonDao.queryById(p.motherId);
    }
    let spouse: Person | null = null;
    if (p.spouseId > 0) {
      spouse = await PersonDao.queryById(p.spouseId);
    }
    this.father = father;
    this.mother = mother;
    this.spouse = spouse;

    const all: Person[] = await PersonDao.queryAll();
    const kids: Person[] = [];
    for (let i = 0; i < all.length; i++) {
      const c: Person = all[i];
      if (c.id !== this.personId && (c.fatherId === this.personId || c.motherId === this.personId)) {
        kids.push(c);
      }
    }
    this.children = kids;
    this.events = await EventDao.ofPerson(this.personId);
    this.loaded = true;
  }

  private genderText(): string {
    return this.person.gender === 2 ? '女' : '男';
  }

  private genderColor(): string {
    return this.person.gender === 2 ? '#E08BA8' : '#3B6FB6';
  }

  private ageText(): string {
    if (this.person.birth === '' && this.person.death === '') {
      return '—';
    }
    if (this.person.death !== '') {
      if (this.person.birth === '') {
        return '—';
      }
      const age: number = ageOf(this.person.birth, this.person.death);
      return age > 0 ? `享年 ${age} 岁` : '—';
    }
    const age: number = ageOf(this.person.birth, '');
    return age > 0 ? `在世，${age} 岁` : '在世';
  }

  private lifeText(): string {
    const b: string = this.person.birth !== '' ? this.person.birth : '？';
    const d: string = this.person.death !== '' ? this.person.death : '在世';
    return `${b} ~ ${d}`;
  }

  private emojiOf(type: string): string {
    const e: string | undefined = EVENT_EMOJI[type];
    return e !== undefined ? e : '📌';
  }

  private eventDate(e: FamilyEvent): string {
    if (e.dateStr !== '') {
      return e.dateStr;
    }
    if (e.year > 0) {
      return `${e.year}年`;
    }
    return '';
  }

  private openPerson(id: number): void {
    if (id <= 0) {
      return;
    }
    router.pushUrl({ url: 'pages/PersonDetail', params: { id: id } });
  }

  private confirmDelete(): void {
    AlertDialog.show({
      title: '删除成员',
      message: `确定删除「${this.person.name}」吗？相关事件也会一并删除。`,
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#C0392B',
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  private async doDelete(): Promise<void> {
    const rows: number = await PersonDao.remove(this.personId);
    if (rows > 0) {
      AppStorage.setOrCreate('clan_refresh', nowTs());
      promptAction.showToast({ message: '已删除' });
    } else {
      promptAction.showToast({ message: '删除失败' });
    }
    router.back();
  }

  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor('#7A828C')
        .width(56)
      Text(value !== '' ? value : '—')
        .fontSize(14)
        .fontColor('#1B1F24')
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 7, bottom: 7 })
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  relativeRow(label: string, p: Person | null, fallback: string) {
    Row({ space: 8 }) {
      Text(label)
        .fontSize(13)
        .fontColor('#7A828C')
        .width(56)
      if (p !== null) {
        Text(p.name)
          .fontSize(14)
          .fontColor('#1B1F24')
          .layoutWeight(1)
        Text('›')
          .fontSize(18)
          .fontColor('#B0B7BF')
      } else {
        Text(fallback)
          .fontSize(14)
          .fontColor('#B0B7BF')
          .layoutWeight(1)
      }
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      if (p !== null) {
        this.openPerson(p.id);
      }
    })
  }

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(15)
          .fontColor('#8B5A2B')
          .padding({ top: 6, bottom: 6, right: 10 })
          .onClick(() => {
            router.back();
          })
        Text('成员详情')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('')
          .width(56)
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 10, bottom: 8 })
      .alignItems(VerticalAlign.Center)

      if (!this.loaded) {
        Column() {
          Text('加载中…')
            .fontSize(14)
            .fontColor('#7A828C')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.notFound) {
        Column() {
          EmptyView({ icon: '👤', text: '成员不存在', hint: '可能已被删除' })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 12 }) {
            Column({ space: 8 }) {
              Row({ space: 10 }) {
                Text(this.person.name)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1B1F24')
                Text(this.genderText())
                  .fontSize(12)
                  .fontColor('#FFFFFF')
                  .backgroundColor(this.genderColor())
                  .borderRadius(9)
                  .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                Text(`第 ${this.person.generation} 世代`)
                  .fontSize(12)
                  .fontColor('#8B5A2B')
                  .backgroundColor('#F5EFE4')
                  .borderRadius(9)
                  .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)

            SectionCard({ title: '基本信息' }) {
              Column() {
                this.infoRow('字辈', this.person.title)
                this.infoRow('生卒', this.lifeText())
                this.infoRow('享年', this.ageText())
                this.infoRow('籍贯', this.person.hometown)
                this.infoRow('备注', this.person.note)
              }
              .width('100%')
            }

            SectionCard({ title: '亲属' }) {
              Column() {
                this.relativeRow('父亲', this.father, '未填写')
                Divider()
                  .color('#EEF0F2')
                this.relativeRow('母亲', this.mother, '未填写')
                Divider()
                  .color('#EEF0F2')
                this.relativeRow('配偶', this.spouse, '未填写')
                Divider()
                  .color('#EEF0F2')
                if (this.children.length === 0) {
                  this.relativeRow('子女', null, '无')
                } else {
                  Column() {
                    Text('子女')
                      .fontSize(13)
                      .fontColor('#7A828C')
                      .width('100%')
                      .margin({ top: 8, bottom: 2 })
                    ForEach(this.children, (c: Person) => {
                      Column() {
                        PersonRow({ person: c, sub: c.title !== '' ? c.title : c.hometown })
                      }
                      .width('100%')
                      .onClick(() => {
                        this.openPerson(c.id);
                      })
                    }, (c: Person) => c.id.toString())
                  }
                  .width('100%')
                }
              }
              .width('100%')
            }

            SectionCard({ title: 'TA 的大事' }) {
              Column() {
                if (this.events.length === 0) {
                  Text('暂无相关事件')
                    .fontSize(13)
                    .fontColor('#7A828C')
                    .padding({ top: 6, bottom: 6 })
                } else {
                  ForEach(this.events, (e: FamilyEvent) => {
                    Row({ space: 10 }) {
                      Text(this.emojiOf(e.type))
                        .fontSize(20)
                        .width(30)
                        .textAlign(TextAlign.Center)
                      Column({ space: 2 }) {
                        Text(e.title)
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1B1F24')
                        if (this.eventDate(e) !== '') {
                          Text(this.eventDate(e))
                            .fontSize(12)
                            .fontColor('#7A828C')
                        }
                        if (e.note !== '') {
                          Text(e.note)
                            .fontSize(12)
                            .fontColor('#7A828C')
                            .maxLines(2)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                      Text('›')
                        .fontSize(18)
                        .fontColor('#B0B7BF')
                    }
                    .width('100%')
                    .padding({ top: 8, bottom: 8 })
                    .alignItems(VerticalAlign.Top)
                    .onClick(() => {
                      router.pushUrl({ url: 'pages/EventEdit', params: { id: e.id } });
                    })
                  }, (e: FamilyEvent) => e.id.toString())
                }
              }
              .width('100%')
            }

            Row({ space: 12 }) {
              Button('编辑')
                .layoutWeight(1)
                .height(44)
                .fontSize(15)
                .fontColor('#FFFFFF')
                .backgroundColor('#8B5A2B')
                .onClick(() => {
                  router.pushUrl({ url: 'pages/PersonEdit', params: { id: this.personId } });
                })
              Button('删除')
                .layoutWeight(1)
                .height(44)
                .fontSize(15)
                .fontColor('#C0392B')
                .backgroundColor('#FFFFFF')
                .onClick(() => {
                  this.confirmDelete();
                })
            }
            .width('100%')
            .margin({ bottom: 20 })
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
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
