import { BeansPage } from './BeansPage';
import { BrewPage } from './BrewPage';
import { HistoryPage } from './HistoryPage';
import { StatsPage } from './StatsPage';
import { SettingsPage } from './SettingsPage';
import { REFRESH_KEY } from '../utils/AppKeys';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;

  aboutToAppear(): void {
    if (AppStorage.get<number>(REFRESH_KEY) === undefined) {
      AppStorage.setOrCreate<number>(REFRESH_KEY, 0);
    }
  }

  onPageShow(): void {
    this.bumpRefresh();
  }

  private bumpRefresh(): void {
    const current: number = AppStorage.get<number>(REFRESH_KEY) ?? 0;
    AppStorage.setOrCreate<number>(REFRESH_KEY, current + 1);
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 5 }) {
      Row()
        .width(22)
        .height(4)
        .borderRadius(2)
        .backgroundColor(this.currentIndex === index ? $r('app.color.accent') : Color.Transparent)
      Text(title)
        .fontSize(13)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentIndex === index ? $r('app.color.brand_primary') : $r('app.color.text_secondary'))
    }
    .width('100%')
    .height(54)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentIndex === index ? '#FFFFF1D6' : $r('app.color.surface'))
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          BeansPage()
        }
        .tabBar(this.tabItem('豆子库', 0))

        TabContent() {
          BrewPage()
        }
        .tabBar(this.tabItem('冲煮', 1))

        TabContent() {
          HistoryPage()
        }
        .tabBar(this.tabItem('历史', 2))

        TabContent() {
          StatsPage()
        }
        .tabBar(this.tabItem('统计', 3))

        TabContent() {
          SettingsPage()
        }
        .tabBar(this.tabItem('设置', 4))
      }
      .barMode(BarMode.Fixed)
      .barBackgroundColor($r('app.color.surface'))
      .onChange((index: number) => {
        this.currentIndex = index;
        this.bumpRefresh();
      })
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
