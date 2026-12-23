import common from '@ohos.app.ability.common';
import { DbUtil } from '../db/DbUtil';
import { Settings } from '../service/Settings';
import { TreeView } from '../views/TreeView';
import { PersonView } from '../views/PersonView';
import { KinView } from '../views/KinView';
import { EventView } from '../views/EventView';
import { StatsView } from '../views/StatsView';

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State refreshTick: number = 0;
  @State inited: boolean = false;
  // 与 PersonEdit / PersonDetail / EventEdit 通过 AppStorage 联动：
  // 编辑页保存或删除后写入 clan_refresh，此处监听到变化后自增 refreshTick，
  // 各子视图 @Link refreshTick 上的 @Watch 随之重新加载数据。
  @StorageLink('clan_refresh') @Watch('onClanRefresh') clanRefresh: number = 0;

  aboutToAppear(): void {
    this.init();
  }

  async init(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    try {
      await DbUtil.getInstance().init(context);
      await Settings.init(context);
    } catch (e) {
      console.error(`Index init failed error=${JSON.stringify(e)}`);
    }
    this.inited = true;
  }

  onClanRefresh(): void {
    this.refreshTick++;
  }

  @Builder
  tabItem(icon: string, label: string, idx: number) {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(19)
      Text(label)
        .fontSize(11)
        .fontColor(this.tabIndex === idx ? '#8B5A2B' : '#7A828C')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      if (!this.inited) {
        Column() {
          Text('初始化…')
            .fontSize(15)
            .fontColor('#7A828C')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Tabs({ barPosition: BarPosition.Bottom, index: $$this.tabIndex }) {
          TabContent() {
            TreeView({
              refreshTick: $refreshTick,
              tabIndex: $tabIndex,
              active: this.tabIndex
            })
          }
          .tabBar(this.tabItem('🌳', '世系', 0))

          TabContent() {
            PersonView({
              refreshTick: $refreshTick,
              active: this.tabIndex
            })
          }
          .tabBar(this.tabItem('👥', '成员', 1))

          TabContent() {
            KinView({
              refreshTick: $refreshTick,
              active: this.tabIndex
            })
          }
          .tabBar(this.tabItem('🔗', '称谓', 2))

          TabContent() {
            EventView({
              refreshTick: $refreshTick,
              active: this.tabIndex
            })
          }
          .tabBar(this.tabItem('📜', '大事记', 3))

          TabContent() {
            StatsView({
              refreshTick: $refreshTick,
              active: this.tabIndex
            })
          }
          .tabBar(this.tabItem('📊', '统计', 4))
        }
        .width('100%')
        .height('100%')
        .barHeight(56)
        .backgroundColor('#F5F1EA')
        .onChange((v: number) => {
          this.tabIndex = v;
          this.refreshTick++;
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F1EA')
  }
}
