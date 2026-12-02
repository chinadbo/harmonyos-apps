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

@Entry
@Component
struct Index {
  @State todayCount: number = 0;
  @State todayWeightG: number = 0;
  @State totalCount: number = 0;
  @State recent: CatchRecord[] = [];
  @State spotNames: Map<number, string> = new Map<number, string>();
  @State unit: string = '公制';
  @State defaultMethod: string = '台钓';
  @State todayText: string = '';
  @State weekdayText: string = '';
  private methodOptions: string[] = ['台钓', '路亚', '海钓', '抛竿'];
  private unitOptions: string[] = ['公制', '市制'];

  aboutToAppear(): void {
    this.todayText = FormatUtils.today();
    this.weekdayText = FormatUtils.weekday(this.todayText);
  }

  onPageShow(): void {
    this.loadData();
    this.loadPrefs();
  }

  private async loadData(): Promise<void> {
    try {
      const context: common.Context = getContext(this) as common.Context;
      await DbHelper.getInstance().init(context);
      const all: CatchRecord[] = await DbHelper.getInstance().queryCatches();
      const today: string = FormatUtils.today();
      let todayCount = 0;
      let todayWeight = 0;
      for (let i = 0; i < all.length; i++) {
        if (all[i].date === today) {
          todayCount += all[i].count;
          todayWeight += all[i].totalWeightG();
        }
      }
      this.todayCount = todayCount;
      this.todayWeightG = todayWeight;
      this.totalCount = all.length;

      const recent: CatchRecord[] = [];
      for (let i = 0; i < all.length && i < 3; i++) {
        recent.push(all[i]);
      }
      this.recent = recent;

      const spots: FishingSpot[] = await DbHelper.getInstance().querySpots();
      const map: Map<number, string> = new Map<number, string>();
      for (let i = 0; i < spots.length; i++) {
        map.set(spots[i].id, spots[i].name);
      }
      this.spotNames = map;
    } catch (error) {
      promptAction.showToast({ message: '读取渔获数据失败' });
    }
  }

  private async loadPrefs(): Promise<void> {
    try {
      const context: common.Context = getContext(this) as common.Context;
      await PreferenceHelper.init(context);
      this.unit = await PreferenceHelper.getUnitSystem();
      this.defaultMethod = await PreferenceHelper.getDefaultMethod();
    } catch (error) {
      // 使用默认偏好渲染
    }
  }

  private navigate(target: string): void {
    if (target === 'list') {
      this.goList();
    } else if (target === 'add') {
      this.goAdd();
    } else if (target === 'spots') {
      this.goSpots();
    } else if (target === 'species') {
      this.goSpecies();
    } else if (target === 'stats') {
      this.goStats();
    } else {
      this.goTrips();
    }
  }

  private goList(): void {
    router.pushUrl({ url: 'pages/CatchListPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private goAdd(): void {
    router.pushUrl({ url: 'pages/CatchEditPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private goSpots(): void {
    router.pushUrl({ url: 'pages/SpotPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private goSpecies(): void {
    router.pushUrl({ url: 'pages/SpeciesPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private goStats(): void {
    router.pushUrl({ url: 'pages/StatsPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private goTrips(): void {
    router.pushUrl({ url: 'pages/TripPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private async chooseMethod(method: string): Promise<void> {
    this.defaultMethod = method;
    try {
      await PreferenceHelper.setDefaultMethod(method);
    } catch (error) {
      promptAction.showToast({ message: '偏好保存失败' });
    }
  }

  private async chooseUnit(unit: string): Promise<void> {
    this.unit = unit;
    try {
      await PreferenceHelper.setUnitSystem(unit);
    } catch (error) {
      promptAction.showToast({ message: '偏好保存失败' });
    }
  }

  private spotNameOf(spotId: number): string {
    const name: string | undefined = this.spotNames.get(spotId);
    return name !== undefined ? name : '';
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        this.header()
        this.todayCard()
        this.gridNav()
        this.recentSection()
        this.prefCard()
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
    Row() {
      Column({ space: 3 }) {
        Text('渔获 · 钓鱼日志')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Text(`今天 ${this.todayText} ${this.weekdayText}`)
          .fontSize(11)
          .fontColor('#8AA0A6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Image($r('app.media.app_icon'))
        .width(42)
        .height(42)
        .borderRadius(21)
    }
    .width('100%')
  }

  @Builder
  todayCard() {
    Column({ space: 12 }) {
      Row() {
        Text('今日概览')
          .fontSize(12)
          .fontColor('#D6ECEE')
        Blank()
        Text(this.weekdayText)
          .fontSize(11)
          .fontColor('#D6ECEE')
      }
      .width('100%')

      Row() {
        this.todayCell(this.todayCount.toString(), '今日渔获（尾）')
        this.todayCell(FormatUtils.fmtWeight(this.todayWeightG, this.unit), '今日总重')
        this.todayCell(this.totalCount.toString(), '累计记录')
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .borderRadius(18)
    .backgroundColor('#2F7E86')
  }

  @Builder
  todayCell(value: string, label: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(label)
        .fontSize(9)
        .fontColor('#CDE6E8')
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  gridNav() {
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        this.quickCell('渔获记录', '全部渔获', '获', '#2F7E86', 'list')
        this.quickCell('新增渔获', '快速记录', '记', '#D98342', 'add')
        this.quickCell('钓点管理', '常去钓点', '点', '#3D8FBF', 'spots')
      }
      .width('100%')

      Row({ space: 10 }) {
        this.quickCell('鱼种图鉴', '45 种鱼', '鱼', '#4F9D72', 'species')
        this.quickCell('数据统计', '趋势图表', '统', '#8C6A4F', 'stats')
        this.quickCell('出钓日志', '天气心情', '志', '#7E6BB5', 'trips')
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  quickCell(title: string, subtitle: string, mark: string, color: string, target: string) {
    Column({ space: 6 }) {
      Row() {
        Text(mark)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(color)
      }
      .width(38)
      .height(38)
      .borderRadius(12)
      .backgroundColor('#EFF6F7')
      .justifyContent(FlexAlign.Center)

      Text(title)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1E3A43')
      Text(subtitle)
        .fontSize(9)
        .fontColor('#A9BABF')
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12 })
    .borderRadius(14)
    .backgroundColor(Color.White)
    .onClick(() => {
      this.navigate(target);
    })
  }

  @Builder
  recentSection() {
    Column({ space: 10 }) {
      Row() {
        Text('最近渔获')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Blank()
        Text('查看全部')
          .fontSize(11)
          .fontColor('#2F7E86')
          .onClick(() => {
            this.goList();
          })
      }
      .width('100%')

      if (this.recent.length === 0) {
        EmptyState({
          title: '还没有渔获记录',
          subtitle: '记录下今天的战果，沉淀你的专属渔获档案',
          actionText: '去记录',
          onAction: () => {
            this.goAdd();
          }
        })
      } else {
        ForEach(this.recent, (item: CatchRecord) => {
          CatchCard({
            record: item,
            spotName: this.spotNameOf(item.spotId),
            unit: this.unit,
            showActions: false
          })
        }, (item: CatchRecord) => item.id.toString())
      }
    }
    .width('100%')
  }

  @Builder
  prefCard() {
    Column({ space: 10 }) {
      Text('偏好设置')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1E3A43')
        .width('100%')

      Text('默认钓法')
        .fontSize(11)
        .fontColor('#8AA0A6')
        .width('100%')
      Row({ space: 8 }) {
        ForEach(this.methodOptions, (item: string) => {
          Text(item)
            .fontSize(12)
            .fontColor(this.defaultMethod === item ? Color.White : '#2F7E86')
            .backgroundColor(this.defaultMethod === item ? '#2F7E86' : '#E8F1F2')
            .borderRadius(13)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => {
              this.chooseMethod(item);
            })
        }, (item: string) => item)
      }
      .width('100%')

      Text('单位制')
        .fontSize(11)
        .fontColor('#8AA0A6')
        .width('100%')
      Row({ space: 8 }) {
        ForEach(this.unitOptions, (item: string) => {
          Text(item)
            .fontSize(12)
            .fontColor(this.unit === item ? Color.White : '#2F7E86')
            .backgroundColor(this.unit === item ? '#2F7E86' : '#E8F1F2')
            .borderRadius(13)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => {
              this.chooseUnit(item);
            })
        }, (item: string) => item)
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }
}
