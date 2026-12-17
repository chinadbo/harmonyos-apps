import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { Settings } from '../service/Settings';
import { DbHelper } from '../db/DbHelper';
import { PropertyDao } from '../db/PropertyDao';
import { EmptyState } from '../components/EmptyState';
import { OverviewView } from '../views/OverviewView';
import { PropertyView } from '../views/PropertyView';
import { LeaseView } from '../views/LeaseView';
import { BillView } from '../views/BillView';
import { MeterView } from '../views/MeterView';
import { ProfileView } from '../views/ProfileView';

export interface TabItem {
  emoji: string;
  name: string;
}

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State ready: boolean = false;
  @State refreshTick: number = 0;
  @State hasProperty: boolean = false;

  private tabs: TabItem[] = [
    { emoji: '📊', name: '概览' },
    { emoji: '🏠', name: '房源' },
    { emoji: '📄', name: '租约' },
    { emoji: '💰', name: '账单' },
    { emoji: '🔧', name: '抄表' },
    { emoji: '⚙️', name: '我的' }
  ];

  aboutToAppear(): void {
    const context = getContext(this) as common.UIAbilityContext;
    this.initApp(context);
  }

  onPageShow(): void {
    this.refreshTick++;
  }

  private async refreshHasProperty(): Promise<void> {
    try {
      const list = await PropertyDao.queryAll();
      this.hasProperty = list.length > 0;
    } catch (e) {
      console.error('Index.refreshHasProperty failed');
    }
  }

  private async initApp(context: common.UIAbilityContext): Promise<void> {
    try {
      await Settings.init(context);
      await DbHelper.getInstance().init(context);
      const list = await PropertyDao.queryAll();
      this.hasProperty = list.length > 0;
    } catch (e) {
      promptAction.showToast({ message: '初始化失败' });
    } finally {
      this.ready = true;
    }
  }

  private tabSelected(item: TabItem): boolean {
    return this.tabs[this.currentIndex].name === item.name;
  }

  @Builder
  tabBar(item: TabItem) {
    Column({ space: 2 }) {
      Text(item.emoji)
        .fontSize(20)
      Text(item.name)
        .fontSize(11)
        .fontColor(this.tabSelected(item) ? '#3B6FB6' : '#7A828C')
    }
    .width('100%')
    .height(58)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  guideCard() {
    Column({ space: 12 }) {
      EmptyState({
        icon: '🏠',
        text: '还没有房源',
        hint: '先添加一处房源，开始管理房间、租约与账单'
      })
      Button('去新增房源')
        .fontSize(14)
        .backgroundColor('#3B6FB6')
        .fontColor('#FFFFFF')
        .width('60%')
        .onClick(() => {
          this.currentIndex = 1;
        })
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  build() {
    if (this.ready) {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          if (this.ready && !this.hasProperty) {
            Scroll() {
              Column() {
                this.guideCard()
              }
              .width('100%')
              .padding(14)
            }
            .width('100%')
            .height('100%')
            .backgroundColor('#F5F6F8')
            .align(Alignment.Top)
          } else if (this.ready) {
            OverviewView({ refreshTick: $refreshTick })
          }
        }
        .tabBar(this.tabBar(this.tabs[0]))

        TabContent() {
          PropertyView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(this.tabs[1]))

        TabContent() {
          LeaseView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(this.tabs[2]))

        TabContent() {
          BillView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(this.tabs[3]))

        TabContent() {
          MeterView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(this.tabs[4]))

        TabContent() {
          ProfileView({ refreshTick: $refreshTick })
        }
        .tabBar(this.tabBar(this.tabs[5]))
      }
      .barHeight(58)
      .barBackgroundColor('#FFFFFF')
      .backgroundColor('#F5F6F8')
      .onChange((index: number) => {
        this.currentIndex = index;
        this.refreshTick++;
        this.refreshHasProperty();
      })
    } else {
      Column() {
        Text('初始化中...')
          .fontSize(14)
          .fontColor('#7A828C')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .backgroundColor('#F5F6F8')
    }
  }
}
