import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Database } from '../model/Database';
import { BrewSession, calcRatio } from '../model/BrewSession';
import { BrewStepPlan } from '../model/BrewStep';
import { FLAVOR_TAG_OPTIONS, stringifyTags, toggleTag } from '../model/Bean';
import { TimerEngine, TimerStatus, TimerSnapshot } from '../service/TimerEngine';
import { Prefs, PREF_KEYS } from '../service/Prefs';
import { ScoreSlider } from '../components/ScoreSlider';
import { mmss } from '../utils/Format';

interface TimerParams {
  beanId: number;
  beanName: string;
  method: string;
  dose: number;
  water: number;
  temp: number;
  grind: string;
  steps: BrewStepPlan[];
}

@Entry
@Component
struct TimerPage {
  private db: Database = Database.getInstance();
  private prefs: Prefs = Prefs.getInstance();
  private engine: TimerEngine | null = null;
  private initialized: boolean = false;
  private exiting: boolean = false;

  @State beanId: number = 0;
  @State beanName: string = '';
  @State method: string = '';
  @State dose: number = 0;
  @State water: number = 0;
  @State temp: number = 0;
  @State grind: string = '';
  @State plan: BrewStepPlan[] = [];

  @State status: TimerStatus = TimerStatus.IDLE;
  @State stepIndex: number = 0;
  @State stepElapsed: number = 0;
  @State stepDuration: number = 0;
  @State totalElapsed: number = 0;
  @State totalDuration: number = 0;
  @State waterThisStep: number = 0;
  @State waterCumulative: number = 0;
  @State waterTotal: number = 0;

  @State showScoring: boolean = false;
  @State scoreAcid: number = 7;
  @State scoreSweet: number = 7;
  @State scoreBitter: number = 5;
  @State scoreBody: number = 6;
  @State scoreAftertaste: number = 7;
  @State tags: string[] = [];
  @State notes: string = '';
  @State saving: boolean = false;

  aboutToAppear(): void {
    if (this.initialized) {
      return;
    }
    this.initialized = true;
    const params = router.getParams() as TimerParams;
    if (!params) {
      router.back();
      return;
    }
    this.beanId = params.beanId;
    this.beanName = params.beanName;
    this.method = params.method;
    this.dose = params.dose;
    this.water = params.water;
    this.temp = params.temp;
    this.grind = params.grind;
    this.plan = params.steps ? params.steps : [];

    const engine: TimerEngine = new TimerEngine(this.plan);
    this.engine = engine;
    engine.setCallbacks((snapshot: TimerSnapshot) => {
      this.onSnapshot(snapshot);
    }, () => {
      this.onEngineFinish();
    });
    this.onSnapshot(engine.currentSnapshot());

    this.prefs.getBool(PREF_KEYS.VIBRATION, true).then((enabled: boolean) => {
      if (this.engine) {
        this.engine.setVibrationEnabled(enabled);
      }
    }).catch(() => {
    });

    engine.start();
  }

  aboutToDisappear(): void {
    if (this.engine) {
      this.engine.dispose();
    }
  }

  onBackPress(): boolean {
    if (!this.exiting && this.status === TimerStatus.RUNNING) {
      this.requestExit();
      return true;
    }
    return false;
  }

  private requestExit(): void {
    if (this.status === TimerStatus.RUNNING) {
      AlertDialog.show({
        title: '中断冲煮',
        message: '当前冲煮正在进行，退出将中断本次冲煮记录。',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '继续冲煮',
          action: () => {
          }
        },
        secondaryButton: {
          value: '确认退出',
          fontColor: '#D9534F',
          action: () => {
            this.exiting = true;
            router.back();
          }
        }
      });
      return;
    }
    this.exiting = true;
    router.back();
  }

  private onSnapshot(snapshot: TimerSnapshot): void {
    this.status = snapshot.status;
    this.stepIndex = snapshot.stepIndex;
    this.stepElapsed = snapshot.stepElapsed;
    this.stepDuration = snapshot.stepDuration;
    this.totalElapsed = snapshot.totalElapsed;
    this.totalDuration = snapshot.totalDuration;
    this.waterThisStep = snapshot.waterThisStep;
    this.waterCumulative = snapshot.waterCumulative;
    this.waterTotal = snapshot.waterTotal;
  }

  private onEngineFinish(): void {
    this.showScoring = true;
    promptAction.showToast({ message: '冲煮完成，来记录风味吧' });
  }

  private remaining(): number {
    const r: number = this.stepDuration - this.stepElapsed;
    return r > 0 ? r : 0;
  }

  private currentLabel(): string {
    if (this.plan.length === 0) {
      return '';
    }
    const idx: number = this.stepIndex < this.plan.length ? this.stepIndex : this.plan.length - 1;
    return this.plan[idx].label;
  }

  private statusLabel(): string {
    if (this.status === TimerStatus.RUNNING) {
      return '暂停';
    }
    if (this.status === TimerStatus.PAUSED) {
      return '继续';
    }
    if (this.status === TimerStatus.FINISHED) {
      return '已完成';
    }
    return '开始';
  }

  private toggleTimer(): void {
    if (this.engine) {
      this.engine.toggle();
    }
  }

  private skipStep(): void {
    if (this.engine) {
      this.engine.skip();
    }
  }

  private resetTimer(): void {
    if (this.engine) {
      this.engine.reset();
    }
    this.showScoring = false;
  }

  private finishEarly(): void {
    if (this.engine) {
      this.engine.pause();
    }
    this.showScoring = true;
  }

  private averageScore(): number {
    return (this.scoreAcid + this.scoreSweet + this.scoreBitter + this.scoreBody + this.scoreAftertaste) / 5;
  }

  private onToggleTag(tag: string): void {
    this.tags = toggleTag(this.tags, tag);
  }

  private async saveRecord(): Promise<void> {
    if (this.saving) {
      return;
    }
    this.saving = true;
    try {
      const session: BrewSession = {
        id: 0,
        beanId: this.beanId,
        method: this.method,
        dose: this.dose,
        water: this.water,
        temp: this.temp,
        grind: this.grind,
        ratio: calcRatio(this.dose, this.water),
        scoreOverall: Math.round(this.averageScore()),
        scoreAcid: this.scoreAcid,
        scoreSweet: this.scoreSweet,
        scoreBitter: this.scoreBitter,
        scoreBody: this.scoreBody,
        scoreAftertaste: this.scoreAftertaste,
        flavorTags: stringifyTags(this.tags),
        notes: this.notes,
        brewDate: Date.now()
      };
      const sessionId: number = await this.db.insertSession(session);
      await this.db.insertSteps(sessionId, this.plan);
      promptAction.showToast({ message: '已保存冲煮记录' });
      router.back();
    } catch (err) {
      promptAction.showToast({ message: '保存失败' });
    }
    this.saving = false;
  }

  @Builder
  headerBar() {
    Row() {
      Text('‹ 退出')
        .fontSize(15)
        .fontColor($r('app.color.text_on_dark'))
        .onClick(() => {
          this.requestExit();
        })
      Column({ space: 2 }) {
        Text(this.beanName.length > 0 ? this.beanName : '冲煮计时')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_on_dark'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.method + ' · ' + this.dose + 'g / ' + this.water + 'g · ' + this.temp + '℃')
          .fontSize(11)
          .fontColor('#FFD9C7B4')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      Text('')
        .width(50)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor($r('app.color.brand_primary'))
  }

  @Builder
  timerView() {
    Column({ space: 16 }) {
      Stack() {
        Progress({
          value: this.totalElapsed,
          total: this.totalDuration > 0 ? this.totalDuration : 1,
          type: ProgressType.Ring
        })
          .width(230)
          .height(230)
          .color($r('app.color.accent'))
          .backgroundColor($r('app.color.surface_alt'))
          .strokeWidth(14)

        Column({ space: 6 }) {
          Text(mmss(this.remaining()))
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
          Text(this.currentLabel())
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('第 ' + (this.stepIndex + 1) + ' / ' + this.plan.length + ' 段')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
      }
      .width('100%')
      .margin({ top: 8 })

      Row({ space: 10 }) {
        Column({ space: 4 }) {
          Text('本段注水')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
          Text(this.waterThisStep > 0 ? (this.waterThisStep + ' g') : '—')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)

        Column({ space: 4 }) {
          Text('累计 / 总量')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
          Text(this.waterCumulative + ' / ' + this.waterTotal + ' g')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)

        Column({ space: 4 }) {
          Text('总进度')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
          Text((this.totalDuration > 0 ? Math.floor((this.totalElapsed / this.totalDuration) * 100) : 0) + '%')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
      }
      .width('100%')

      Row({ space: 10 }) {
        Button(this.statusLabel())
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_deep'))
          .backgroundColor($r('app.color.accent'))
          .height(48)
          .layoutWeight(1)
          .borderRadius(24)
          .enabled(this.status !== TimerStatus.FINISHED)
          .onClick(() => {
            this.toggleTimer();
          })
        Button('下一段')
          .fontSize(15)
          .fontColor($r('app.color.brand_primary'))
          .backgroundColor($r('app.color.surface'))
          .height(48)
          .layoutWeight(1)
          .borderRadius(24)
          .onClick(() => {
            this.skipStep();
          })
        Button('重置')
          .fontSize(15)
          .fontColor($r('app.color.text_secondary'))
          .backgroundColor($r('app.color.surface'))
          .height(48)
          .width(78)
          .borderRadius(24)
          .onClick(() => {
            this.resetTimer();
          })
      }
      .width('100%')

      Column({ space: 8 }) {
        Row() {
          Text('注水步骤')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
            .layoutWeight(1)
          Text('结束并记录')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .onClick(() => {
              this.finishEarly();
            })
        }
        .width('100%')

        ForEach(this.plan, (item: BrewStepPlan, index: number) => {
          Row() {
            Text('' + (index + 1))
              .fontSize(12)
              .fontColor(index === this.stepIndex ? $r('app.color.text_on_dark') : $r('app.color.text_secondary'))
              .width(22)
              .height(22)
              .textAlign(TextAlign.Center)
              .borderRadius(11)
              .backgroundColor(index === this.stepIndex ? $r('app.color.brand_primary') :
                (index < this.stepIndex ? $r('app.color.accent_soft') : $r('app.color.surface_alt')))
            Text(item.label)
              .fontSize(13)
              .fontColor(index === this.stepIndex ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
              .fontWeight(index === this.stepIndex ? FontWeight.Bold : FontWeight.Normal)
              .margin({ left: 10 })
              .layoutWeight(1)
            Text(item.waterAmount > 0 ? (item.waterAmount + 'g') : '—')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .width(56)
              .textAlign(TextAlign.End)
            Text(mmss(item.durationSec))
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .width(56)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .padding(10)
          .borderRadius(10)
          .backgroundColor(index === this.stepIndex ? '#FFFFF1D6' : Color.Transparent)
          .opacity(index < this.stepIndex ? 0.55 : 1)
        }, (item: BrewStepPlan, index: number) => 'timerstep_' + index + '_' + item.label + '_' + item.durationSec)
      }
      .width('100%')
      .padding(14)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 12, bottom: 24 })
  }

  @Builder
  scoringView() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 4 }) {
          Text('冲煮完成')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('为这杯咖啡打个分，记录风味与感受')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        Row() {
          Text('综合评分')
            .fontSize(15)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
          Text(this.averageScore().toFixed(1) + ' / 10')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(14)

        Column({ space: 10 }) {
          ScoreSlider({ label: '酸度', value: $scoreAcid })
          ScoreSlider({ label: '甜感', value: $scoreSweet })
          ScoreSlider({ label: '苦感', value: $scoreBitter })
          ScoreSlider({ label: '醇厚度', value: $scoreBody })
          ScoreSlider({ label: '余韵', value: $scoreAftertaste })
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(14)

        Column({ space: 8 }) {
          Text('风味标签')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(FLAVOR_TAG_OPTIONS, (tag: string) => {
              Text(tag)
                .fontSize(13)
                .fontColor(this.tags.indexOf(tag) >= 0 ? $r('app.color.brand_deep') : $r('app.color.text_secondary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .margin({ right: 8, bottom: 8 })
                .borderRadius(14)
                .backgroundColor(this.tags.indexOf(tag) >= 0 ? $r('app.color.accent') : $r('app.color.surface_alt'))
                .border({ width: 1, color: $r('app.color.divider') })
                .onClick(() => {
                  this.onToggleTag(tag);
                })
            }, (tag: string) => 'scoretag_' + tag)
          }
          .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(14)

        Column({ space: 8 }) {
          Text('冲煮笔记')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
          TextArea({ text: this.notes, placeholder: '口感、香气、下次调整建议…' })
            .fontSize(14)
            .height(96)
            .backgroundColor($r('app.color.surface_alt'))
            .borderRadius(10)
            .onChange((value: string) => {
              this.notes = value;
            })
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(14)

        Button(this.saving ? '保存中…' : '保存冲煮记录')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_deep'))
          .backgroundColor($r('app.color.accent'))
          .width('100%')
          .height(50)
          .borderRadius(25)
          .onClick(() => {
            this.saveRecord();
          })

        Row({ space: 12 }) {
          Button('重新计时')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .backgroundColor($r('app.color.surface'))
            .height(44)
            .layoutWeight(1)
            .onClick(() => {
              this.resetTimer();
            })
          Button('放弃记录')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .backgroundColor($r('app.color.surface'))
            .height(44)
            .layoutWeight(1)
            .onClick(() => {
              router.back();
            })
        }
        .width('100%')

        Blank().height(20)
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 16, bottom: 24 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  build() {
    Column() {
      this.headerBar()

      if (this.showScoring) {
        this.scoringView()
      } else {
        Scroll() {
          this.timerView()
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
