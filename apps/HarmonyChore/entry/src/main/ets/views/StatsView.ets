import promptAction from '@ohos.promptAction';
import { MemberDao } from '../db/MemberDao';
import { ChoreLogDao, CategoryStat, DateCount, HistoryItem, MemberCount } from '../db/ChoreLogDao';
import { Member } from '../model/Member';
import { DateUtil } from '../util/DateUtil';
import { categoryColor } from '../data/PresetChores';
import { MemberAvatar } from '../components/MemberAvatar';
import { EmptyView } from '../components/EmptyView';
import { StatBar, BarItem } from '../components/StatBar';
import { StatRing, RingItem } from '../components/StatRing';
import { TrendLine, TrendPointItem } from '../components/TrendLine';

class CategoryLegend {
  label: string = '';
  count: number = 0;
  color: string = '';
  percentText: string = '';
}

@Component
export struct StatsView {
  @Prop @Watch('onActiveChange') active: boolean = false;

  @State loading: boolean = true;
  @State hasData: boolean = false;
  @State totalCompleted: number = 0;
  @State weekCompleted: number = 0;
  @State memberCount: number = 0;
  @State barItems: BarItem[] = [];
  @State ringItems: RingItem[] = [];
  @State ringLegend: CategoryLegend[] = [];
  @State ringTotal: number = 0;
  @State trendPoints: TrendPointItem[] = [];
  @State history: HistoryItem[] = [];
  @State latestDoneId: number = 0;

  private memberDao: MemberDao = new MemberDao();
  private logDao: ChoreLogDao = new ChoreLogDao();

  aboutToAppear(): void {
    if (this.active) {
      this.load();
    }
  }

  onActiveChange(propName: string): void {
    if (this.active) {
      this.load();
    }
  }

  private async load(): Promise<void> {
    try {
      const today: string = DateUtil.todayStr();
      const members: Member[] = await this.memberDao.queryAll();
      this.memberCount = members.length;

      const totalCounts: MemberCount[] = await this.logDao.countByMember();
      const bars: BarItem[] = [];
      let total: number = 0;
      for (let i = 0; i < members.length; i++) {
        let cnt: number = 0;
        for (let j = 0; j < totalCounts.length; j++) {
          if (totalCounts[j].memberId === members[i].id) {
            cnt = totalCounts[j].count;
            break;
          }
        }
        total += cnt;
        const item: BarItem = {
          label: members[i].name,
          value: cnt,
          color: members[i].colorHex
        };
        bars.push(item);
      }
      this.barItems = bars;
      this.totalCompleted = total;

      const cats: CategoryStat[] = await this.logDao.countByCategory();
      let catTotal: number = 0;
      for (let i = 0; i < cats.length; i++) {
        catTotal += cats[i].count;
      }
      const rings: RingItem[] = [];
      const legend: CategoryLegend[] = [];
      for (let i = 0; i < cats.length; i++) {
        const color: string = categoryColor(cats[i].category);
        const rItem: RingItem = {
          label: cats[i].category,
          value: cats[i].count,
          color: color
        };
        rings.push(rItem);
        const lg: CategoryLegend = new CategoryLegend();
        lg.label = cats[i].category;
        lg.count = cats[i].count;
        lg.color = color;
        lg.percentText = catTotal > 0
          ? Math.round(cats[i].count * 100 / catTotal).toString() + '%'
          : '0%';
        legend.push(lg);
      }
      this.ringItems = rings;
      this.ringLegend = legend;
      this.ringTotal = catTotal;

      const since: string = DateUtil.addDays(today, -29);
      const weekSince: string = DateUtil.addDays(today, -6);
      const dateCounts: DateCount[] = await this.logDao.countByDateRange(since, today);
      const countMap: Map<string, number> = new Map();
      for (let i = 0; i < dateCounts.length; i++) {
        countMap.set(dateCounts[i].dateStr, dateCounts[i].count);
      }
      const points: TrendPointItem[] = [];
      let weekSum: number = 0;
      for (let i = 0; i < 30; i++) {
        const d: string = DateUtil.addDays(since, i);
        const v: number = countMap.get(d) ?? 0;
        const p: TrendPointItem = {
          label: DateUtil.shortDate(d),
          value: v
        };
        points.push(p);
        if (d >= weekSince) {
          weekSum += v;
        }
      }
      this.trendPoints = points;
      this.weekCompleted = weekSum;

      const hist: HistoryItem[] = await this.logDao.queryHistory(40);
      this.history = hist;
      let latest: number = 0;
      for (let i = 0; i < hist.length; i++) {
        if (!hist[i].skipped) {
          latest = hist[i].id;
          break;
        }
      }
      this.latestDoneId = latest;
      this.hasData = total > 0 || hist.length > 0;
    } catch (err) {
      console.error('StatsView load failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '统计数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private confirmUndo(item: HistoryItem): void {
    AlertDialog.show({
      title: '撤销最近一次打卡',
      message: '确定撤销「' + item.memberName + ' · ' + item.choreTitle + '」的这次打卡吗？统计会同步更新。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '撤销',
        fontColor: '#E86A5E',
        action: () => {
          this.undoLog(item.id);
        }
      }
    });
  }

  private async undoLog(id: number): Promise<void> {
    try {
      await this.logDao.deleteById(id);
      promptAction.showToast({ message: '已撤销该次打卡' });
      await this.load();
    } catch (err) {
      console.error('undoLog failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '撤销失败，请重试' });
    }
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 3 }) {
          Text('统计')
            .fontSize(23)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2A2E')
          Text('完成榜 · 类别分布 · 30 天趋势 · 历史时间线')
            .fontSize(12)
            .fontColor('#7C8B8F')
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        if (this.loading) {
          Column({ space: 10 }) {
            LoadingProgress()
              .width(36)
              .height(36)
              .color('#2E9B8A')
            Text('正在汇总打卡数据…')
              .fontSize(12)
              .fontColor('#8A979B')
          }
          .width('100%')
          .padding({ top: 60 })
        } else {
          Row({ space: 10 }) {
            Column({ space: 3 }) {
              Text(this.totalCompleted.toString())
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2E9B8A')
              Text('累计完成')
                .fontSize(11)
                .fontColor('#8A979B')
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({ radius: 8, color: '#120E2A2A', offsetY: 2 })

            Column({ space: 3 }) {
              Text(this.weekCompleted.toString())
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#F5A623')
              Text('近 7 天完成')
                .fontSize(11)
                .fontColor('#8A979B')
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({ radius: 8, color: '#120E2A2A', offsetY: 2 })

            Column({ space: 3 }) {
              Text(this.memberCount.toString())
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#4FA3D1')
              Text('家庭成员')
                .fontSize(11)
                .fontColor('#8A979B')
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({ radius: 8, color: '#120E2A2A', offsetY: 2 })
          }
          .width('100%')

          if (!this.hasData) {
            EmptyView({
              icon: '📊',
              title: '还没有统计数据',
              subtitle: '在今日页完成家务打卡后，这里会生成成员完成榜、类别分布环形图、30 天趋势折线和历史时间线',
              actionText: ''
            })
          } else {
            Column({ space: 8 }) {
              Column({ space: 2 }) {
                Text('成员完成榜')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2A2E')
                Text('全部时间累计完成次数 · 柱越高贡献越多')
                  .fontSize(11)
                  .fontColor('#9AA8AB')
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')

              StatBar({ items: this.barItems, chartHeight: 200 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(18)
            .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })

            Column({ space: 10 }) {
              Column({ space: 2 }) {
                Text('家务类别分布')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2A2E')
                Text('按分类统计累计完成次数')
                  .fontSize(11)
                  .fontColor('#9AA8AB')
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')

              Row({ space: 14 }) {
                StatRing({
                  items: this.ringItems,
                  ringSize: 156,
                  centerText: this.ringTotal.toString(),
                  centerSub: '总完成'
                })

                Column({ space: 8 }) {
                  if (this.ringLegend.length === 0) {
                    Text('暂无分类数据')
                      .fontSize(12)
                      .fontColor('#8A979B')
                  } else {
                    ForEach(this.ringLegend, (lg: CategoryLegend) => {
                      Row({ space: 6 }) {
                        Circle()
                          .width(9)
                          .height(9)
                          .fill(lg.color)
                        Text(lg.label)
                          .fontSize(13)
                          .fontColor('#1F2A2E')
                          .layoutWeight(1)
                        Text(lg.count.toString() + ' 次')
                          .fontSize(12)
                          .fontColor('#5B6B6F')
                        Text(lg.percentText)
                          .fontSize(11)
                          .fontColor('#9AA8AB')
                          .width(36)
                          .textAlign(TextAlign.End)
                      }
                      .width('100%')
                    }, (lg: CategoryLegend): string => 'legend_' + lg.label + '_' + lg.count.toString())
                  }
                }
                .layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(18)
            .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })

            Column({ space: 8 }) {
              Column({ space: 2 }) {
                Text('近 30 天完成趋势')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2A2E')
                Text('每日完成次数（不含跳过）· 近 7 天共 ' + this.weekCompleted.toString() + ' 次')
                  .fontSize(11)
                  .fontColor('#9AA8AB')
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')

              TrendLine({ points: this.trendPoints, chartHeight: 180 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(18)
            .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })

            Column({ space: 10 }) {
              Row() {
                Text('历史时间线')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2A2E')
                  .layoutWeight(1)
                Text('最近 ' + this.history.length.toString() + ' 条')
                  .fontSize(11)
                  .fontColor('#9AA8AB')
              }
              .width('100%')

              if (this.history.length === 0) {
                Text('还没有打卡或跳过记录')
                  .fontSize(12)
                  .fontColor('#8A979B')
                  .padding({ top: 8, bottom: 8 })
              } else {
                Column({ space: 10 }) {
                  ForEach(this.history, (item: HistoryItem) => {
                    Row({ space: 8 }) {
                      Column({ space: 1 }) {
                        Text(DateUtil.shortDate(item.dateStr))
                          .fontSize(11)
                          .fontColor('#5B6B6F')
                        Text(DateUtil.timeHM(item.doneAt))
                          .fontSize(10)
                          .fontColor('#A5B2B5')
                      }
                      .width(46)
                      .alignItems(HorizontalAlign.Start)

                      Circle()
                        .width(7)
                        .height(7)
                        .fill(item.skipped ? '#C5D0D2' : item.memberColor)

                      MemberAvatar({ name: item.memberName, colorHex: item.memberColor, size: 26 })

                      Column({ space: 1 }) {
                        Row({ space: 4 }) {
                          Text(item.memberName + ' · ' + item.choreIcon + ' ' + item.choreTitle)
                            .fontSize(13)
                            .fontColor(item.skipped ? '#8A979B' : '#1F2A2E')
                            .maxLines(1)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                            .layoutWeight(1)
                          if (item.skipped) {
                            Text('跳过')
                              .fontSize(10)
                              .fontColor('#B7791F')
                              .backgroundColor('#FFF4E0')
                              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                              .borderRadius(8)
                          }
                        }
                        .width('100%')

                        if (item.skipped) {
                          Text(item.reason !== '' ? '原因：' + item.reason : '未填写原因')
                            .fontSize(10)
                            .fontColor('#9AA8AB')
                            .maxLines(2)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      if (item.id === this.latestDoneId) {
                        Text('撤销')
                          .fontSize(11)
                          .fontColor('#E86A5E')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .backgroundColor('#FDEDEB')
                          .borderRadius(10)
                          .onClick(() => {
                            this.confirmUndo(item);
                          })
                      }
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)
                  }, (item: HistoryItem): string => 'hist_' + item.id.toString() + '|' +
                    (item.skipped ? '1' : '0') + '|' + item.doneAt.toString())
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(18)
            .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })
          }
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F7F6')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
