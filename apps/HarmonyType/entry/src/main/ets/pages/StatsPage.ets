import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import { Database } from '../model/Database';
import { TestRecord, formatDateTime, modeLabel, formatDuration } from '../model/TestRecord';
import { WeakKey } from '../model/KeyStat';
import { StatsService, TodaySummary } from '../service/StatsService';
import { TrendChart } from '../components/TrendChart';
import { WeakKeysCard } from '../components/WeakKeysCard';

const EMPTY_SUMMARY: TodaySummary = {
  sessions: 0,
  minutes: 0,
  bestWpm: 0,
  avgWpm: 0,
  avgAccuracy: 0,
  totalChars: 0
};

@Entry
@Component
struct StatsPage {
  @State records: TestRecord[] = [];
  @State weakKeys: WeakKey[] = [];
  @State summary: TodaySummary = EMPTY_SUMMARY;
  @State chartWpm: number[] = [];
  @State chartAcc: number[] = [];

  aboutToAppear(): void {
    this.load();
  }

  onPageShow(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const db: Database = Database.getInstance();
      await db.init(context);
      const records: TestRecord[] = await StatsService.getHistory(50);
      const weak: WeakKey[] = await StatsService.getWeakKeys(10);
      const summary: TodaySummary = await StatsService.getOverallSummary();
      const wpm: number[] = [];
      const acc: number[] = [];
      for (let i = records.length - 1; i >= 0; i--) {
        wpm.push(records[i].wpm);
        acc.push(records[i].accuracy);
      }
      this.records = records;
      this.weakKeys = weak;
      this.summary = summary;
      this.chartWpm = wpm;
      this.chartAcc = acc;
    } catch (err) {
      console.error(`Load stats failed: ${JSON.stringify(err)}`);
    }
  }

  private accuracyColor(accuracy: number): string {
    if (accuracy >= 95) {
      return '#16A34A';
    }
    if (accuracy >= 85) {
      return '#D97706';
    }
    return '#DC2626';
  }

  @Builder
  metric(label: string, value: string, unit: string, color: string) {
    Column() {
      Row() {
        Text(value)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(color)
        Text(unit)
          .fontSize(10)
          .fontColor('#94A3B8')
          .margin({ left: 2, top: 8 })
      }
      .alignItems(VerticalAlign.Bottom)
      Text(label)
        .fontSize(11)
        .fontColor('#64748B')
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(30)
          .fontColor('#0F172A')
          .width(40)
          .onClick(() => {
            router.back();
          })
        Text('统计历史')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0F172A')
        Blank()
      }
      .width('100%')
      .height(52)
      .padding({ left: 12, right: 16 })
      .backgroundColor('#F5F7FB')

      Scroll() {
        Column() {
          Column() {
            Row() {
              this.metric('总记录', `${this.summary.sessions}`, '次', '#6366F1')
              this.metric('最高 WPM', this.summary.bestWpm.toFixed(1), '', '#0EA5E9')
            }
            .width('100%')
            Row() {
              this.metric('平均 WPM', this.summary.avgWpm.toFixed(1), '', '#8B5CF6')
              this.metric('平均准确率', this.summary.avgAccuracy.toFixed(1), '%', '#10B981')
            }
            .width('100%')
            .margin({ top: 12 })
            Text(`累计正确字符 ${this.summary.totalChars} 个 · 练习 ${Math.round(this.summary.minutes)} 分钟`)
              .fontSize(11)
              .fontColor('#94A3B8')
              .margin({ top: 10 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 8 })

          Column() {
            Row() {
              Text('进步趋势')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0F172A')
              Blank()
              Text('最近 50 次')
                .fontSize(11)
                .fontColor('#94A3B8')
            }
            .width('100%')
            .margin({ bottom: 6 })
            TrendChart({ wpmData: this.chartWpm, accData: this.chartAcc })
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12 })

          WeakKeysCard({ keys: this.weakKeys })
            .margin({ top: 12 })

          Column() {
            Row() {
              Text('历史记录')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0F172A')
              Blank()
              Text(`${this.records.length} 条`)
                .fontSize(11)
                .fontColor('#94A3B8')
            }
            .width('100%')
            .margin({ bottom: 8 })

            if (this.records.length === 0) {
              Text('还没有测试记录，去首页开始第一次打字测试吧。')
                .fontSize(13)
                .fontColor('#94A3B8')
                .width('100%')
                .padding({ top: 10, bottom: 10 })
            } else {
              ForEach(this.records, (record: TestRecord) => {
                Row() {
                  Column() {
                    Row() {
                      Text(modeLabel(record.mode))
                        .fontSize(10)
                        .fontColor(record.mode === 'zh' ? '#0EA5E9' : '#6366F1')
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                        .backgroundColor(record.mode === 'zh' ? '#E0F2FE' : '#EEF2FF')
                        .borderRadius(6)
                      Text(`L${record.difficulty}`)
                        .fontSize(10)
                        .fontColor('#94A3B8')
                        .margin({ left: 6 })
                      Text(formatDateTime(record.ts))
                        .fontSize(10)
                        .fontColor('#94A3B8')
                        .margin({ left: 8 })
                    }
                    Row() {
                      Text(`${record.wpm.toFixed(1)}`)
                        .fontSize(18)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#6366F1')
                      Text(' WPM')
                        .fontSize(9)
                        .fontColor('#94A3B8')
                        .margin({ right: 10 })
                      Text(`${record.accuracy.toFixed(1)}%`)
                        .fontSize(13)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(this.accuracyColor(record.accuracy))
                      Text(` · ${formatDuration(record.durationMs)}`)
                        .fontSize(10)
                        .fontColor('#94A3B8')
                    }
                    .alignItems(VerticalAlign.Bottom)
                    .margin({ top: 4 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  Text(`${record.charCorrect}/${record.charTotal}`)
                    .fontSize(10)
                    .fontColor('#CBD5E1')
                }
                .width('100%')
                .padding({ top: 10, bottom: 10 })
                .border({ width: { bottom: 1 }, color: '#F1F5F9' })
              }, (record: TestRecord) => `record-${record.id}`)
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FB')
  }
}
