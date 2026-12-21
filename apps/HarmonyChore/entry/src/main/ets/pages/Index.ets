import promptAction from '@ohos.promptAction';
import common from '@ohos.app.ability.common';
import { DbUtil } from '../db/DbUtil';
import { Scheduler } from '../service/Scheduler';
import { RemindService } from '../service/RemindService';
import { seedPresetChores } from '../data/PresetChores';
import { TodayView } from '../views/TodayView';
import { WeekView } from '../views/WeekView';
import { ChoreView } from '../views/ChoreView';
import { MemberView } from '../views/MemberView';
import { StatsView } from '../views/StatsView';

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State ready: boolean = false;
  @State initError: boolean = false;

  aboutToAppear(): void {
    this.bootstrap();
  }

  private async bootstrap(): Promise<void> {
    this.initError = false;
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      if (!DbUtil.isReady()) {
        await DbUtil.init(context);
      }
      await Scheduler.init(context);
      await RemindService.init(context);
      await seedPresetChores();
      this.ready = true;
      RemindService.checkDailyRemind();
    } catch (err) {
      console.error('Index bootstrap failed: ' + JSON.stringify(err));
      this.initError = true;
      promptAction.showToast({ message: '本地数据初始化失败，请重试' });
    }
  }

  @Builder
  tabItem(label: string, icon: string, index: number) {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(20)
        .opacity(this.tabIndex === index ? 1 : 0.55)
      Text(label)
        .fontSize(11)
        .fontWeight(this.tabIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.tabIndex === index ? '#2E9B8A' : '#8A979B')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      if (!this.ready) {
        if (this.initError) {
          Column({ space: 12 }) {
            Text('⚠️')
              .fontSize(36)
            Text('本地数据初始化失败')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2A2E')
            Text('请点击下方按钮重试；若仍失败，请重启应用')
              .fontSize(12)
              .fontColor('#8A979B')
            Text('重新加载')
              .fontSize(13)
              .fontColor(Color.White)
              .padding({ left: 18, right: 18, top: 9, bottom: 9 })
              .backgroundColor('#2E9B8A')
              .borderRadius(14)
              .onClick(() => {
                this.bootstrap();
              })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#F3F7F6')
        } else {
          Column({ space: 12 }) {
            LoadingProgress()
              .width(40)
              .height(40)
              .color('#2E9B8A')
            Text('正在准备你的家务数据…')
              .fontSize(13)
              .fontColor('#8A979B')
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#F3F7F6')
        }
      } else {
        Tabs({ barPosition: BarPosition.End, index: this.tabIndex }) {
          TabContent() {
            TodayView({
              active: this.tabIndex === 0,
              onGoMember: () => {
                this.tabIndex = 3;
              }
            })
          }
          .tabBar(this.tabItem('今日', '🏠', 0))

          TabContent() {
            WeekView({
              active: this.tabIndex === 1,
              onGoMember: () => {
                this.tabIndex = 3;
              }
            })
          }
          .tabBar(this.tabItem('排班', '📅', 1))

          TabContent() {
            ChoreView({ active: this.tabIndex === 2 })
          }
          .tabBar(this.tabItem('家务', '🧹', 2))

          TabContent() {
            MemberView({ active: this.tabIndex === 3 })
          }
          .tabBar(this.tabItem('成员', '👪', 3))

          TabContent() {
            StatsView({ active: this.tabIndex === 4 })
          }
          .tabBar(this.tabItem('统计', '📊', 4))
        }
        .barHeight(60)
        .barMode(BarMode.Fixed)
        .barBackgroundColor(Color.White)
        .scrollable(false)
        .animationDuration(180)
        .onChange((index: number) => {
          this.tabIndex = index;
        })
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F7F6')
  }
}
