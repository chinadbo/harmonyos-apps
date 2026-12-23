import router from '@ohos.router';
import { promptAction } from '@ohos.promptAction';
import { Person } from '../model/Person';
import { PersonDao } from '../db/PersonDao';
import { nowTs } from '../util/DateUtil';
import { SectionCard } from '../components/SectionCard';
import { PersonPicker } from '../components/PersonPicker';

@Entry
@Component
struct PersonEdit {
  @State person: Person = new Person();
  @State isEdit: boolean = false;
  @State persons: Person[] = [];
  @State nameText: string = '';
  @State gender: number = 1;
  @State genText: string = '1';
  @State titleText: string = '';
  @State birthText: string = '';
  @State deathText: string = '';
  @State hometownText: string = '';
  @State noteText: string = '';
  @State fatherId: number = 0;
  @State motherId: number = 0;
  @State spouseId: number = 0;
  @State showFather: boolean = false;
  @State showMother: boolean = false;
  @State showSpouse: boolean = false;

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
      const p: Person | null = await PersonDao.queryById(id);
      if (p !== null) {
        this.person = p;
        this.isEdit = true;
        this.nameText = p.name;
        this.gender = p.gender;
        this.genText = p.generation > 0 ? p.generation.toString() : '1';
        this.titleText = p.title;
        this.birthText = p.birth;
        this.deathText = p.death;
        this.hometownText = p.hometown;
        this.noteText = p.note;
        this.fatherId = p.fatherId;
        this.motherId = p.motherId;
        this.spouseId = p.spouseId;
      }
    }
  }

  private findPerson(id: number): Person | null {
    for (let i = 0; i < this.persons.length; i++) {
      if (this.persons[i].id === id) {
        return this.persons[i];
      }
    }
    return null;
  }

  private nameOf(id: number, placeholder: string): string {
    if (id <= 0) {
      return placeholder;
    }
    const p: Person | null = this.findPerson(id);
    return p !== null ? p.name : placeholder;
  }

  private async doSave(): Promise<void> {
    const name: string = this.nameText.trim();
    if (name === '') {
      promptAction.showToast({ message: '请输入姓名' });
      return;
    }
    let gen: number = parseInt(this.genText.trim(), 10);
    if (isNaN(gen) || gen < 1) {
      gen = 1;
    }
    if (this.fatherId > 0) {
      const father: Person | null = this.findPerson(this.fatherId);
      if (father !== null && father.generation > 0) {
        gen = father.generation + 1;
      }
    }
    const p: Person = new Person();
    p.id = this.person.id;
    p.name = name;
    p.gender = this.gender;
    p.generation = gen;
    p.title = this.titleText.trim();
    p.birth = this.birthText.trim();
    p.death = this.deathText.trim();
    p.hometown = this.hometownText.trim();
    p.photo = this.person.photo;
    p.note = this.noteText.trim();
    p.fatherId = this.fatherId;
    p.motherId = this.motherId;
    p.spouseId = this.spouseId;
    p.createdAt = this.person.createdAt;

    let ok: boolean = false;
    if (this.isEdit) {
      const rows: number = await PersonDao.update(p);
      ok = rows > 0;
    } else {
      const newId: number = await PersonDao.insert(p);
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

  @Builder
  fieldLabel(label: string) {
    Text(label)
      .fontSize(13)
      .fontColor('#7A828C')
      .width('100%')
      .margin({ top: 10, bottom: 4 })
  }

  @Builder
  pickerRow(label: string, currentId: number, placeholder: string, onChoose: () => void) {
    Row({ space: 8 }) {
      Text(label)
        .fontSize(13)
        .fontColor('#7A828C')
        .width(52)
      Text(this.nameOf(currentId, placeholder))
        .fontSize(14)
        .fontColor(currentId > 0 ? '#1B1F24' : '#B0B7BF')
        .layoutWeight(1)
      if (currentId > 0) {
        Text('清除')
          .fontSize(12)
          .fontColor('#C0392B')
          .padding({ left: 6, right: 6, top: 4, bottom: 4 })
          .onClick(() => {
            if (label === '父亲') {
              this.fatherId = 0;
            } else if (label === '母亲') {
              this.motherId = 0;
            } else {
              this.spouseId = 0;
            }
          })
      }
      Text('选择')
        .fontSize(12)
        .fontColor('#8B5A2B')
        .backgroundColor('#F5EFE4')
        .borderRadius(8)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .onClick(() => {
          onChoose();
        })
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .alignItems(VerticalAlign.Center)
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
          Text(this.isEdit ? '编辑成员' : '新增成员')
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
            SectionCard({ title: '成员信息' }) {
              Column() {
                this.fieldLabel('姓名 *')
                TextInput({ placeholder: '请输入姓名', text: this.nameText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.nameText = value;
                  })

                this.fieldLabel('性别')
                Row({ space: 20 }) {
                  Row({ space: 6 }) {
                    Radio({ value: '男', group: 'person_gender' })
                      .checked(this.gender === 1)
                      .onChange((isChecked: boolean) => {
                        if (isChecked) {
                          this.gender = 1;
                        }
                      })
                    Text('男')
                      .fontSize(14)
                      .fontColor('#1B1F24')
                  }
                  .onClick(() => {
                    this.gender = 1;
                  })

                  Row({ space: 6 }) {
                    Radio({ value: '女', group: 'person_gender' })
                      .checked(this.gender === 2)
                      .onChange((isChecked: boolean) => {
                        if (isChecked) {
                          this.gender = 2;
                        }
                      })
                    Text('女')
                      .fontSize(14)
                      .fontColor('#1B1F24')
                  }
                  .onClick(() => {
                    this.gender = 2;
                  })
                }
                .width('100%')
                .padding({ top: 4, bottom: 4 })

                this.fieldLabel('世代（1 起）')
                TextInput({ placeholder: '1', text: this.genText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .type(InputType.Number)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.genText = value;
                  })

                this.fieldLabel('字辈')
                TextInput({ placeholder: '如：德', text: this.titleText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.titleText = value;
                  })

                this.fieldLabel('出生')
                TextInput({ placeholder: 'YYYY-MM-DD', text: this.birthText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.birthText = value;
                  })

                this.fieldLabel('逝世')
                TextInput({ placeholder: 'YYYY-MM-DD（空=在世）', text: this.deathText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.deathText = value;
                  })

                this.fieldLabel('籍贯')
                TextInput({ placeholder: '如：福建泉州', text: this.hometownText })
                  .width('100%')
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F2F4F6')
                  .borderRadius(8)
                  .onChange((value: string) => {
                    this.hometownText = value;
                  })

                Divider()
                  .color('#EEF0F2')
                  .margin({ top: 12 })

                this.pickerRow('父亲', this.fatherId, '未选择', () => {
                  this.showFather = true;
                })
                Divider()
                  .color('#EEF0F2')
                this.pickerRow('母亲', this.motherId, '未选择', () => {
                  this.showMother = true;
                })
                Divider()
                  .color('#EEF0F2')
                this.pickerRow('配偶', this.spouseId, '未选择', () => {
                  this.showSpouse = true;
                })

                this.fieldLabel('备注')
                TextArea({ placeholder: '生平、事迹等', text: this.noteText })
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
            .margin({ bottom: 20 })
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F1EA')

      if (this.showFather) {
        PersonPicker({
          visible: true,
          persons: this.persons,
          titleText: '选择父亲',
          pickedId: $fatherId,
          onPick: (id: number) => {
            this.fatherId = id;
            this.showFather = false;
          },
          onClose: () => {
            this.showFather = false;
          }
        })
      }
      if (this.showMother) {
        PersonPicker({
          visible: true,
          persons: this.persons,
          titleText: '选择母亲',
          pickedId: $motherId,
          onPick: (id: number) => {
            this.motherId = id;
            this.showMother = false;
          },
          onClose: () => {
            this.showMother = false;
          }
        })
      }
      if (this.showSpouse) {
        PersonPicker({
          visible: true,
          persons: this.persons,
          titleText: '选择配偶',
          pickedId: $spouseId,
          onPick: (id: number) => {
            this.spouseId = id;
            this.showSpouse = false;
          },
          onClose: () => {
            this.showSpouse = false;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
