import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import { Database } from '../model/Database';
import { GoalService } from '../service/GoalService';
import { StatsService, TodaySummary } from '../service/StatsService';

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
struct Index {
  @State summary: TodaySummary = EMPTY_SUMMARY;
  @StorageProp('streakDays') streakDays: number = 0;
  @StorageProp('goalSessions') goalSessions: number = 3;
  @StorageProp('goalMinutes') goalMinutes: number = 10;

  aboutToAppear(): void {
    this.load();
  }

  onPageShow(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      await Database.getInstance().init(context);
      const summary: TodaySummary = await StatsService.getTodaySummary();
      const settings = await GoalService.getSettings(context);
      const streak: number = await GoalService.getStreak(context);
      this.summary = summary;
      AppStorage.setOrCreate('streakDays', streak);
      AppStorage.setOrCreate('goalSessions', settings.dailySessions);
      AppStorage.setOrCreate('goalMinutes', settings.dailyMinutes);
    } catch (err) {
      console.error(`Load home summary failed: ${JSON.stringify(err)}`);
    }
  }

  private go(url: string): void {
    router.pushUrl({ url: url }).catch((err: Error) => {
      console.error(`Navigate to ${url} failed: ${err.message}`);
    });
  }

  private goalPercent(): number {
    if (this.goalSessions <= 0) {
      return 0;
    }
    const percent: number = (this.summary.sessions / this.goalSessions) * 100;
    return percent > 100 ? 100 : percent;
  }

  @Builder
  heroStat(label: string, value: string) {
    Column() {
      Text(value)
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
      Text(label)
        .fontSize(11)
        .fontColor('#E0E7FF')
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Row() {
            Column() {
              Text('HarmonyType')
                .fontSize(26)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0F172A')
              Text('鸿蒙打字速度训练')
                .fontSize(12)
                .fontColor('#64748B')
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Row() {
              Text(`${this.streakDays}`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#EA580C')
              Text(' 天连续')
                .fontSize(12)
                .fontColor('#9A3412')
            }
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .backgroundColor('#FFEDD5')
            .borderRadius(16)
          }
          .width('100%')
          .margin({ top: 8, bottom: 16 })

          Column() {
            Row() {
              this.heroStat('今日最高 WPM', this.summary.bestWpm.toFixed(1))
              this.heroStat('练习次数', `${this.summary.sessions}`)
              this.heroStat('练习分钟', `${Math.round(this.summary.minutes)}`)
            }
            .width('100%')

            Row() {
              Text('平均准确率')
                .fontSize(11)
                .fontColor('#C7D2FE')
              Text(` ${this.summary.avgAccuracy.toFixed(1)}%`)
                .fontSize(11)
                .fontColor('#FFFFFF')
              Blank()
              Text(`累计字符 ${this.summary.totalChars}`)
                .fontSize(11)
                .fontColor('#C7D2FE')
            }
            .width('100%')
            .margin({ top: 14 })
          }
          .width('100%')
          .padding(18)
          .borderRadius(20)
          .backgroundColor('#4F46E5')

          Column() {
            Row() {
              Text('每日目标')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0F172A')
              Blank()
              Text(`${this.summary.sessions} / ${this.goalSessions} 次`)
                .fontSize(12)
                .fontColor('#6366F1')
            }
            .width('100%')

            Progress({ value: this.goalPercent(), total: 100, type: ProgressType.Linear })
              .width('100%')
              .height(8)
              .color('#6366F1')
              .backgroundColor('#E2E8F0')
              .margin({ top: 10 })

            Text(`目标练习 ${this.goalMinutes} 分钟 · 今天已完成 ${Math.round(this.summary.minutes)} 分钟`)
              .fontSize(11)
              .fontColor('#94A3B8')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 14 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            Row() {
              Column() {
                Text('开始打字测试')
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
                Text('英文分级词库 / 中文拼音短句 · 实时逐字高亮')
                  .fontSize(12)
                  .fontColor('#E0E7FF')
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text('›')
                .fontSize(30)
                .fontColor('#FFFFFF')
            }
            .width('100%')
          }
          .width('100%')
          .padding(18)
          .backgroundColor('#6366F1')
          .borderRadius(18)
          .margin({ top: 14 })
          .onClick(() => {
            this.go('pages/TypingTestPage');
          })

          Row() {
            Column() {
              Text('键位课程')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0F172A')
              Text('8 节盲打课程')
                .fontSize(11)
                .fontColor('#94A3B8')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .onClick(() => {
              this.go('pages/LessonPage');
            })

            Column() {
              Text('统计历史')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0F172A')
              Text('趋势与弱点分析')
                .fontSize(11)
                .fontColor('#94A3B8')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ left: 12 })
            .onClick(() => {
              this.go('pages/StatsPage');
            })
          }
          .width('100%')
          .margin({ top: 12 })

          Row() {
            Text('设置')
              .fontSize(14)
              .fontColor('#475569')
            Blank()
            Text('每日目标 · 提醒 · 数据管理')
              .fontSize(11)
              .fontColor('#94A3B8')
            Text(' ›')
              .fontSize(16)
              .fontColor('#94A3B8')
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12 })
          .onClick(() => {
            this.go('pages/SettingsPage');
          })

          Text('提示：既可用系统输入法打字，也可点击虚拟键盘练习指法。所有数据仅保存在本机。')
            .fontSize(11)
            .fontColor('#94A3B8')
            .margin({ top: 16, bottom: 24 })
            .width('100%')
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FB')
  }
}
