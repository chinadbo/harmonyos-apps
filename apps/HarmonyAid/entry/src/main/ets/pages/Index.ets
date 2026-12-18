import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { Settings } from '../service/Settings';
import { DbHelper } from '../db/DbHelper';
import { HomeView } from '../views/HomeView';
import { SceneView } from '../views/SceneView';
import { CprView } from '../views/CprView';
import { KitView } from '../views/KitView';
import { ProfileView } from '../views/ProfileView';

export interface TabItem {
  name: string;
  emoji: string;
}

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State ready: boolean = false;
  @State refreshTick: number = 0;

  private tabs: TabItem[] = [
    { name: '首页', emoji: '🏠' },
    { name: '场景', emoji: '📖' },
    { name: 'CPR', emoji: '❤️' },
    { name: '急救箱', emoji: '🧰' },
    { name: '我的', emoji: '👤' }
  ];

  aboutToAppear(): void {
    this.initApp();
  }

  async initApp(): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      await Settings.init(context);
      await DbHelper.getInstance().init(context);
      this.ready = true;
    } catch (err) {
      console.error('[Index] initApp: ' + JSON.stringify(err));
      promptAction.showToast({ message: '初始化失败' });
    }
  }

  onPageShow(): void {
    this.refreshTick++;
  }

  @Builder
  tabBar(item: TabItem) {
    Column() {
      Text(item.emoji)
        .fontSize(20)
      Text(item.name)
        .fontSize(11)
        .fontColor(this.tabs.indexOf(item) === this.currentIndex ? '#3B6FB6' : '#9AA3AD')
        .margin({ top: 2 })
    }
    .width('100%')
    .height(58)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    if (this.ready) {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          HomeView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
        }
        .tabBar(this.tabBar(this.tabs[0]))

        TabContent() {
          SceneView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
        }
        .tabBar(this.tabBar(this.tabs[1]))

        TabContent() {
          CprView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
        }
        .tabBar(this.tabBar(this.tabs[2]))

        TabContent() {
          KitView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
        }
        .tabBar(this.tabBar(this.tabs[3]))

        TabContent() {
          ProfileView({ refreshTick: $refreshTick, tabIndex: $currentIndex })
        }
        .tabBar(this.tabBar(this.tabs[4]))
      }
      .barHeight(58)
      .onChange((i: number) => {
        this.currentIndex = i;
        this.refreshTick++;
      })
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F6F8')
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
      .backgroundColor('#F5F6F8')
    }
  }
}
