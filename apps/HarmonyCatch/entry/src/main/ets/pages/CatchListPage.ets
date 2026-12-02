import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { DbHelper } from '../database/DbHelper';
import { CatchRecord } from '../model/CatchRecord';
import { FishingSpot } from '../model/FishingSpot';
import { FormatUtils } from '../utils/FormatUtils';
import { PreferenceHelper } from '../utils/PreferenceHelper';
import { CatchCard } from '../components/CatchCard';
import { EmptyState } from '../components/EmptyState';

interface CatchEditParams {
  id: number;
  species: string;
}

@Entry
@Component
struct CatchListPage {
  @State all: CatchRecord[] = [];
  @State filtered: CatchRecord[] = [];
  @State spotNames: Map<number, string> = new Map<number, string>();
  @State keyword: string = '';
  @State method: string = '全部';
  @State dateFilter: string = '全部';
  @State unit: string = '公制';
  @State summaryCount: number = 0;
  @State summaryWeightG: number = 0;
  private methodOptions: string[] = ['全部', '台钓', '路亚', '海钓', '抛竿'];
  private dateOptions: string[] = ['全部', '今天', '本月'];

  onPageShow(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    try {
      const context: common.Context = getContext(this) as common.Context;
      await DbHelper.getInstance().init(context);
      await PreferenceHelper.init(context);
      this.unit = await PreferenceHelper.getUnitSystem();
      this.all = await DbHelper.getInstance().queryCatches();

      const spots: FishingSpot[] = await DbHelper.getInstance().querySpots();
      const map: Map<number, string> = new Map<number, string>();
      for (let i = 0; i < spots.length; i++) {
        map.set(spots[i].id, spots[i].name);
      }
      this.spotNames = map;
      this.applyFilter();
    } catch (error) {
      promptAction.showToast({ message: '读取渔获记录失败' });
    }
  }

  private applyFilter(): void {
    const kw: string = this.keyword.trim();
    const today: string = FormatUtils.today();
    const month: string = FormatUtils.monthKey();
    const result: CatchRecord[] = [];
    let count = 0;
    let weight = 0;
    for (let i = 0; i < this.all.length; i++) {
      const record: CatchRecord = this.all[i];
      if (this.method !== '全部' && record.method !== this.method) {
        continue;
      }
      if (this.dateFilter === '今天' && record.date !== today) {
        continue;
      }
      if (this.dateFilter === '本月' && record.date.indexOf(month) !== 0) {
        continue;
      }
      if (kw !== '') {
        const spot: string = this.spotNameOf(record.spotId);
        const hay: string = `${record.species} ${record.note} ${spot}`;
        if (hay.indexOf(kw) < 0) {
          continue;
        }
      }
      result.push(record);
      count += record.count;
      weight += record.totalWeightG();
    }
    this.filtered = result;
    this.summaryCount = count;
    this.summaryWeightG = weight;
  }

  private spotNameOf(spotId: number): string {
    const name: string | undefined = this.spotNames.get(spotId);
    return name !== undefined ? name : '';
  }

  private openEdit(record: CatchRecord): void {
    const params: CatchEditParams = { id: record.id, species: '' };
    router.pushUrl({ url: 'pages/CatchEditPage', params: params }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private goAdd(): void {
    router.pushUrl({ url: 'pages/CatchEditPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private confirmDelete(record: CatchRecord): void {
    AlertDialog.show({
      title: '删除渔获',
      message: `确定删除「${record.species}」这条记录吗？删除后无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#C25A48',
        action: () => {
          this.removeRecord(record.id);
        }
      }
    });
  }

  private async removeRecord(id: number): Promise<void> {
    try {
      await DbHelper.getInstance().deleteCatch(id);
      await this.loadData();
      promptAction.showToast({ message: '记录已删除' });
    } catch (error) {
      promptAction.showToast({ message: '删除失败，请重试' });
    }
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        this.header()
        this.filterCard()

        if (this.filtered.length > 0) {
          this.summaryRow()
        }

        if (this.filtered.length === 0) {
          EmptyState({
            title: this.all.length === 0 ? '还没有渔获记录' : '没有符合条件的渔获',
            subtitle: this.all.length === 0 ? '记录下第一条渔获，开始建立你的钓鱼档案' : '试试调整钓法、日期或搜索关键字',
            actionText: this.all.length === 0 ? '新增渔获' : '',
            onAction: () => {
              this.goAdd();
            }
          })
        } else {
          Column({ space: 10 }) {
            ForEach(this.filtered, (item: CatchRecord) => {
              CatchCard({
                record: item,
                spotName: this.spotNameOf(item.spotId),
                unit: this.unit,
                showActions: true,
                onEdit: () => {
                  this.openEdit(item);
                },
                onDelete: () => {
                  this.confirmDelete(item);
                }
              })
            }, (item: CatchRecord) => item.id.toString())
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
        Text('渔获记录')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Text(`共 ${this.all.length} 条记录`)
          .fontSize(11)
          .fontColor('#8AA0A6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('新增')
        .fontSize(12)
        .height(32)
        .fontColor(Color.White)
        .backgroundColor('#2F7E86')
        .onClick(() => {
          this.goAdd();
        })
    }
    .width('100%')
  }

  @Builder
  filterCard() {
    Column({ space: 10 }) {
      TextInput({ text: this.keyword, placeholder: '搜索鱼种 / 钓点 / 备注' })
        .height(42)
        .fontSize(13)
        .fontColor('#1E3A43')
        .placeholderColor('#A9BABF')
        .backgroundColor('#F1F6F7')
        .borderRadius(10)
        .onChange((value: string) => {
          this.keyword = value;
          this.applyFilter();
        })

      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.methodOptions, (item: string) => {
            Text(item)
              .fontSize(12)
              .fontColor(this.method === item ? Color.White : '#2F7E86')
              .backgroundColor(this.method === item ? '#2F7E86' : '#E8F1F2')
              .borderRadius(13)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .onClick(() => {
                this.method = item;
                this.applyFilter();
              })
          }, (item: string) => item)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

      Row({ space: 8 }) {
        ForEach(this.dateOptions, (item: string) => {
          Text(item)
            .fontSize(12)
            .fontColor(this.dateFilter === item ? Color.White : '#6C848B')
            .backgroundColor(this.dateFilter === item ? '#3D8FBF' : '#F1F6F7')
            .borderRadius(13)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => {
              this.dateFilter = item;
              this.applyFilter();
            })
        }, (item: string) => item)
        Blank()
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  summaryRow() {
    Row() {
      Text(`筛选结果 ${this.filtered.length} 条`)
        .fontSize(11)
        .fontColor('#8AA0A6')
      Blank()
      Text(`共 ${this.summaryCount} 尾 · ${FormatUtils.fmtWeight(this.summaryWeightG, this.unit)}`)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor('#D98342')
    }
    .width('100%')
    .padding({ left: 2, right: 2 })
  }
}
