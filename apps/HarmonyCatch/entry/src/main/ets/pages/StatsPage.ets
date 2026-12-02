import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { DbHelper, MonthAgg, SpeciesAgg, SpotAgg, LabelAgg } from '../database/DbHelper';
import { CatchRecord } from '../model/CatchRecord';
import { TripLog } from '../model/TripLog';
import { FormatUtils } from '../utils/FormatUtils';
import { PreferenceHelper } from '../utils/PreferenceHelper';
import { StatHeader } from '../components/StatHeader';
import { LineChart } from '../components/LineChart';
import { PieChart } from '../components/PieChart';
import { BarRank } from '../components/BarRank';
import { EmptyState } from '../components/EmptyState';

@Entry
@Component
struct StatsPage {
  @State hasData: boolean = false;
  @State totalCount: number = 0;
  @State totalWeightG: number = 0;
  @State speciesCount: number = 0;
  @State tripCount: number = 0;
  @State unit: string = '公制';
  @State trendValues: number[] = [];
  @State trendLabels: string[] = [];
  @State pieNames: string[] = [];
  @State pieValues: number[] = [];
  @State pieColors: string[] = [];
  @State rankNames: string[] = [];
  @State rankValues: number[] = [];
  @State methodNames: string[] = [];
  @State methodValues: number[] = [];
  @State hasSpots: boolean = false;
  private palette: string[] = ['#2F7E86', '#3D8FBF', '#4F9D72', '#D98342', '#7E6BB5', '#C25A48'];

  onPageShow(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    try {
      const context: common.Context = getContext(this) as common.Context;
      await DbHelper.getInstance().init(context);
      await PreferenceHelper.init(context);
      this.unit = await PreferenceHelper.getUnitSystem();

      const catches: CatchRecord[] = await DbHelper.getInstance().queryCatches();
      if (catches.length === 0) {
        this.clearData();
        return;
      }
      this.hasData = true;

      let totalCount = 0;
      let totalWeight = 0;
      for (let i = 0; i < catches.length; i++) {
        totalCount += catches[i].count;
        totalWeight += catches[i].totalWeightG();
      }
      this.totalCount = totalCount;
      this.totalWeightG = totalWeight;

      const trips: TripLog[] = await DbHelper.getInstance().queryTrips();
      this.tripCount = trips.length;

      const months: MonthAgg[] = await DbHelper.getInstance().queryMonthlySummary();
      this.buildMonths(months);

      const species: SpeciesAgg[] = await DbHelper.getInstance().querySpeciesSummary();
      this.speciesCount = species.length;
      this.buildSpeciesPie(species);

      const spots: SpotAgg[] = await DbHelper.getInstance().querySpotSummary();
      this.buildSpotRank(spots);

      const methods: LabelAgg[] = await DbHelper.getInstance().queryMethodSummary();
      this.buildMethods(methods);
    } catch (error) {
      promptAction.showToast({ message: '读取统计数据失败' });
    }
  }

  private clearData(): void {
    this.hasData = false;
    this.totalCount = 0;
    this.totalWeightG = 0;
    this.speciesCount = 0;
    this.tripCount = 0;
    this.trendValues = [];
    this.trendLabels = [];
    this.pieNames = [];
    this.pieValues = [];
    this.pieColors = [];
    this.rankNames = [];
    this.rankValues = [];
    this.methodNames = [];
    this.methodValues = [];
    this.hasSpots = false;
  }

  private buildMonths(agg: MonthAgg[]): void {
    const values: number[] = [];
    const labels: string[] = [];
    const now = new Date();
    for (let k = 5; k >= 0; k--) {
      const date = new Date(now.getFullYear(), now.getMonth() - k, 1);
      const ym = `${date.getFullYear()}-${FormatUtils.pad2(date.getMonth() + 1)}`;
      let count = 0;
      for (let i = 0; i < agg.length; i++) {
        if (agg[i].ym === ym) {
          count = agg[i].count;
          break;
        }
      }
      values.push(count);
      labels.push(`${date.getMonth() + 1}月`);
    }
    this.trendValues = values;
    this.trendLabels = labels;
  }

  private buildSpeciesPie(agg: SpeciesAgg[]): void {
    const names: string[] = [];
    const values: number[] = [];
    const colors: string[] = [];
    const top: number = Math.min(5, agg.length);
    for (let i = 0; i < top; i++) {
      names.push(agg[i].species);
      values.push(agg[i].count);
      colors.push(this.palette[i % this.palette.length]);
    }
    if (agg.length > 5) {
      let other = 0;
      for (let i = 5; i < agg.length; i++) {
        other += agg[i].count;
      }
      if (other > 0) {
        names.push('其他');
        values.push(other);
        colors.push('#B7C6CA');
      }
    }
    this.pieNames = names;
    this.pieValues = values;
    this.pieColors = colors;
  }

  private buildSpotRank(agg: SpotAgg[]): void {
    const names: string[] = [];
    const values: number[] = [];
    const top: number = Math.min(5, agg.length);
    for (let i = 0; i < top; i++) {
      names.push(agg[i].name);
      values.push(agg[i].count);
    }
    this.rankNames = names;
    this.rankValues = values;
    this.hasSpots = top > 0;
  }

  private buildMethods(agg: LabelAgg[]): void {
    const names: string[] = [];
    const values: number[] = [];
    for (let i = 0; i < agg.length; i++) {
      if (agg[i].label === '') {
        continue;
      }
      names.push(agg[i].label);
      values.push(agg[i].count);
    }
    this.methodNames = names;
    this.methodValues = values;
  }

  private goAdd(): void {
    router.pushUrl({ url: 'pages/CatchEditPage' }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        this.header()

        if (!this.hasData) {
          EmptyState({
            title: '暂无统计数据',
            subtitle: '记录渔获后，这里会展示月度趋势、鱼种分布与钓点排行',
            actionText: '去记录',
            onAction: () => {
              this.goAdd();
            }
          })
        } else {
          StatHeader({
            totalCount: this.totalCount,
            totalWeightG: this.totalWeightG,
            speciesCount: this.speciesCount,
            tripCount: this.tripCount,
            unit: this.unit
          })

          this.trendCard()
          this.speciesCard()
          this.spotCard()
          this.methodCard()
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
        Text('数据统计')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Text('渔获趋势、分布与钓点排行')
          .fontSize(11)
          .fontColor('#8AA0A6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
  }

  @Builder
  trendCard() {
    Column({ space: 10 }) {
      Row() {
        Text('近 6 个月渔获趋势')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Blank()
        Text('单位：尾')
          .fontSize(10)
          .fontColor('#A9BABF')
      }
      .width('100%')

      Row() {
        LineChart({
          values: this.trendValues,
          labels: this.trendLabels,
          chartWidth: 292,
          chartHeight: 168,
          color: '#2F7E86',
          fillColor: 'rgba(47, 126, 134, 0.14)'
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  speciesCard() {
    Column({ space: 12 }) {
      Text('鱼种分布')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1E3A43')
        .width('100%')

      Row({ space: 16 }) {
        PieChart({
          names: this.pieNames,
          values: this.pieValues,
          colors: this.pieColors,
          size: 150,
          centerTitle: '尾数'
        })

        Column({ space: 8 }) {
          ForEach(this.pieNames, (name: string, index: number) => {
            Row({ space: 6 }) {
              Row()
                .width(9)
                .height(9)
                .borderRadius(4.5)
                .backgroundColor(this.pieColors[index])
              Text(name)
                .fontSize(11)
                .fontColor('#445C63')
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(`${this.pieValues[index]}`)
                .fontSize(11)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1E3A43')
            }
            .width('100%')
          }, (name: string, index: number) => `${name}${index}`)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  spotCard() {
    Column({ space: 10 }) {
      Row() {
        Text('钓点排行 Top 5')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Blank()
        Text('按渔获尾数')
          .fontSize(10)
          .fontColor('#A9BABF')
      }
      .width('100%')

      if (this.hasSpots) {
        Row() {
          BarRank({
            names: this.rankNames,
            values: this.rankValues,
            chartWidth: 292,
            color: '#3D8FBF',
            unit: '尾'
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Text('录入渔获时关联钓点后，这里会展示钓点排行')
          .fontSize(11)
          .fontColor('#A9BABF')
          .width('100%')
          .padding({ top: 8, bottom: 8 })
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  methodCard() {
    Column({ space: 10 }) {
      Text('钓法分布')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1E3A43')
        .width('100%')

      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.methodNames, (name: string, index: number) => {
            Row({ space: 5 }) {
              Text(name)
                .fontSize(12)
                .fontColor(Color.White)
                .backgroundColor(FormatUtils.methodColor(name))
                .borderRadius(12)
                .padding({ left: 10, right: 10, top: 5, bottom: 5 })
              Text(`${this.methodValues[index]} 尾`)
                .fontSize(11)
                .fontColor('#6C848B')
            }
          }, (name: string, index: number) => `${name}${index}`)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }
}
