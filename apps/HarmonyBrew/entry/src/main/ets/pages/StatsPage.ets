import { Database } from '../model/Database';
import { BrewSessionView, scoreArrayOf } from '../model/BrewSession';
import { FlavorWheel } from '../components/FlavorWheel';
import { TrendChart } from '../components/TrendChart';
import { formatDate } from '../utils/Format';

interface MethodStat {
  name: string;
  count: number;
}

interface BeanAccumulator {
  name: string;
  sum: number;
  count: number;
}

interface BeanStat {
  name: string;
  avg: number;
  count: number;
}

@Component
export struct StatsPage {
  private db: Database = Database.getInstance();

  @State sessions: BrewSessionView[] = [];
  @State totalCount: number = 0;
  @State avgOverall: number = 0;
  @State topMethod: string = '—';
  @State trendScores: number[] = [];
  @State trendLabels: string[] = [];
  @State radarAvg: number[] = [0, 0, 0, 0, 0];
  @State methodStats: MethodStat[] = [];
  @State beanStats: BeanStat[] = [];
  @State maxMethodCount: number = 1;
  @StorageProp('brewRefreshTick') @Watch('onRefresh') refreshTick: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.sessions = await this.db.getSessionViews();
    } catch (err) {
      this.sessions = [];
    }
    this.compute();
  }

  private compute(): void {
    const items: BrewSessionView[] = this.sessions;
    this.totalCount = items.length;
    if (items.length === 0) {
      this.avgOverall = 0;
      this.topMethod = '—';
      this.trendScores = [];
      this.trendLabels = [];
      this.radarAvg = [0, 0, 0, 0, 0];
      this.methodStats = [];
      this.beanStats = [];
      this.maxMethodCount = 1;
      return;
    }

    let overallSum: number = 0;
    items.forEach((item: BrewSessionView) => {
      overallSum += item.scoreOverall;
    });
    this.avgOverall = overallSum / items.length;

    // 趋势（升序取最近 12 次）
    const asc: BrewSessionView[] = items.slice();
    asc.sort((a: BrewSessionView, b: BrewSessionView) => a.brewDate - b.brewDate);
    const recent: BrewSessionView[] = asc.slice(Math.max(0, asc.length - 12));
    const scores: number[] = [];
    const labels: string[] = [];
    recent.forEach((item: BrewSessionView) => {
      scores.push(item.scoreOverall);
      const d: string = formatDate(item.brewDate);
      labels.push(d.length >= 10 ? d.substring(5) : d);
    });
    this.trendScores = scores;
    this.trendLabels = labels;

    // 风味画像平均
    const sums: number[] = [0, 0, 0, 0, 0];
    items.forEach((item: BrewSessionView) => {
      const arr: number[] = scoreArrayOf(item);
      for (let i = 0; i < sums.length; i++) {
        sums[i] += arr[i];
      }
    });
    const avg: number[] = [];
    sums.forEach((v: number) => {
      avg.push(Math.round((v / items.length) * 10) / 10);
    });
    this.radarAvg = avg;

    // 器具分布
    const methodMap: Map<string, number> = new Map<string, number>();
    items.forEach((item: BrewSessionView) => {
      const current: number = methodMap.get(item.method) ?? 0;
      methodMap.set(item.method, current + 1);
    });
    const methodList: MethodStat[] = [];
    methodMap.forEach((count: number, name: string) => {
      methodList.push({ name: name, count: count });
    });
    methodList.sort((a: MethodStat, b: MethodStat) => b.count - a.count);
    this.methodStats = methodList;
    this.maxMethodCount = methodList.length > 0 ? methodList[0].count : 1;
    this.topMethod = methodList.length > 0 ? methodList[0].name : '—';

    // 豆子对比
    const beanMap: Map<number, BeanAccumulator> = new Map<number, BeanAccumulator>();
    items.forEach((item: BrewSessionView) => {
      const acc: BeanAccumulator | undefined = beanMap.get(item.beanId);
      if (acc) {
        acc.sum += item.scoreOverall;
        acc.count += 1;
      } else {
        beanMap.set(item.beanId, { name: item.beanName, sum: item.scoreOverall, count: 1 });
      }
    });
    const beanList: BeanStat[] = [];
    beanMap.forEach((acc: BeanAccumulator) => {
      beanList.push({
        name: acc.name,
        avg: acc.count > 0 ? acc.sum / acc.count : 0,
        count: acc.count
      });
    });
    beanList.sort((a: BeanStat, b: BeanStat) => b.avg - a.avg);
    this.beanStats = beanList;
  }

  @Builder
  bar(percent: number) {
    Row() {
      Row()
        .width(Math.max(3, Math.round(percent)) + '%')
        .height(10)
        .borderRadius(5)
        .backgroundColor($r('app.color.accent'))
    }
    .width('100%')
    .height(10)
    .backgroundColor($r('app.color.surface_alt'))
    .borderRadius(5)
  }

  @Builder
  statCard(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.brand_primary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(label)
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .padding({ top: 14, bottom: 14 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(14)
  }

  build() {
    Column() {
      Column({ space: 4 }) {
        Text('数据统计')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('冲煮趋势 · 风味画像 · 器具与豆子对比')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 12 })

      if (this.totalCount === 0) {
        Column({ space: 10 }) {
          Text('暂无统计数据')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('完成冲煮并记录风味评分后，这里会生成趋势与对比图表。')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .padding(24)
      } else {
        Scroll() {
          Column({ space: 14 }) {
            Row({ space: 10 }) {
              this.statCard('冲煮次数', '' + this.totalCount)
              this.statCard('平均评分', this.avgOverall.toFixed(1))
              this.statCard('常用器具', this.topMethod)
            }
            .width('100%')

            Column({ space: 10 }) {
              Text('评分趋势')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_primary'))
                .width('100%')
              TrendChart({ scores: this.trendScores, labels: this.trendLabels, chartHeight: 190 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)

            Column({ space: 6 }) {
              Text('风味画像（平均）')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_primary'))
                .width('100%')
              Row() {
                FlavorWheel({ scores: this.radarAvg, size: 240 })
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)

            Column({ space: 10 }) {
              Text('器具分布')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_primary'))
                .width('100%')
              ForEach(this.methodStats, (item: MethodStat) => {
                Column({ space: 4 }) {
                  Row() {
                    Text(item.name)
                      .fontSize(12)
                      .fontColor($r('app.color.text_primary'))
                      .layoutWeight(1)
                    Text(item.count + ' 次')
                      .fontSize(11)
                      .fontColor($r('app.color.text_secondary'))
                  }
                  .width('100%')
                  this.bar((item.count / this.maxMethodCount) * 100)
                }
                .width('100%')
              }, (item: MethodStat) => 'method_' + item.name)
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)

            Column({ space: 10 }) {
              Text('豆子对比（按平均评分）')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_primary'))
                .width('100%')
              ForEach(this.beanStats, (item: BeanStat) => {
                Column({ space: 4 }) {
                  Row() {
                    Text(item.name)
                      .fontSize(12)
                      .fontColor($r('app.color.text_primary'))
                      .layoutWeight(1)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.avg.toFixed(1) + ' 分 · ' + item.count + ' 次')
                      .fontSize(11)
                      .fontColor($r('app.color.text_secondary'))
                  }
                  .width('100%')
                  this.bar((item.avg / 10) * 100)
                }
                .width('100%')
              }, (item: BeanStat) => 'bean_' + item.name)
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)

            Blank().height(16)
          }
          .width('100%')
          .padding({ left: 18, right: 18, bottom: 24 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
