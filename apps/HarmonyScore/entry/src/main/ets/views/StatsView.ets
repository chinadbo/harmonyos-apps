import promptAction from '@ohos.promptAction';
import { PlayerStat } from '../model/PlayerStat';
import { ScoreTemplate } from '../model/Template';
import { TEMPLATES } from '../data/TemplateData';
import { StatsDao, TemplateUse, TotalStat } from '../db/StatsDao';
import { lastNDays, shortDate } from '../util/DateUtil';
import { StatCard } from '../components/StatCard';
import { EmptyState } from '../components/EmptyState';
import { WeekChart } from '../components/WeekChart';
import { RankRow } from '../components/RankRow';

@Component
export struct StatsView {
  @Link @Watch("onRefresh") refreshTick: number;
  @Link tabIndex: number;
  @State stats: PlayerStat[] = [];
  @State days7: number[] = [0, 0, 0, 0, 0, 0, 0];
  @State labels7: string[] = [];
  @State topTpl: TemplateUse[] = [];
  @State totalSessions: number = 0;
  @State totalRounds: number = 0;
  @State totalPlayers: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private toast(msg: string): void {
    try {
      promptAction.showToast({ message: msg });
    } catch (e) {
      console.error('StatsView showToast failed: ' + JSON.stringify(e));
    }
  }

  async load(): Promise<void> {
    try {
      const stats: PlayerStat[] = await StatsDao.playerStats();
      const counts: number[] = await StatsDao.last7SessionCounts();
      const days: string[] = lastNDays(7);
      const labels: string[] = [];
      for (let i: number = 0; i < days.length; i++) {
        labels.push(shortDate(days[i]));
      }
      const top: TemplateUse[] = await StatsDao.templateUsage(5);
      const totals: TotalStat = await StatsDao.totals();
      this.stats = stats;
      this.days7 = counts.length === 7 ? counts : [0, 0, 0, 0, 0, 0, 0];
      this.labels7 = labels;
      this.topTpl = top;
      this.totalSessions = totals.sessions;
      this.totalRounds = totals.rounds;
      this.totalPlayers = totals.players;
    } catch (e) {
      console.error('StatsView load failed: ' + JSON.stringify(e));
      this.toast('加载统计失败');
    }
  }

  private tplName(id: string): string {
    for (let i: number = 0; i < TEMPLATES.length; i++) {
      const tpl: ScoreTemplate = TEMPLATES[i];
      if (tpl.id === id) {
        return tpl.name;
      }
    }
    return id;
  }

  private maxUsage(): number {
    let max: number = 0;
    for (let i: number = 0; i < this.topTpl.length; i++) {
      if (this.topTpl[i].count > max) {
        max = this.topTpl[i].count;
      }
    }
    return max;
  }

  private usagePercent(count: number): string {
    const max: number = this.maxUsage();
    if (max <= 0) {
      return '0%';
    }
    return Math.round(count * 100 / max) + '%';
  }

  build() {
    Scroll() {
      Column() {
        Text('战绩统计')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')

        Row({ space: 8 }) {
          StatCard({ label: '累计对局', value: String(this.totalSessions) })
          StatCard({ label: '累计回合', value: String(this.totalRounds) })
          StatCard({ label: '参与玩家', value: String(this.totalPlayers) })
        }
        .width('100%')
        .margin({ top: 12 })

        Column() {
          Text('近 7 日对局')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
          WeekChart({ counts: this.days7, labels: this.labels7 })
        }
        .width('100%')
        .padding(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .margin({ top: 12 })

        Text('玩家排行榜')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
          .margin({ top: 16, bottom: 8 })

        if (this.stats.length > 0) {
          Column() {
            ForEach(this.stats, (s: PlayerStat, index: number) => {
              RankRow({
                rank: index + 1,
                name: s.name,
                value: s.winRate + '%',
                sub: s.sessions + ' 场 · ' + s.wins + ' 胜 · ' + s.total + ' 分',
                highlight: index === 0
              })
            }, (s: PlayerStat) => s.name)
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        } else {
          Column() {
            EmptyState({ icon: '🏆', text: '还没有战绩', hint: '完成一局对战后就会出现在这里' })
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        }

        Text('模板热度 Top5')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
          .margin({ top: 16, bottom: 8 })

        if (this.topTpl.length > 0) {
          Column({ space: 12 }) {
            ForEach(this.topTpl, (t: TemplateUse) => {
              Column({ space: 5 }) {
                Row() {
                  Text(this.tplName(t.templateId))
                    .fontSize(13)
                    .fontColor('#1B1F24')
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(t.count + ' 次')
                    .fontSize(12)
                    .fontColor('#7A828C')
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Row() {
                  Row()
                    .width(this.usagePercent(t.count))
                    .height(10)
                    .backgroundColor('#3B6FB6')
                    .borderRadius(5)
                }
                .width('100%')
                .height(10)
                .backgroundColor('#ECEFF3')
                .borderRadius(5)
              }
              .width('100%')
            }, (t: TemplateUse) => t.templateId)
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        } else {
          Column() {
            EmptyState({ icon: '📊', text: '还没有模板使用记录', hint: '开局记分后这里会显示模板热度' })
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        }

        Text('统计仅基于本机记录的对局')
          .fontSize(12)
          .fontColor('#9AA3AD')
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 16, bottom: 8 })
      }
      .width('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
