import common from '@ohos.app.ability.common';
import { Settings } from '../service/Settings';
import { DbHelper } from '../db/DbHelper';
import { HallView } from '../views/HallView';
import { TemplateView } from '../views/TemplateView';
import { BoardView } from '../views/BoardView';
import { StatsView } from '../views/StatsView';
import { ProfileView } from '../views/ProfileView';

export interface TabItem {
  name: string;
  emoji: string;
}

const TABS: TabItem[] = [
  { name: '大厅', emoji: '🏠' },
  { name: '模板', emoji: '🎲' },
  { name: '记分', emoji: '📊' },
  { name: '统计', emoji: '🏆' },
  { name: '我的', emoji: '👤' }
];

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State ready: boolean = false;
  @State refreshTick: number = 0;

  aboutToAppear(): void {
    this.initApp();
  }

  private async initApp(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      await Settings.init(ctx);
      await DbHelper.getInstance().init(ctx);
    } catch (e) {
      console.error('Index initApp failed: ' + JSON.stringify(e));
    }
    this.ready = true;
  }

  @Builder
  tabBar(item: TabItem) {
    Column({ space: 2 }) {
      Text(item.emoji)
        .fontSize(20)
      Text(item.name)
        .fontSize(11)
        .fontColor('#7A828C')
    }
    .width('100%')
    .height(52)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      if (this.ready) {
        Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
          TabContent() {
            HallView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
          }
          .tabBar(this.tabBar(TABS[0]))

          TabContent() {
            TemplateView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
          }
          .tabBar(this.tabBar(TABS[1]))

          TabContent() {
            BoardView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
          }
          .tabBar(this.tabBar(TABS[2]))

          TabContent() {
            StatsView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
          }
          .tabBar(this.tabBar(TABS[3]))

          TabContent() {
            ProfileView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
          }
          .tabBar(this.tabBar(TABS[4]))
        }
        .width('100%')
        .height('100%')
        .onChange((i: number) => {
          this.currentIndex = i;
          this.refreshTick++;
        })
      } else {
        Column() {
          Text('加载中...')
            .fontSize(14)
            .fontColor('#7A828C')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
