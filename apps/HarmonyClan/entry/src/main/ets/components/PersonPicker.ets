import { Person } from '../model/Person';
import { PersonRow } from './PersonRow';
import { EmptyView } from './EmptyView';

@Component
export struct PersonPicker {
  @Prop persons: Person[] = [];
  @Prop visible: boolean = false;
  @Prop titleText: string = '选择成员';
  @Link pickedId: number;
  @Prop onPick: (id: number) => void = () => {};
  @Prop onClose: () => void = () => {};
  @State kw: string = '';

  private filtered(): Person[] {
    const k: string = this.kw.trim().toLowerCase();
    if (k === '') {
      return this.persons;
    }
    const result: Person[] = [];
    for (let i = 0; i < this.persons.length; i++) {
      const p: Person = this.persons[i];
      if (p.name.toLowerCase().includes(k) ||
        p.title.toLowerCase().includes(k) ||
        p.hometown.toLowerCase().includes(k)) {
        result.push(p);
      }
    }
    return result;
  }

  build() {
    if (this.visible) {
      Stack({ alignContent: Alignment.Bottom }) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#66000000')
          .onClick(() => {
            this.onClose();
          })

        Column() {
          Row() {
            Text(this.titleText)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Text('关闭')
              .fontSize(14)
              .fontColor('#7A828C')
              .onClick(() => {
                this.onClose();
              })
          }
          .width('100%')
          .margin({ bottom: 10 })

          TextInput({ placeholder: '搜索姓名 / 字辈 / 籍贯', text: this.kw })
            .width('100%')
            .height(40)
            .fontSize(14)
            .backgroundColor('#F2F4F6')
            .borderRadius(8)
            .onChange((value: string) => {
              this.kw = value;
            })

          Scroll() {
            Column() {
              if (this.filtered().length === 0) {
                EmptyView({ text: '未找到成员', hint: '换个关键词试试' })
              } else {
                ForEach(this.filtered(), (p: Person) => {
                  PersonRow({
                    person: p,
                    sub: p.title !== '' ? p.title : p.hometown
                  })
                    .onClick(() => {
                      this.pickedId = p.id;
                      this.onPick(p.id);
                    })
                }, (p: Person) => p.id.toString())
              }
            }
            .width('100%')
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 8 })
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('60%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius({ topLeft: 16, topRight: 16 })
        .onClick(() => {
        })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
    }
  }
}
