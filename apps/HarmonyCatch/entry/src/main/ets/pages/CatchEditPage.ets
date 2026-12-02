import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { DbHelper } from '../database/DbHelper';
import { CatchRecord } from '../model/CatchRecord';
import { FishingSpot } from '../model/FishingSpot';
import { FormatUtils } from '../utils/FormatUtils';
import { PreferenceHelper } from '../utils/PreferenceHelper';

interface CatchEditParams {
  id: number;
  species: string;
}

@Entry
@Component
struct CatchEditPage {
  @State editId: number = 0;
  @State species: string = '';
  @State lengthText: string = '';
  @State weightText: string = '';
  @State countText: string = '1';
  @State method: string = '台钓';
  @State weather: string = '晴';
  @State dateText: string = '';
  @State noteText: string = '';
  @State spots: FishingSpot[] = [];
  @State spotId: number = 0;
  @State saving: boolean = false;
  private methodOptions: string[] = ['台钓', '路亚', '海钓', '抛竿'];
  private weatherOptions: string[] = ['晴', '多云', '阴', '小雨', '大雨', '风'];
  private popularSpecies: string[] = ['鲫鱼', '鲤鱼', '草鱼', '鲢鱼', '鳙鱼', '翘嘴鲌', '黑鱼', '鳜鱼', '黄颡鱼', '海鲈鱼'];

  aboutToAppear(): void {
    this.dateText = FormatUtils.today();
    this.readParams();
    this.prepare();
  }

  private readParams(): void {
    const raw: Object = router.getParams();
    if (raw !== undefined && raw !== null) {
      const params: CatchEditParams = raw as CatchEditParams;
      if (params.id !== undefined && params.id > 0) {
        this.editId = params.id;
      }
      if (params.species !== undefined && params.species !== '') {
        this.species = params.species;
      }
    }
  }

  private async prepare(): Promise<void> {
    try {
      const context: common.Context = getContext(this) as common.Context;
      await DbHelper.getInstance().init(context);
      await PreferenceHelper.init(context);
      this.spots = await DbHelper.getInstance().querySpots();

      if (this.editId > 0) {
        const record: CatchRecord | null = await DbHelper.getInstance().queryCatchById(this.editId);
        if (record === null) {
          promptAction.showToast({ message: '记录不存在' });
          router.back();
          return;
        }
        this.fillFromRecord(record);
      } else {
        const defaultMethod: string = await PreferenceHelper.getDefaultMethod();
        if (defaultMethod !== '') {
          this.method = defaultMethod;
        }
      }
    } catch (error) {
      promptAction.showToast({ message: '读取数据失败' });
    }
  }

  private fillFromRecord(record: CatchRecord): void {
    this.species = record.species;
    this.lengthText = record.lengthCm > 0 ? FormatUtils.fmtNumber(record.lengthCm) : '';
    this.weightText = record.weightG > 0 ? FormatUtils.fmtNumber(record.weightG) : '';
    this.countText = record.count.toString();
    this.method = record.method !== '' ? record.method : this.method;
    this.weather = record.weather !== '' ? record.weather : this.weather;
    this.dateText = record.date !== '' ? record.date : this.dateText;
    this.noteText = record.note;
    this.spotId = record.spotId;
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return;
    }
    const species: string = this.species.trim();
    if (species === '') {
      promptAction.showToast({ message: '请填写鱼种' });
      return;
    }
    let length = 0;
    if (this.lengthText.trim() !== '') {
      length = parseFloat(this.lengthText);
      if (Number.isNaN(length) || length < 0) {
        promptAction.showToast({ message: '请填写有效的体长' });
        return;
      }
    }
    let weight = 0;
    if (this.weightText.trim() !== '') {
      weight = parseFloat(this.weightText);
      if (Number.isNaN(weight) || weight < 0) {
        promptAction.showToast({ message: '请填写有效的单尾重量' });
        return;
      }
    }
    const count = parseInt(this.countText, 10);
    if (Number.isNaN(count) || count < 1) {
      promptAction.showToast({ message: '数量至少为 1' });
      return;
    }
    let date: string = this.dateText.trim();
    if (date === '') {
      date = FormatUtils.today();
    }
    date = FormatUtils.fullDate(date);

    this.saving = true;
    try {
      const record = new CatchRecord();
      record.id = this.editId;
      record.species = species;
      record.lengthCm = length;
      record.weightG = weight;
      record.count = count;
      record.method = this.method;
      record.spotId = this.spotId;
      record.date = date;
      record.weather = this.weather;
      record.note = this.noteText.trim();

      if (this.editId > 0) {
        await DbHelper.getInstance().updateCatch(record);
        promptAction.showToast({ message: '渔获已更新' });
      } else {
        await DbHelper.getInstance().insertCatch(record);
        promptAction.showToast({ message: '渔获已保存' });
      }
      router.back();
    } catch (error) {
      promptAction.showToast({ message: '保存失败，请重试' });
    } finally {
      this.saving = false;
    }
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        this.header()

        Column({ space: 12 }) {
          Column({ space: 6 }) {
            Text('鱼种')
              .fontSize(11)
              .fontColor('#8AA0A6')
              .width('100%')
            TextInput({ text: this.species, placeholder: '例如：鲫鱼 / 翘嘴鲌' })
              .height(44)
              .fontSize(14)
              .fontColor('#1E3A43')
              .placeholderColor('#A9BABF')
              .backgroundColor('#F1F6F7')
              .borderRadius(10)
              .onChange((value: string) => {
                this.species = value;
              })
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.popularSpecies, (item: string) => {
                  Text(item)
                    .fontSize(11)
                    .fontColor('#6C848B')
                    .backgroundColor('#FFFFFF')
                    .border({ width: 1, color: '#E1ECEF' })
                    .borderRadius(12)
                    .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                    .onClick(() => {
                      this.species = item;
                    })
                }, (item: string) => item)
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
          }
          .width('100%')

          Row({ space: 12 }) {
            Column({ space: 6 }) {
              Text('体长 (cm)')
                .fontSize(11)
                .fontColor('#8AA0A6')
              TextInput({ text: this.lengthText, placeholder: '例如 32' })
                .type(InputType.Number)
                .height(44)
                .fontSize(14)
                .fontColor('#1E3A43')
                .placeholderColor('#A9BABF')
                .backgroundColor('#F1F6F7')
                .borderRadius(10)
                .onChange((value: string) => {
                  this.lengthText = value;
                })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Column({ space: 6 }) {
              Text('单尾重量 (g)')
                .fontSize(11)
                .fontColor('#8AA0A6')
              TextInput({ text: this.weightText, placeholder: '例如 320' })
                .type(InputType.Number)
                .height(44)
                .fontSize(14)
                .fontColor('#1E3A43')
                .placeholderColor('#A9BABF')
                .backgroundColor('#F1F6F7')
                .borderRadius(10)
                .onChange((value: string) => {
                  this.weightText = value;
                })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Column({ space: 6 }) {
              Text('数量 (尾)')
                .fontSize(11)
                .fontColor('#8AA0A6')
              TextInput({ text: this.countText, placeholder: '1' })
                .type(InputType.Number)
                .height(44)
                .fontSize(14)
                .fontColor('#1E3A43')
                .placeholderColor('#A9BABF')
                .backgroundColor('#F1F6F7')
                .borderRadius(10)
                .onChange((value: string) => {
                  this.countText = value;
                })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(0.9)
          }
          .width('100%')

          this.chipSection('钓法', this.methodOptions, this.method)
          this.chipSection('天气', this.weatherOptions, this.weather)

          Column({ space: 6 }) {
            Text('日期')
              .fontSize(11)
              .fontColor('#8AA0A6')
            Row({ space: 8 }) {
              TextInput({ text: this.dateText, placeholder: 'YYYY-MM-DD' })
                .height(44)
                .fontSize(14)
                .fontColor('#1E3A43')
                .placeholderColor('#A9BABF')
                .backgroundColor('#F1F6F7')
                .borderRadius(10)
                .layoutWeight(1)
                .onChange((value: string) => {
                  this.dateText = value;
                })
              Button('今天')
                .fontSize(12)
                .height(44)
                .fontColor('#2F7E86')
                .backgroundColor('#E8F1F2')
                .onClick(() => {
                  this.dateText = FormatUtils.today();
                })
            }
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 8 }) {
            Text('钓点')
              .fontSize(11)
              .fontColor('#8AA0A6')
              .width('100%')
            Scroll() {
              Row({ space: 8 }) {
                Text('不关联')
                  .fontSize(12)
                  .fontColor(this.spotId === 0 ? Color.White : '#6C848B')
                  .backgroundColor(this.spotId === 0 ? '#2F7E86' : '#F1F6F7')
                  .borderRadius(13)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .onClick(() => {
                    this.spotId = 0;
                  })
                ForEach(this.spots, (item: FishingSpot) => {
                  Text(item.name)
                    .fontSize(12)
                    .fontColor(this.spotId === item.id ? Color.White : '#6C848B')
                    .backgroundColor(this.spotId === item.id ? '#2F7E86' : '#F1F6F7')
                    .borderRadius(13)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .onClick(() => {
                      this.spotId = item.id;
                    })
                }, (item: FishingSpot) => item.id.toString())
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')

            if (this.spots.length === 0) {
              Text('还没有钓点，可在「钓点管理」中添加')
                .fontSize(10)
                .fontColor('#A9BABF')
                .width('100%')
            }
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 6 }) {
            Text('备注')
              .fontSize(11)
              .fontColor('#8AA0A6')
            TextArea({ text: this.noteText, placeholder: '钓获过程、饵料、线组等' })
              .height(72)
              .fontSize(13)
              .fontColor('#1E3A43')
              .placeholderColor('#A9BABF')
              .backgroundColor('#F1F6F7')
              .borderRadius(12)
              .onChange((value: string) => {
                this.noteText = value;
              })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Color.White)
        .borderRadius(18)

        Row({ space: 12 }) {
          Button('取消')
            .layoutWeight(1)
            .height(46)
            .fontSize(14)
            .fontColor('#2F7E86')
            .backgroundColor('#E8F1F2')
            .borderRadius(23)
            .onClick(() => {
              router.back();
            })
          Button(this.saving ? '保存中…' : '保存渔获')
            .layoutWeight(1.6)
            .height(46)
            .fontSize(14)
            .fontColor(Color.White)
            .backgroundColor('#2F7E86')
            .borderRadius(23)
            .enabled(!this.saving)
            .onClick(() => {
              this.save();
            })
        }
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .backgroundColor('#EDF4F5')
  }

  @Builder
  header() {
    Row({ space: 10 }) {
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor('#2F7E86')
      }
      .width(34)
      .height(34)
      .borderRadius(17)
      .backgroundColor('#E8F1F2')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back();
      })

      Column({ space: 2 }) {
        Text(this.editId > 0 ? '编辑渔获' : '新增渔获')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Text('记录鱼种、体长、重量与出钓信息')
          .fontSize(11)
          .fontColor('#8AA0A6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
  }

  @Builder
  chipSection(label: string, options: string[], active: string) {
    Column({ space: 6 }) {
      Text(label)
        .fontSize(11)
        .fontColor('#8AA0A6')
        .width('100%')
      Scroll() {
        Row({ space: 8 }) {
          ForEach(options, (item: string) => {
            Text(item)
              .fontSize(12)
              .fontColor(active === item ? Color.White : '#6C848B')
              .backgroundColor(active === item ? '#2F7E86' : '#F1F6F7')
              .borderRadius(13)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .onClick(() => {
                if (label === '钓法') {
                  this.method = item;
                } else {
                  this.weather = item;
                }
              })
          }, (item: string) => item)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }
}
