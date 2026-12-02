import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { DbHelper } from '../database/DbHelper';
import { TripLog } from '../model/TripLog';
import { FishingSpot } from '../model/FishingSpot';
import { FormatUtils } from '../utils/FormatUtils';
import { EmptyState } from '../components/EmptyState';

@Entry
@Component
struct TripPage {
  @State trips: TripLog[] = [];
  @State spots: FishingSpot[] = [];
  @State showForm: boolean = false;
  @State editId: number = 0;
  @State dateText: string = '';
  @State spotName: string = '';
  @State weather: string = '晴';
  @State mood: string = '满足';
  @State fishCountText: string = '0';
  @State saving: boolean = false;
  private weatherOptions: string[] = ['晴', '多云', '阴', '小雨', '大雨', '风'];
  private moodOptions: string[] = ['兴奋', '平静', '满足', '疲惫', '遗憾'];

  aboutToAppear(): void {
    this.dateText = FormatUtils.today();
  }

  onPageShow(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    try {
      const context: common.Context = getContext(this) as common.Context;
      await DbHelper.getInstance().init(context);
      this.trips = await DbHelper.getInstance().queryTrips();
      this.spots = await DbHelper.getInstance().querySpots();
    } catch (error) {
      promptAction.showToast({ message: '读取出钓日志失败' });
    }
  }

  private openAdd(): void {
    this.editId = 0;
    this.dateText = FormatUtils.today();
    this.spotName = '';
    this.weather = '晴';
    this.mood = '满足';
    this.fishCountText = '0';
    this.showForm = true;
  }

  private openEdit(trip: TripLog): void {
    this.editId = trip.id;
    this.dateText = trip.date;
    this.spotName = trip.spotName;
    this.weather = trip.weather;
    this.mood = trip.mood;
    this.fishCountText = trip.fishCount.toString();
    this.showForm = true;
  }

  private totalFish(): number {
    let sum = 0;
    for (let i = 0; i < this.trips.length; i++) {
      sum += this.trips[i].fishCount;
    }
    return sum;
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return;
    }
    let date: string = this.dateText.trim();
    if (date === '') {
      date = FormatUtils.today();
    }
    date = FormatUtils.fullDate(date);
    const fishCount = parseInt(this.fishCountText, 10);
    if (Number.isNaN(fishCount) || fishCount < 0) {
      promptAction.showToast({ message: '请填写有效的渔获总数' });
      return;
    }
    this.saving = true;
    try {
      const trip = new TripLog();
      trip.id = this.editId;
      trip.date = date;
      trip.spotName = this.spotName.trim();
      trip.weather = this.weather;
      trip.mood = this.mood;
      trip.fishCount = fishCount;
      if (this.editId > 0) {
        await DbHelper.getInstance().updateTrip(trip);
      } else {
        await DbHelper.getInstance().insertTrip(trip);
      }
      const wasEdit: boolean = this.editId > 0;
      await this.loadData();
      this.showForm = false;
      promptAction.showToast({ message: wasEdit ? '日志已更新' : '日志已添加' });
    } catch (error) {
      promptAction.showToast({ message: '保存失败，请重试' });
    } finally {
      this.saving = false;
    }
  }

  private confirmDelete(trip: TripLog): void {
    AlertDialog.show({
      title: '删除日志',
      message: '确定删除这条出钓日志吗？删除后无法恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#C25A48',
        action: () => {
          this.removeTrip(trip.id);
        }
      }
    });
  }

  private async removeTrip(id: number): Promise<void> {
    try {
      await DbHelper.getInstance().deleteTrip(id);
      await this.loadData();
      promptAction.showToast({ message: '日志已删除' });
    } catch (error) {
      promptAction.showToast({ message: '删除失败，请重试' });
    }
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        this.header()
        this.summaryRow()

        if (this.showForm) {
          this.formView()
        }

        if (this.trips.length === 0 && !this.showForm) {
          EmptyState({
            title: '还没有出钓日志',
            subtitle: '记录每次出钓的天气与心情，回望时都是故事',
            actionText: '新增日志',
            onAction: () => {
              this.openAdd();
            }
          })
        } else {
          Column({ space: 10 }) {
            ForEach(this.trips, (item: TripLog) => {
              this.tripCard(item)
            }, (item: TripLog) => item.id.toString())
          }
          .width('100%')
        }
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
        Text('出钓日志')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Text('记录天气、心情与渔获总数')
          .fontSize(11)
          .fontColor('#8AA0A6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button(this.showForm ? '收起' : '新增')
        .fontSize(12)
        .height(32)
        .fontColor(Color.White)
        .backgroundColor('#2F7E86')
        .onClick(() => {
          if (this.showForm) {
            this.showForm = false;
          } else {
            this.openAdd();
          }
        })
    }
    .width('100%')
  }

  @Builder
  summaryRow() {
    Row() {
      Text(`共 ${this.trips.length} 次出钓`)
        .fontSize(11)
        .fontColor('#8AA0A6')
      Blank()
      Text(`累计渔获 ${this.totalFish()} 尾`)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor('#D98342')
    }
    .width('100%')
    .padding({ left: 2, right: 2 })
  }

  @Builder
  tripCard(item: TripLog) {
    Column({ space: 9 }) {
      Row() {
        Column({ space: 3 }) {
          Text(`${FormatUtils.fullDate(item.date)} · ${FormatUtils.weekday(item.date)}`)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1E3A43')
          Text(item.spotName !== '' ? item.spotName : '未记录钓点')
            .fontSize(11)
            .fontColor('#8AA0A6')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(`${item.fishCount} 尾`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#D98342')
      }
      .width('100%')

      Row({ space: 8 }) {
        if (item.weather !== '') {
          this.tag(item.weather, '#3D8FBF')
        }
        if (item.mood !== '') {
          this.tag(item.mood, '#7E6BB5')
        }
        Blank()
        Button('编辑')
          .fontSize(12)
          .height(30)
          .fontColor('#2F7E86')
          .backgroundColor('#E8F1F2')
          .onClick(() => {
            this.openEdit(item);
          })
        Button('删除')
          .fontSize(12)
          .height(30)
          .fontColor('#C25A48')
          .backgroundColor('#FAECE8')
          .onClick(() => {
            this.confirmDelete(item);
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .border({ width: 1, color: '#E1ECEF' })
  }

  @Builder
  tag(text: string, color: string) {
    Text(text)
      .fontSize(10)
      .fontColor(color)
      .backgroundColor('#F1F6F7')
      .borderRadius(7)
      .padding({ left: 7, right: 7, top: 2, bottom: 2 })
  }

  @Builder
  formView() {
    Column({ space: 12 }) {
      Text(this.editId > 0 ? '编辑日志' : '新增日志')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1E3A43')
        .width('100%')

      Column({ space: 6 }) {
        Text('出钓日期')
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

      Column({ space: 6 }) {
        Text('钓点')
          .fontSize(11)
          .fontColor('#8AA0A6')
        TextInput({ text: this.spotName, placeholder: '例如：城东水库' })
          .height(44)
          .fontSize(14)
          .fontColor('#1E3A43')
          .placeholderColor('#A9BABF')
          .backgroundColor('#F1F6F7')
          .borderRadius(10)
          .onChange((value: string) => {
            this.spotName = value;
          })
        if (this.spots.length > 0) {
          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.spots, (item: FishingSpot) => {
                Text(item.name)
                  .fontSize(11)
                  .fontColor(this.spotName === item.name ? Color.White : '#6C848B')
                  .backgroundColor(this.spotName === item.name ? '#2F7E86' : '#F1F6F7')
                  .borderRadius(12)
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => {
                    this.spotName = item.name;
                  })
              }, (item: FishingSpot) => item.id.toString())
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Text('天气')
        .fontSize(11)
        .fontColor('#8AA0A6')
        .width('100%')
      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.weatherOptions, (item: string) => {
            Text(item)
              .fontSize(12)
              .fontColor(this.weather === item ? Color.White : '#6C848B')
              .backgroundColor(this.weather === item ? '#3D8FBF' : '#F1F6F7')
              .borderRadius(13)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .onClick(() => {
                this.weather = item;
              })
          }, (item: string) => item)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

      Text('心情')
        .fontSize(11)
        .fontColor('#8AA0A6')
        .width('100%')
      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.moodOptions, (item: string) => {
            Text(item)
              .fontSize(12)
              .fontColor(this.mood === item ? Color.White : '#6C848B')
              .backgroundColor(this.mood === item ? '#7E6BB5' : '#F1F6F7')
              .borderRadius(13)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .onClick(() => {
                this.mood = item;
              })
          }, (item: string) => item)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

      Column({ space: 6 }) {
        Text('渔获总数 (尾)')
          .fontSize(11)
          .fontColor('#8AA0A6')
        TextInput({ text: this.fishCountText, placeholder: '0' })
          .type(InputType.Number)
          .height(44)
          .fontSize(14)
          .fontColor('#1E3A43')
          .placeholderColor('#A9BABF')
          .backgroundColor('#F1F6F7')
          .borderRadius(10)
          .onChange((value: string) => {
            this.fishCountText = value;
          })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Row({ space: 12 }) {
        Button('取消')
          .layoutWeight(1)
          .height(44)
          .fontSize(14)
          .fontColor('#2F7E86')
          .backgroundColor('#E8F1F2')
          .borderRadius(22)
          .onClick(() => {
            this.showForm = false;
          })
        Button(this.saving ? '保存中…' : '保存')
          .layoutWeight(1.6)
          .height(44)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#2F7E86')
          .borderRadius(22)
          .enabled(!this.saving)
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .padding({ top: 4 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}
