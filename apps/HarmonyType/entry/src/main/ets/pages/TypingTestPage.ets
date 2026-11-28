import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import { Database } from '../model/Database';
import { MODE_EN, MODE_ZH, NewTestRecord, formatDuration } from '../model/TestRecord';
import { StatsService } from '../service/StatsService';
import { GoalService } from '../service/GoalService';
import { TestEngine, TestResult } from '../service/TestEngine';
import { buildEnglishText, levelTitle } from '../data/EnglishWords';
import { buildChineseText, ChineseText } from '../data/ChineseSentences';
import { TypingArea } from '../components/TypingArea';
import { VirtualKeyboard, KeyDef, fingerForKey } from '../components/VirtualKeyboard';
import { ResultCard } from '../components/ResultCard';
import { KeyFingerGuide } from '../components/KeyFingerGuide';

const EMPTY_RESULT: TestResult = {
  wpm: 0,
  kpm: 0,
  accuracy: 0,
  durationMs: 0,
  charTotal: 0,
  charCorrect: 0,
  typedCount: 0,
  wrongKeys: 0
};

@Entry
@Component
struct TypingTestPage {
  @State phase: string = 'setup';
  @State mode: string = MODE_EN;
  @State difficulty: number = 1;
  @State limitSec: number = 60;
  @State tolerant: boolean = false;
  @State targetText: string = '';
  @State pinyin: string[] = [];
  @State charStates: number[] = [];
  @State typedIndex: number = 0;
  @State inputText: string = '';
  @State elapsedMs: number = 0;
  @State liveWpm: number = 0;
  @State liveAccuracy: number = 100;
  @State currentKey: string = '';
  @State previewText: string = '';
  @State finishedResult: TestResult = EMPTY_RESULT;

  private engine: TestEngine = new TestEngine();
  private timerId: number = -1;
  private saved: boolean = false;

  aboutToAppear(): void {
    this.buildPreview();
  }

  aboutToDisappear(): void {
    this.stopTimer();
  }

  private context(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private buildPreview(): void {
    if (this.mode === MODE_ZH) {
      const zh: ChineseText = buildChineseText(this.difficulty);
      this.previewText = zh.text;
    } else {
      this.previewText = buildEnglishText(this.difficulty, 24);
    }
  }

  private sentenceHint(): string {
    if (this.difficulty <= 2) {
      return '1 句短句 · 拼音对照输入';
    }
    if (this.difficulty <= 4) {
      return '2 句短句 · 拼音对照输入';
    }
    return '3 句短句 · 拼音对照输入';
  }

  private startTest(): void {
    this.saved = false;
    if (this.mode === MODE_ZH) {
      const zh: ChineseText = buildChineseText(this.difficulty);
      this.targetText = zh.text;
      this.pinyin = zh.pinyin;
    } else {
      this.targetText = buildEnglishText(this.difficulty, 28);
      this.pinyin = [];
    }
    this.engine.reset(this.targetText, this.tolerant, this.limitSec * 1000);
    this.engine.start();
    this.charStates = this.engine.getStates();
    this.typedIndex = 0;
    this.inputText = '';
    this.elapsedMs = 0;
    this.liveWpm = 0;
    this.liveAccuracy = 100;
    this.currentKey = this.engine.getCurrentChar();
    this.phase = 'running';
    this.startTimer();
  }

  private startTimer(): void {
    this.stopTimer();
    this.timerId = setInterval(() => {
      this.tick();
    }, 200);
  }

  private stopTimer(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private tick(): void {
    if (this.phase !== 'running') {
      return;
    }
    const snapshot: TestResult = this.engine.snapshot();
    this.elapsedMs = snapshot.durationMs;
    this.liveWpm = snapshot.wpm;
    this.liveAccuracy = snapshot.accuracy;
    const limit: number = this.engine.getLimitMs();
    if (limit > 0 && snapshot.durationMs >= limit) {
      this.engine.finish();
      this.completeTest();
    }
  }

  private refreshLive(): void {
    const snapshot: TestResult = this.engine.snapshot();
    this.elapsedMs = snapshot.durationMs;
    this.liveWpm = snapshot.wpm;
    this.liveAccuracy = snapshot.accuracy;
  }

  private isChineseComposition(value: string): boolean {
    const expected: string = this.engine.getCurrentChar();
    if (expected.length === 0 || expected.charCodeAt(0) < 128) {
      return false;
    }
    const start: number = Math.min(this.typedIndex, value.length);
    let hasAscii: boolean = false;
    let hasCjk: boolean = false;
    for (let i = start; i < value.length; i++) {
      const code: number = value.charCodeAt(i);
      if (code < 128) {
        hasAscii = true;
      } else {
        hasCjk = true;
      }
    }
    return hasAscii && !hasCjk;
  }

  private normalizeChineseInput(value: string): string {
    const expected: string = this.engine.getCurrentChar();
    if (expected.length === 0 || expected.charCodeAt(0) < 128) {
      return value;
    }
    const prefixEnd: number = Math.min(this.typedIndex, value.length);
    let firstCjk: number = -1;
    for (let i = prefixEnd; i < value.length; i++) {
      if (value.charCodeAt(i) >= 128) {
        firstCjk = i;
        break;
      }
    }
    if (firstCjk < 0) {
      return value;
    }
    let committed: string = value.substring(0, prefixEnd);
    for (let i = firstCjk; i < value.length; i++) {
      if (value.charCodeAt(i) >= 128) {
        committed += value.charAt(i);
      }
    }
    return committed;
  }

  private processInput(value: string): void {
    if (this.phase !== 'running') {
      return;
    }
    let next: string = value;
    if (this.mode === MODE_ZH) {
      next = this.normalizeChineseInput(value);
      if (this.isChineseComposition(next)) {
        this.inputText = next;
        return;
      }
    }
    const result = this.engine.handleInput(next);
    this.inputText = result.acceptedText;
    this.charStates = this.engine.getStates();
    this.typedIndex = this.engine.getTypedIndex();
    this.currentKey = this.engine.getCurrentChar();
    this.refreshLive();
    if (result.finished) {
      this.completeTest();
    }
  }

  private handleVirtualTap(item: KeyDef): void {
    if (this.phase !== 'running' || this.mode === MODE_ZH) {
      return;
    }
    if (item.kind === 'space') {
      this.processInput(this.inputText + ' ');
      return;
    }
    if (item.kind === 'back') {
      const next: string = this.inputText.length > 0
        ? this.inputText.substring(0, this.inputText.length - 1)
        : '';
      this.processInput(next);
      return;
    }
    if (item.kind === 'char') {
      let ch: string = item.label;
      const expected: string = this.engine.getCurrentChar();
      if (expected.length > 0 && expected.toLowerCase() === ch.toLowerCase() && expected !== ch) {
        ch = expected;
      }
      this.processInput(this.inputText + ch);
    }
  }

  private finishEarly(): void {
    if (this.phase !== 'running') {
      return;
    }
    this.engine.finish();
    this.completeTest();
  }

  private completeTest(): void {
    if (this.saved) {
      return;
    }
    this.saved = true;
    this.stopTimer();
    this.engine.finish();
    const result: TestResult = this.engine.snapshot();
    this.finishedResult = result;
    this.charStates = this.engine.getStates();
    this.typedIndex = this.engine.getTypedIndex();
    this.currentKey = '';
    this.phase = 'finished';
    this.persistResult(result);
  }

  private async persistResult(result: TestResult): Promise<void> {
    try {
      const context: common.UIAbilityContext = this.context();
      const db: Database = Database.getInstance();
      await db.init(context);
      const record: NewTestRecord = {
        ts: Date.now(),
        mode: this.mode,
        difficulty: this.difficulty,
        wpm: result.wpm,
        kpm: result.kpm,
        accuracy: result.accuracy,
        durationMs: result.durationMs,
        charTotal: result.charTotal,
        charCorrect: result.charCorrect
      };
      await db.insertTestRecord(record);
      await StatsService.applyKeyStats(this.engine.getKeyDeltas());
      const streak: number = await GoalService.markPractice(context);
      AppStorage.setOrCreate('streakDays', streak);
    } catch (err) {
      console.error(`Persist test result failed: ${JSON.stringify(err)}`);
    }
  }

  private timeText(): string {
    if (this.limitSec > 0) {
      const remainMs: number = Math.max(0, this.limitSec * 1000 - this.elapsedMs);
      return `${Math.ceil(remainMs / 1000)}s`;
    }
    return formatDuration(this.elapsedMs);
  }

  private currentFinger(): number {
    return fingerForKey(this.currentKey);
  }

  @Builder
  chip(label: string, selected: boolean, onTap: () => void) {
    Text(label)
      .fontSize(13)
      .fontWeight(selected ? FontWeight.Medium : FontWeight.Normal)
      .fontColor(selected ? '#FFFFFF' : '#475569')
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .backgroundColor(selected ? '#6366F1' : '#F1F5F9')
      .borderRadius(18)
      .margin({ right: 8, bottom: 8 })
      .onClick(onTap)
  }

  @Builder
  sectionTitle(text: string) {
    Text(text)
      .fontSize(13)
      .fontWeight(FontWeight.Medium)
      .fontColor('#475569')
      .width('100%')
      .margin({ top: 10, bottom: 8 })
  }

  @Builder
  liveStat(label: string, value: string, color: string) {
    Column() {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(11)
        .fontColor('#94A3B8')
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  setupView() {
    Column() {
      Column() {
        this.sectionTitle('输入模式')
        Row() {
          this.chip('英文', this.mode === MODE_EN, () => {
            this.mode = MODE_EN;
            this.buildPreview();
          })
          this.chip('中文', this.mode === MODE_ZH, () => {
            this.mode = MODE_ZH;
            this.buildPreview();
          })
        }
        .width('100%')

        this.sectionTitle('难度等级')
        Row() {
          ForEach([1, 2, 3, 4, 5], (level: number) => {
            this.chip(`${level}`, this.difficulty === level, () => {
              this.difficulty = level;
              this.buildPreview();
            })
          }, (level: number) => `level-${level}`)
        }
        .width('100%')

        Text(this.mode === MODE_ZH ? this.sentenceHint() : levelTitle(this.difficulty))
          .fontSize(11)
          .fontColor('#94A3B8')
          .width('100%')
          .margin({ bottom: 6 })

        this.sectionTitle('时限')
        Row() {
          this.chip('60 秒', this.limitSec === 60, () => {
            this.limitSec = 60;
          })
          this.chip('120 秒', this.limitSec === 120, () => {
            this.limitSec = 120;
          })
          this.chip('不限时', this.limitSec === 0, () => {
            this.limitSec = 0;
          })
        }
        .width('100%')

        Row() {
          Column() {
            Text('宽容模式')
              .fontSize(14)
              .fontColor('#334155')
            Text('打错字符也能继续前进，适合新手')
              .fontSize(11)
              .fontColor('#94A3B8')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.tolerant })
            .selectedColor('#6366F1')
            .onChange((isOn: boolean) => {
              this.tolerant = isOn;
            })
        }
        .width('100%')
        .margin({ top: 10 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)

      Column() {
        Text('练习内容预览')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#475569')
          .width('100%')
        Text(this.previewText)
          .fontSize(16)
          .fontColor('#334155')
          .lineHeight(26)
          .maxLines(5)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 8 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .margin({ top: 12 })

      Button('开始测试')
        .width('100%')
        .height(50)
        .fontSize(17)
        .fontColor('#FFFFFF')
        .backgroundColor('#6366F1')
        .borderRadius(25)
        .margin({ top: 18 })
        .onClick(() => {
          this.startTest();
        })
    }
    .width('100%')
    .padding({ bottom: 24 })
  }

  @Builder
  runningView() {
    Column() {
      Row() {
        this.liveStat('剩余时间', this.timeText(), '#0F172A')
        this.liveStat('实时 WPM', this.liveWpm.toFixed(1), '#6366F1')
        this.liveStat('准确率', `${this.liveAccuracy.toFixed(1)}%`, '#10B981')
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)

      Text(`进度 ${this.typedIndex} / ${this.targetText.length}`)
        .fontSize(11)
        .fontColor('#94A3B8')
        .width('100%')
        .margin({ top: 10, bottom: 6 })

      TypingArea({
        text: this.targetText,
        states: this.charStates,
        pinyin: this.pinyin,
        typedIndex: this.typedIndex,
        showPinyin: this.mode === MODE_ZH,
        fontSize: this.mode === MODE_ZH ? 30 : 26
      })

      TextInput({
        text: this.inputText,
        placeholder: this.mode === MODE_ZH ? '在此使用系统拼音输入法输入' : '在此输入，或点击下方虚拟键盘'
      })
        .id('typingInput')
        .width('100%')
        .height(46)
        .fontSize(15)
        .fontColor('#0F172A')
        .placeholderColor('#94A3B8')
        .caretColor('#6366F1')
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .padding({ left: 12, right: 12 })
        .margin({ top: 10 })
        .defaultFocus(true)
        .onChange((value: string) => {
          this.processInput(value);
        })

      Text(this.mode === MODE_ZH
        ? '中文模式请使用系统拼音输入法，对照上方拼音逐字输入'
        : '支持外接键盘 / 系统输入法，也支持点击虚拟键盘练习')
        .fontSize(11)
        .fontColor('#94A3B8')
        .width('100%')
        .margin({ top: 6, bottom: 10 })

      if (this.mode === MODE_EN) {
        VirtualKeyboard({
          currentKey: this.currentKey,
          onKeyTap: (item: KeyDef) => {
            this.handleVirtualTap(item);
          }
        })

        KeyFingerGuide({ activeFinger: this.currentFinger() })
          .margin({ top: 10 })
      } else {
        Column() {
          Text('拼音输入提示')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#475569')
          Text('输入法请切换至中文（拼音），按上方拼音输入对应汉字，输入正确会自动进入下一个字。')
            .fontSize(11)
            .fontColor('#94A3B8')
            .lineHeight(18)
            .margin({ top: 4 })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
      }

      Button('提前结束')
        .width('100%')
        .height(44)
        .fontSize(15)
        .fontColor('#DC2626')
        .backgroundColor('#FEE2E2')
        .borderRadius(22)
        .margin({ top: 14, bottom: 24 })
        .onClick(() => {
          this.finishEarly();
        })
    }
    .width('100%')
    .padding({ bottom: 24 })
  }

  @Builder
  finishedView() {
    Column() {
      ResultCard({
        result: this.finishedResult,
        title: this.mode === MODE_ZH ? '中文测试完成' : '英文测试完成',
        onRestart: () => {
          this.saved = false;
          this.phase = 'setup';
          this.buildPreview();
        },
        onHome: () => {
          router.back();
        }
      })
    }
    .width('100%')
    .padding({ top: 10, bottom: 24 })
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(30)
          .fontColor('#0F172A')
          .width(40)
          .onClick(() => {
            router.back();
          })
        Text('打字测试')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0F172A')
        Blank()
        if (this.phase === 'running') {
          Text(this.mode === MODE_ZH ? '中文' : '英文')
            .fontSize(12)
            .fontColor('#6366F1')
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .backgroundColor('#EEF2FF')
            .borderRadius(12)
        }
      }
      .width('100%')
      .height(52)
      .padding({ left: 12, right: 16 })
      .backgroundColor('#F5F7FB')

      Scroll() {
        Column() {
          if (this.phase === 'setup') {
            this.setupView()
          } else if (this.phase === 'running') {
            this.runningView()
          } else {
            this.finishedView()
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FB')
  }
}
