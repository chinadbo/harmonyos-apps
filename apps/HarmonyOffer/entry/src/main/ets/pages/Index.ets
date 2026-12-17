import common from '@ohos.app.ability.common';
import { Settings } from '../service/Settings';
import { DbHelper } from '../db/DbHelper';
import { OverviewView } from '../views/OverviewView';
import { JobView } from '../views/JobView';
import { InterviewView } from '../views/InterviewView';
import { OfferView } from '../views/OfferView';
import { ProfileView } from '../views/ProfileView';

export interface TabItem {
  name: string;
  emoji: string;
  index: number;
}

const TAB_ITEMS: TabItem[] = [
  { name: '概览', emoji: '🏠', index: 0 },
  { name: '岗位', emoji: '💼', index: 1 },
  { name: '面试', emoji: '🎯', index: 2 },
  { name: 'Offer', emoji: '💰', index: 3 },
  { name: '我的', emoji: '👤', index: 4 }
];

const COLOR_ACTIVE: string = '#3B6FB6';
const COLOR_INACTIVE: string = '#9AA3AD';
const TAB_HEIGHT: number = 58;

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State ready: boolean = false;
  @State refreshTick: number = 0;

  aboutToAppear(): void {
    this.initApp();
  }

  onPageShow(): void {
    this.refreshTick++;
  }

  private async initApp(): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      await Settings.init(context);
      await DbHelper.getInstance().init(context);
    } catch (e) {
      console.error('Index initApp failed');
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
        .fontWeight(this.currentIndex === item.index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentIndex === item.index ? COLOR_ACTIVE : COLOR_INACTIVE)
    }
    .width('100%')
    .height(TAB_HEIGHT)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    if (this.ready) {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          OverviewView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(TAB_ITEMS[0]))

        TabContent() {
          JobView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(TAB_ITEMS[1]))

        TabContent() {
          InterviewView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(TAB_ITEMS[2]))

        TabContent() {
          OfferView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(TAB_ITEMS[3]))

        TabContent() {
          ProfileView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(TAB_ITEMS[4]))
      }
      .width('100%')
      .height('100%')
      .barHeight(TAB_HEIGHT)
      .barMode(BarMode.Fixed)
      .backgroundColor('#F5F7FA')
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    } else {
      Column({ space: 12 }) {
        LoadingProgress()
          .width(44)
          .height(44)
          .color(COLOR_ACTIVE)
        Text('正在加载...')
          .fontSize(14)
          .fontColor('#7A828C')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .backgroundColor('#F5F7FA')
    }
  }
}
