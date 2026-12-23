import router from '@ohos.router';
import { promptAction } from '@ohos.promptAction';
import { Person } from '../model/Person';
import { FamilyEvent, EVENT_TYPES } from '../model/FamilyEvent';
import { EventDao } from '../db/EventDao';
import { PersonDao } from '../db/PersonDao';
import { nowTs } from '../util/DateUtil';
import { SectionCard } from '../components/SectionCard';
import { PersonPicker } from '../components/PersonPicker';

@Entry
@Component
struct EventEdit {
  @State event: FamilyEvent = new FamilyEvent();
  @State isEdit: boolean = false;
  @State persons: Person[] = [];
  @State titleText: string = '';
  @State typeValue: string = '婚嫁';
  @State dateText: string = '';
  @State noteText: string = '';
  @State personId: number = 0;
  @State pickPerson: boolean = false;

  aboutToAppear(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    this.persons = await PersonDao.queryAll();
    let id: number = 0;
    const params: Record<string, Object> = router.getParams() as Record<string, Object>;
    if (params !== null && params !== undefined) {
      const raw: Object | undefined = params['id'];
      if (raw !== undefined) {
        const n: number = parseInt(raw.toString(), 10);
        if (!isNaN(n)) {
          id = n;
        }
      }
    }
    if (id > 0) {
      const all: FamilyEvent[] = await EventDao.queryAll();
      for (let i = 0; i < all.length; i++) {
        if (all[i].id === id) {
          const e: FamilyEvent = all[i];
          this.event = e;
          this.isEdit = true;
          this.titleText = e.title;
          this.typeValue = e.type !== '' ? e.type : EVENT_TYPES[0];
          this.dateText = e.dateStr;
          this.noteText = e.note;
          this.personId = e.personId;
          break;
        }
      }
    }
  }

  private personNameOf(id: number): string {
    if (id <= 0) {
      return '家族事件（不关联成员）';
    }
    for (let i = 0; i < this.persons.length; i++) {
      if (this.persons[i].id === id) {
        return this.persons[i].name;
      }
    }
    return '未知成员';
  }

  private parseYearOf(dateText: string): number {
    const s: string = dateText.trim();
    if (s.length < 4) {
      return 0;
    }
    const n: number = parseInt(s.slice(0, 4), 10);
    return isNaN(n) ? 0 : n;
  }

  private onDateBlur(): void {
    const s: string = this.dateText.trim();
    if (s === '') {
      return;
    }
    if (s.length < 4) {
      promptAction.showToast({ message: '日期格式建议 YYYY-MM-DD' });
    }
    const y: number = this.parseYearOf(s);
    this.event.year = y;
  }

  private async doSave(): Promise<void> {
    const title: string = this.titleText.trim();
    if (title === '') {
      promptAction.showToast({ message: '请输入标题' });
      return;
    }
    const e: FamilyEvent = new FamilyEvent();
    e.id = this.event.id;
    e.personId = this.personId;
    e.title = title;
    e.type = this.typeValue;
    e.dateStr = this.dateText.trim();
    e.year = this.parseYearOf(e.dateStr);
    e.note = this.noteText.trim();
    e.createdAt = this.event.createdAt;

    let ok: boolean = false;
    if (this.isEdit) {
      const rows: number = await EventDao.update(e);
      ok = rows > 0;
    } else {
      const newId: number = await EventDao.insert(e);
      ok = newId > 0;
    }
    if (!ok) {
      promptAction.showToast({ message: '保存失败' });
      return;
    }
    AppStorage.setOrCreate('clan_refresh', nowTs());
    promptAction.showToast({ message: '已保存' });
    router.back();
  }

  private confirmDelete(): void {
    AlertDialog.show({
      title: '删除事件',
      message: `确定删除「${this.event.title}」吗？`,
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
    const rows: number = await EventDao.remove(this.event.id);
    if (rows > 0) {
      AppStorage.setOrCreate('clan_refresh', nowTs());
      promptAction.showToast({ message: '已删除' });
    } else {
      promptAction.showToast({ message: '删除失败' });
    }
    router.back();
  }

  @Builder
  fieldLabel(label: string) {
    Text(label)
      .fontSize(13)
      .fontColor('#7A828C')
      .width('100%')
      .margin({ top: 10, bottom: 4 })
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Text('‹ 返回')
            .fontSize(15)
            .fontColor('#8B5A2B')
            .padding({ top: 6, bottom: 6, right: 10 })
            .onClick(() => {
              router.back();
            })
          Text(this.isEdit ? '编辑事件' : '新增事件')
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

        Scroll() {
          Column({ space: 12 }) {
            SectionCard({ title: '事件信息' }) {
              Column() {
                this.fieldLabel('标题 *')
                TextInput({ placeholder: '如：始祖迁居泉州', text: this.titleText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.titleText = value;
                  })

                this.fieldLabel('类型')
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(EVENT_TYPES, (t: string) => {
                    Text(t)
                      .fontSize(13)
                      .fontColor(this.typeValue === t ? '#FFFFFF' : '#1B1F24')
                      .backgroundColor(this.typeValue === t ? '#8B5A2B' : '#F2F4F6')
                      .borderRadius(14)
                      .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                      .margin({ right: 8, bottom: 8 })
                      .onClick(() => {
                        this.typeValue = t;
                      })
                  }, (t: string) => t)
                }
                .width('100%')
                .padding({ top: 2 })

                this.fieldLabel('日期')
                TextInput({ placeholder: 'YYYY-MM-DD（可只填年份）', text: this.dateText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.dateText = value;
                  })
                  .onBlur(() => {
                    this.onDateBlur();
                  })

                this.fieldLabel('关联成员（可选）')
                Row({ space: 8 }) {
                  Text(this.personNameOf(this.personId))
                    .fontSize(14)
                    .fontColor(this.personId > 0 ? '#1B1F24' : '#7A828C')
                    .layoutWeight(1)
                  if (this.personId > 0) {
                    Text('清除')
                      .fontSize(12)
                      .fontColor('#C0392B')
                      .padding({ left: 6, right: 6, top: 4, bottom: 4 })
                      .onClick(() => {
                        this.personId = 0;
                      })
                  }
                  Text('选择')
                    .fontSize(12)
                    .fontColor('#8B5A2B')
                    .backgroundColor('#F5EFE4')
                    .borderRadius(8)
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .onClick(() => {
                      this.pickPerson = true;
                    })
                }
                .width('100%')
                .padding({ top: 8, bottom: 8 })
                .alignItems(VerticalAlign.Center)

                this.fieldLabel('备注')
                TextArea({ placeholder: '事件经过、补充说明等', text: this.noteText })
                  .width('100%')
                  .height(90)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.noteText = value;
                  })
              }
              .width('100%')
            }

            Row({ space: 12 }) {
              Button('取消')
                .layoutWeight(1)
                .height(44)
                .fontSize(15)
                .fontColor('#8B5A2B')
                .backgroundColor('#FFFFFF')
                .onClick(() => {
                  router.back();
                })
              Button('保存')
                .layoutWeight(1)
                .height(44)
                .fontSize(15)
                .fontColor('#FFFFFF')
                .backgroundColor('#8B5A2B')
                .onClick(() => {
                  this.doSave();
                })
            }
            .width('100%')

            if (this.isEdit) {
              Button('删除事件')
                .width('100%')
                .height(44)
                .fontSize(15)
                .fontColor('#C0392B')
                .backgroundColor('#FFFFFF')
                .onClick(() => {
                  this.confirmDelete();
                })
            }
          }
          .width('100%')
          .padding({ left: 12, right: 12, bottom: 20 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F1EA')

      if (this.pickPerson) {
        PersonPicker({
          visible: true,
          persons: this.persons,
          titleText: '选择关联成员',
          pickedId: $personId,
          onPick: (id: number) => {
            this.personId = id;
            this.pickPerson = false;
          },
          onClose: () => {
            this.pickPerson = false;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
