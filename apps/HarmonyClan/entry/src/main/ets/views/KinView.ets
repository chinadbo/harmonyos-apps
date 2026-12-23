import router from '@ohos.router';
import { promptAction } from '@ohos.promptAction';
import { Person } from '../model/Person';
import { KinResult } from '../model/KinResult';
import { PersonDao } from '../db/PersonDao';
import { KinService } from '../service/KinService';
import { SectionCard } from '../components/SectionCard';
import { PersonPicker } from '../components/PersonPicker';
import { EmptyView } from '../components/EmptyView';

@Component
export struct KinView {
  @Prop @Watch('onActiveChange') active: number = 0;
  @Link @Watch('onActiveChange') refreshTick: number;
  @State persons: Person[] = [];
  @State fromId: number = 0;
  @State toId: number = 0;
  @State result: KinResult | null = null;
  @State showFrom: boolean = false;
  @State showTo: boolean = false;

  aboutToAppear(): void {
    const kinFrom: number | undefined = AppStorage.get<number>('kin_from');
    if (kinFrom !== undefined && kinFrom > 0) {
      this.fromId = kinFrom;
      AppStorage.delete('kin_from');
    }
    this.load();
  }

  onActiveChange(): void {
    const kinFrom: number | undefined = AppStorage.get<number>('kin_from');
    if (kinFrom !== undefined && kinFrom > 0) {
      this.fromId = kinFrom;
      AppStorage.delete('kin_from');
    }
    this.load();
  }

  async load(): Promise<void> {
    const list: Person[] = await PersonDao.queryAll();
    this.persons = list;
    if (this.fromId > 0 && this.findPerson(this.fromId) === null) {
      this.fromId = 0;
    }
    if (this.toId > 0 && this.findPerson(this.toId) === null) {
      this.toId = 0;
    }
    if (this.result !== null && this.fromId > 0 && this.toId > 0 && this.fromId !== this.toId) {
      this.result = KinService.kinCall(list, this.fromId, this.toId);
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

  private nameOf(id: number): string {
    const p: Person | null = this.findPerson(id);
    return p !== null ? p.name : '点击选择';
  }

  private onPickFrom(id: number): void {
    this.fromId = id;
    this.showFrom = false;
    this.calc();
  }

  private onPickTo(id: number): void {
    this.toId = id;
    this.showTo = false;
    this.calc();
  }

  private calc(): void {
    if (this.fromId <= 0 || this.toId <= 0) {
      return;
    }
    if (this.fromId === this.toId) {
      promptAction.showToast({ message: '不能选同一个人' });
      this.result = null;
      return;
    }
    this.result = KinService.kinCall(this.persons, this.fromId, this.toId);
  }

  private onCalcClick(): void {
    if (this.fromId <= 0 || this.toId <= 0) {
      promptAction.showToast({ message: '请先选择两个人' });
      return;
    }
    this.calc();
  }

  private swap(): void {
    if (this.fromId <= 0 || this.toId <= 0) {
      promptAction.showToast({ message: '请先选择两个人' });
      return;
    }
    const tmp: number = this.fromId;
    this.fromId = this.toId;
    this.toId = tmp;
    this.calc();
  }

  private res(): KinResult {
    return this.result !== null ? this.result : new KinResult();
  }

  @Styles
  cardStyle() {
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  @Builder
  resultCard(r: KinResult) {
    Column({ space: 10 }) {
      Text(`你叫他：${r.myToThem !== '' ? r.myToThem : '（远亲）'}`)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1B1F24')
        .width('100%')

      Text(`他叫你：${r.themToMe !== '' ? r.themToMe : '（远亲）'}`)
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1B1F24')
        .width('100%')

      if (r.pathDesc !== '') {
        Text(`关系路径：${r.pathDesc}`)
          .fontSize(13)
          .fontColor('#7A828C')
          .width('100%')
      }

      Row({ space: 8 }) {
        Text(`隔 ${r.degree} 层`)
          .fontSize(12)
          .fontColor('#8B5A2B')
          .backgroundColor('#F5EFE4')
          .borderRadius(10)
          .padding({ left: 10, right: 10, top: 3, bottom: 3 })
        if (!r.ok) {
          Text('未匹配到标准称谓')
            .fontSize(12)
            .fontColor('#C0392B')
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 10 }) {
        Button('称谓速查表')
          .layoutWeight(1)
          .height(40)
          .fontSize(14)
          .fontColor('#8B5A2B')
          .backgroundColor('#F5EFE4')
          .onClick(() => {
            router.pushUrl({ url: 'pages/KinTermsPage' });
          })
        Button('交换双方')
          .layoutWeight(1)
          .height(40)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#8B5A2B')
          .onClick(() => {
            this.swap();
          })
      }
      .width('100%')
    }
    .cardStyle()
  }

  build() {
    Stack() {
      Column() {
      Row() {
        Text('称谓')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          SectionCard({ title: '选择两人' }) {
            Column() {
              Row() {
                Text('从')
                  .fontSize(13)
                  .fontColor('#7A828C')
                  .width(32)
                Text(this.nameOf(this.fromId))
                  .fontSize(15)
                  .fontColor(this.fromId > 0 ? '#1B1F24' : '#B0B7BF')
                  .layoutWeight(1)
                Text('›')
                  .fontSize(18)
                  .fontColor('#B0B7BF')
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.showFrom = true;
              })

              Divider()
                .color('#EEF0F2')

              Row() {
                Text('至')
                  .fontSize(13)
                  .fontColor('#7A828C')
                  .width(32)
                Text(this.nameOf(this.toId))
                  .fontSize(15)
                  .fontColor(this.toId > 0 ? '#1B1F24' : '#B0B7BF')
                  .layoutWeight(1)
                Text('›')
                  .fontSize(18)
                  .fontColor('#B0B7BF')
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.showTo = true;
              })
            }
            .width('100%')
          }

          Button('计算称谓')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor('#8B5A2B')
            .onClick(() => {
              this.onCalcClick();
            })

          if (this.persons.length === 0) {
            EmptyView({ icon: '🤝', text: '录入亲属关系后即可自动算出称谓', hint: '先到成员页添加成员' })
          } else if (this.result === null) {
            EmptyView({ icon: '🔗', text: '选择两人后点击「计算称谓」', hint: '录入亲属关系后即可自动算出称谓' })
          } else {
            this.resultCard(this.res())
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

      if (this.showFrom) {
        PersonPicker({
          visible: true,
          persons: this.persons,
          titleText: '选择「从」',
          pickedId: $fromId,
          onPick: (id: number) => {
            this.onPickFrom(id);
          },
          onClose: () => {
            this.showFrom = false;
          }
        })
      }
      if (this.showTo) {
        PersonPicker({
          visible: true,
          persons: this.persons,
          titleText: '选择「至」',
          pickedId: $toId,
          onPick: (id: number) => {
            this.onPickTo(id);
          },
          onClose: () => {
            this.showTo = false;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
