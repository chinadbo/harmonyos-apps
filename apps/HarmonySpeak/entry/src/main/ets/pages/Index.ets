import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { AppStore } from '../store/AppStore';
import { Script } from '../model/ScriptModel';
import { Practice, practiceCpm } from '../model/PracticeModel';
import { FormatUtils } from '../core/FormatUtils';
import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { ScriptCard } from '../components/ScriptCard';
import { PracticeItem } from '../components/PracticeItem';
import { EmptyState } from '../components/EmptyState';
import { TargetProgress } from '../components/TargetProgress';

interface ScriptRouteParam {
  scriptId: string;
}

interface PracticeRouteParam {
  practiceId: string;
}

const TODAY_TARGET_MS: number = 10 * 60 * 1000;

@Entry
@Component
struct Index {
  @StorageProp('scripts') scripts: Script[] = [];
  @StorageProp('practices') @Watch('onPracticesChanged') practices: Practice[] = [];

  @State tabIndex: number = 0;
  @State loaded: boolean = false;
  @State totalDuration: number = 0;
  @State totalCount: number = 0;
  @State todayDuration: number = 0;
  @State weekCount: number = 0;
  @State avgCpm: number = 0;

  private tabsController: TabsController = new TabsController();

  aboutToAppear(): void {
    this.refreshStats();
    this.initStore();
  }

  private async initStore(): Promise<void> {
    const ok: boolean = await AppStore.getInstance().init(getContext(this));
    this.loaded = true;
    this.refreshStats();
    if (!ok) {
      promptAction.showToast({ message: '本地数据加载失败，已使用空数据' });
    }
  }

  private onPracticesChanged(): void {
    this.refreshStats();
  }

  private refreshStats(): void {
    const todayKey: string = FormatUtils.dayKey(Date.now());
    const weekStart: number = FormatUtils.startOfWeek();
    let duration: number = 0;
    let count: number = 0;
    let today: number = 0;
    let week: number = 0;
    let cpmSum: number = 0;
    let cpmCount: number = 0;
    for (let i = 0; i < this.practices.length; i++) {
      const p: Practice = this.practices[i];
      duration += p.durationMs;
      count++;
      if (FormatUtils.dayKey(p.startedAt) === todayKey) {
        today += p.durationMs;
      }
      if (p.startedAt >= weekStart) {
        week++;
      }
      const cpm: number = practiceCpm(p);
      if (cpm > 0) {
        cpmSum += cpm;
        cpmCount++;
      }
    }
    this.totalDuration = duration;
    this.totalCount = count;
    this.todayDuration = today;
    this.weekCount = week;
    this.avgCpm = cpmCount > 0 ? Math.round(cpmSum / cpmCount) : 0;
  }

  private scriptTitle(scriptId: string): string {
    for (let i = 0; i < this.scripts.length; i++) {
      if (this.scripts[i].id === scriptId) {
        return this.scripts[i].title.length > 0 ? this.scripts[i].title : '未命名稿件';
      }
    }
    return '未知稿件';
  }

  private newScript(): void {
    router.pushUrl({ url: 'pages/ScriptEdit' });
  }

  private openScript(script: Script): void {
    const params: ScriptRouteParam = { scriptId: script.id };
    router.pushUrl({ url: 'pages/Teleprompter', params: params });
  }

  private editScript(script: Script): void {
    const params: ScriptRouteParam = { scriptId: script.id };
    router.pushUrl({ url: 'pages/ScriptEdit', params: params });
  }

  private openPractice(practice: Practice): void {
    const params: PracticeRouteParam = { practiceId: practice.id };
    router.pushUrl({ url: 'pages/PracticeDetail', params: params });
  }

  private openStats(): void {
    router.pushUrl({ url: 'pages/StatsPage' });
  }

  private switchTab(index: number): void {
    this.tabIndex = index;
    this.tabsController.changeIndex(index);
  }

  // ------------------------- 页面结构 -------------------------

  build() {
    Column() {
      Row({ space: 12 }) {
        Column({ space: 3 }) {
          Text('HarmonySpeak')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('开口之前，先练三遍')
            .fontSize(12)
            .fontColor($r('app.color.text_tertiary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (this.tabIndex === 0) {
          Row({ space: 4 }) {
            Text('＋')
              .fontSize(15)
              .fontColor('#0F1117')
            Text('新建')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#0F1117')
          }
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .backgroundColor($r('app.color.accent'))
          .borderRadius(18)
          .onClick(() => {
            this.newScript();
          })
        }
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18, bottom: 10 })
      .alignItems(VerticalAlign.Center)

      Tabs({ barPosition: BarPosition.Start, index: this.tabIndex, controller: this.tabsController }) {
        TabContent() {
          this.scriptTab()
        }
        .tabBar(this.tabBarBuilder('稿件库', 0))

        TabContent() {
          this.practiceTab()
        }
        .tabBar(this.tabBarBuilder('练习记录', 1))

        TabContent() {
          this.statsTab()
        }
        .tabBar(this.tabBarBuilder('统计', 2))
      }
      .barMode(BarMode.Fixed)
      .barHeight(48)
      .animationDuration(200)
      .onChange((index: number) => {
        this.tabIndex = index;
      })
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }

  @Builder
  tabBarBuilder(title: string, index: number) {
    Column({ space: 5 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(this.tabIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.tabIndex === index
          ? $r('app.color.accent')
          : $r('app.color.text_secondary'))
      Row() {
      }
      .width(this.tabIndex === index ? 16 : 4)
      .height(2)
      .borderRadius(1)
      .backgroundColor(this.tabIndex === index
        ? $r('app.color.accent')
        : Color.Transparent)
    }
    .width('100%')
    .height(44)
    .justifyContent(FlexAlign.Center)
  }

  // ------------------------- 稿件库 -------------------------

  @Builder
  loadingView() {
    Column({ space: 10 }) {
      LoadingProgress()
        .width(26)
        .height(26)
        .color($r('app.color.accent'))
      Text('正在载入本地数据…')
        .fontSize(12)
        .fontColor($r('app.color.text_tertiary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  scriptTab() {
    if (!this.loaded) {
      this.loadingView()
    } else if (this.scripts.length === 0) {
      Column() {
        EmptyState({
          title: '还没有稿件',
          message: '粘贴一段演讲稿或口播文案，自动分句后就能开始提词练习。',
          actionLabel: '新建稿件',
          onAction: () => {
            this.newScript();
          }
        })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    } else {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Text(`${this.scripts.length} 篇稿件`)
              .fontSize(12)
              .fontColor($r('app.color.text_tertiary'))
            Blank()
            Text('点击卡片开始提词')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')

          ForEach(this.scripts, (script: Script) => {
            ScriptCard({
              script: script,
              onOpen: () => {
                this.openScript(script);
              },
              onEdit: () => {
                this.editScript(script);
              }
            })
          }, (script: Script) => `${script.id}_${script.updatedAt}`)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 28 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
    }
  }

  // ------------------------- 练习记录 -------------------------

  @Builder
  practiceTab() {
    if (!this.loaded) {
      this.loadingView()
    } else if (this.practices.length === 0) {
      Column() {
        EmptyState({
          title: '还没有练习记录',
          message: '在提词器中开启录音，结束时会自动保存本场练习的时长、语速与音频。',
          actionLabel: '去稿件库',
          onAction: () => {
            this.switchTab(0);
          }
        })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    } else {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Text(`共 ${this.practices.length} 次练习`)
              .fontSize(12)
              .fontColor($r('app.color.text_tertiary'))
            Blank()
            Text(`本周 ${this.weekCount} 次`)
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')

          ForEach(this.practices, (practice: Practice) => {
            PracticeItem({
              practice: practice,
              scriptTitle: this.scriptTitle(practice.scriptId),
              onTap: () => {
                this.openPractice(practice);
              }
            })
          }, (practice: Practice) => `${practice.id}_${practice.note}`)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 28 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
    }
  }

  // ------------------------- 统计概览 -------------------------

  @Builder
  statTile(label: string, value: string) {
    Column({ space: 6 }) {
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
      Text(label)
        .fontSize(11)
        .fontColor($r('app.color.text_tertiary'))
    }
    .layoutWeight(1)
    .padding(14)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(14)
    .border({ width: 1, color: $r('app.color.border_subtle') })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  statsTab() {
    Scroll() {
      Column({ space: 14 }) {
        Row({ space: 10 }) {
          this.statTile('累计练习', FormatUtils.formatDurationCn(this.totalDuration))
          this.statTile('练习次数', `${this.totalCount} 次`)
        }
        .width('100%')

        Row({ space: 10 }) {
          this.statTile('平均语速', this.avgCpm > 0 ? `${this.avgCpm} 字/分` : '--')
          this.statTile('本周练习', `${this.weekCount} 次`)
        }
        .width('100%')

        Column({ space: 12 }) {
          Row() {
            Text('今日练习')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Blank()
            Text('目标 10 分钟')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')

          TargetProgress({
            currentMs: this.todayDuration,
            targetMs: TODAY_TARGET_MS,
            labelText: '今日累计'
          })
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(16)
        .border({ width: 1, color: $r('app.color.border_subtle') })

        Row({ space: 10 }) {
          Column({ space: 4 }) {
            Text('近 30 天趋势')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Text('每日练习时长 / 次数 / 语速分布')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('查看 ›')
            .fontSize(13)
            .fontColor($r('app.color.accent'))
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(16)
        .border({ width: 1, color: $r('app.color.border_subtle') })
        .onClick(() => {
          this.openStats();
        })

        if (this.practices.length > 0) {
          Column({ space: 10 }) {
            Row() {
              Text('最近练习')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Blank()
              Text(`${this.practices.length} 条记录`)
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')

            ForEach(this.practices.slice(0, 3), (practice: Practice) => {
              PracticeItem({
                practice: practice,
                scriptTitle: this.scriptTitle(practice.scriptId),
                onTap: () => {
                  this.openPractice(practice);
                }
              })
            }, (practice: Practice) => `${practice.id}_${practice.note}`)
          }
          .width('100%')
        }

        Text(this.avgCpm > 0 ? SpeedAnalyzer.formatSpeed(this.avgCpm) : '完成第一次练习后，这里会出现你的平均语速')
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ top: 4, bottom: 8 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
