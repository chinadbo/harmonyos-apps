import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import { Database, LessonProgress } from '../model/Database';
import { MODE_EN, NewTestRecord, formatDuration } from '../model/TestRecord';
import { StatsService } from '../service/StatsService';
import { GoalService } from '../service/GoalService';
import { TestEngine, TestResult } from '../service/TestEngine';
import { TypingArea } from '../components/TypingArea';
import { VirtualKeyboard, KeyDef, fingerForKey } from '../components/VirtualKeyboard';
import { ResultCard } from '../components/ResultCard';
import { KeyFingerGuide } from '../components/KeyFingerGuide';

interface LessonDef {
  id: number;
  title: string;
  desc: string;
  keys: string[];
  level: number;
}

const LESSONS: LessonDef[] = [
  {
    id: 1,
    title: '第 1 课 · 基准键位',
    desc: '双手回归基准行，感受 a s d f 与 j k l ; 的定位',
    keys: ['a', 's', 'd', 'f', 'j', 'k', 'l', ';'],
    level: 1
  },
  {
    id: 2,
    title: '第 2 课 · 上排键位',
    desc: '从基准行向上伸展，练习 q w e r t y u i o p',
    keys: ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
    level: 2
  },
  {
    id: 3,
    title: '第 3 课 · 下排键位',
    desc: '向下弯曲手指，练习 z x c v b n m',
    keys: ['z', 'x', 'c', 'v', 'b', 'n', 'm'],
    level: 2
  },
  {
    id: 4,
    title: '第 4 课 · 数字排',
    desc: '练习数字 1 到 0，记住每个数字对应的手指',
    keys: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
    level: 3
  },
  {
    id: 5,
    title: '第 5 课 · 标点符号',
    desc: '练习常用标点 - = [ ] \\ ; \' , . /',
    keys: ['-', '=', '[', ']', '\\', ';', '\'', ',', '.', '/'],
    level: 4
  },
  {
    id: 6,
    title: '第 6 课 · 字母综合',
    desc: '三排字母混合练习，巩固盲打肌肉记忆',
    keys: ['a', 's', 'd', 'f', 'j', 'k', 'l', 'e', 'r', 'u', 'i', 't', 'y', 'z', 'x', 'c', 'v', 'b', 'n', 'm'],
    level: 4
  },
  {
    id: 7,
    title: '第 7 课 · 数字与符号',
    desc: '数字键与符号键交替练习，提升上排准确率',
    keys: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '=', '[', ']', ';', ',', '.', '/'],
    level: 5
  },
  {
    id: 8,
    title: '第 8 课 · 全键位挑战',
    desc: '综合全部键位进行连续输入，检验训练成果',
    keys: ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', 'z', 'x', 'c', 'v', 'b', 'n', 'm', '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', ';', ',', '.', '/'],
    level: 5
  }
];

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

function buildLessonText(lesson: LessonDef): string {
  const groups: string[] = [];
  for (let g = 0; g < 8; g++) {
    let group: string = '';
    for (let i = 0; i < 5; i++) {
      const index: number = Math.floor(Math.random() * lesson.keys.length);
      group += lesson.keys[index];
    }
    groups.push(group);
  }
  return groups.join(' ');
}

@Entry
@Component
struct LessonPage {
  @State phase: string = 'list';
  @State progressList: LessonProgress[] = [];
  @State selectedId: number = 1;
  @State targetText: string = '';
  @State charStates: number[] = [];
  @State typedIndex: number = 0;
  @State inputText: string = '';
  @State elapsedMs: number = 0;
  @State liveWpm: number = 0;
  @State liveAccuracy: number = 100;
  @State currentKey: string = '';
  @State finishedResult: TestResult = EMPTY_RESULT;
  @State finishedLessonId: number = 0;

  private engine: TestEngine = new TestEngine();
  private timerId: number = -1;
  private saved: boolean = false;

  aboutToAppear(): void {
    this.loadProgress();
  }

  aboutToDisappear(): void {
    this.stopTimer();
  }

  private context(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private async loadProgress(): Promise<void> {
    try {
      const context: common.UIAbilityContext = this.context();
      const db: Database = Database.getInstance();
      await db.init(context);
      this.progressList = await db.queryLessonProgress();
    } catch (err) {
      console.error(`Load lesson progress failed: ${JSON.stringify(err)}`);
    }
  }

  private progressFor(id: number): LessonProgress | undefined {
    for (let i = 0; i < this.progressList.length; i++) {
      if (this.progressList[i].lessonId === id) {
        return this.progressList[i];
      }
    }
    return undefined;
  }

  private selectedLesson(): LessonDef {
    for (let i = 0; i < LESSONS.length; i++) {
      if (LESSONS[i].id === this.selectedId) {
        return LESSONS[i];
      }
    }
    return LESSONS[0];
  }

  private hasProgress(id: number): boolean {
    return this.progressFor(id) !== undefined;
  }

  private bestWpmOf(id: number): number {
    const progress: LessonProgress | undefined = this.progressFor(id);
    return progress !== undefined ? progress.bestWpm : 0;
  }

  private startLesson(lesson: LessonDef): void {
    this.saved = false;
    this.selectedId = lesson.id;
    this.targetText = buildLessonText(lesson);
    this.engine.reset(this.targetText, true, 0);
    this.engine.start();
    this.charStates = this.engine.getStates();
    this.typedIndex = 0;
    this.inputText = '';
    this.elapsedMs = 0;
    this.liveWpm = 0;
    this.liveAccuracy = 100;
    this.currentKey = this.engine.getCurrentChar();
    this.phase = 'practice';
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
    if (this.phase !== 'practice') {
      return;
    }
    const snapshot: TestResult = this.engine.snapshot();
    this.elapsedMs = snapshot.durationMs;
    this.liveWpm = snapshot.wpm;
    this.liveAccuracy = snapshot.accuracy;
  }

  private processInput(value: string): void {
    if (this.phase !== 'practice') {
      return;
    }
    const result = this.engine.handleInput(value);
    this.inputText = result.acceptedText;
    this.charStates = this.engine.getStates();
    this.typedIndex = this.engine.getTypedIndex();
    this.currentKey = this.engine.getCurrentChar();
    const snapshot: TestResult = this.engine.snapshot();
    this.elapsedMs = snapshot.durationMs;
    this.liveWpm = snapshot.wpm;
    this.liveAccuracy = snapshot.accuracy;
    if (result.finished) {
      this.completeLesson();
    }
  }

  private handleVirtualTap(item: KeyDef): void {
    if (this.phase !== 'practice') {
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

  private finishLesson(): void {
    if (this.phase !== 'practice') {
      return;
    }
    this.engine.finish();
    this.completeLesson();
  }

  private completeLesson(): void {
    if (this.saved) {
      return;
    }
    this.saved = true;
    this.stopTimer();
    this.engine.finish();
    const result: TestResult = this.engine.snapshot();
    this.finishedResult = result;
    this.finishedLessonId = this.selectedId;
    this.phase = 'finished';
    this.persistLesson(this.selectedLesson(), result);
  }

  private async persistLesson(lesson: LessonDef, result: TestResult): Promise<void> {
    try {
      const context: common.UIAbilityContext = this.context();
      const db: Database = Database.getInstance();
      await db.init(context);
      const record: NewTestRecord = {
        ts: Date.now(),
        mode: MODE_EN,
        difficulty: lesson.level,
        wpm: result.wpm,
        kpm: result.kpm,
        accuracy: result.accuracy,
        durationMs: result.durationMs,
        charTotal: result.charTotal,
        charCorrect: result.charCorrect
      };
      await db.insertTestRecord(record);
      await StatsService.applyKeyStats(this.engine.getKeyDeltas());
      const existing: LessonProgress | undefined = this.progressFor(lesson.id);
      const bestWpm: number = existing !== undefined ? Math.max(existing.bestWpm, result.wpm) : result.wpm;
      const bestAccuracy: number = existing !== undefined
        ? Math.max(existing.bestAccuracy, result.accuracy)
        : result.accuracy;
      const progress: LessonProgress = {
        lessonId: lesson.id,
        completed: true,
        bestWpm: bestWpm,
        bestAccuracy: bestAccuracy,
        updatedAt: Date.now()
      };
      await db.upsertLessonProgress(progress);
      await GoalService.markPractice(context);
      this.progressList = await db.queryLessonProgress();
    } catch (err) {
      console.error(`Persist lesson failed: ${JSON.stringify(err)}`);
    }
  }

  private finishLessonById(id: number): LessonDef {
    for (let i = 0; i < LESSONS.length; i++) {
      if (LESSONS[i].id === id) {
        return LESSONS[i];
      }
    }
    return LESSONS[0];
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
  listView() {
    Column() {
      Column() {
        Text('8 节盲打课程')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0F172A')
        Text('从基准键位开始，循序渐进覆盖三排字母、数字与符号。完成课程会记录最佳成绩。')
          .fontSize(12)
          .fontColor('#64748B')
          .lineHeight(20)
          .margin({ top: 6 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#EEF2FF')
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)

      ForEach(LESSONS, (lesson: LessonDef) => {
        Row() {
          Column() {
            Text(lesson.title)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#0F172A')
            Text(lesson.desc)
              .fontSize(11)
              .fontColor('#94A3B8')
              .margin({ top: 4 })
              .maxLines(2)
            Text(`目标键 ${lesson.keys.join(' ')}`)
              .fontSize(10)
              .fontColor('#6366F1')
              .margin({ top: 6 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Column() {
            if (this.hasProgress(lesson.id)) {
              Text(`${this.bestWpmOf(lesson.id).toFixed(1)}`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#10B981')
              Text('最佳 WPM')
                .fontSize(9)
                .fontColor('#94A3B8')
            } else {
              Text('未完成')
                .fontSize(12)
                .fontColor('#94A3B8')
            }
            Text('›')
              .fontSize(20)
              .fontColor('#CBD5E1')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')
        .padding(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .margin({ top: 10 })
        .onClick(() => {
          this.startLesson(lesson);
        })
      }, (lesson: LessonDef) => `lesson-${lesson.id}`)

      KeyFingerGuide({ activeFinger: 0 })
        .margin({ top: 12, bottom: 24 })
    }
    .width('100%')
  }

  @Builder
  practiceView() {
    Column() {
      Row() {
        this.liveStat('用时', formatDuration(this.elapsedMs), '#0F172A')
        this.liveStat('实时 WPM', this.liveWpm.toFixed(1), '#6366F1')
        this.liveStat('准确率', `${this.liveAccuracy.toFixed(1)}%`, '#10B981')
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)

      Text(`${this.selectedLesson().title} · 进度 ${this.typedIndex} / ${this.targetText.length}`)
        .fontSize(11)
        .fontColor('#94A3B8')
        .width('100%')
        .margin({ top: 10, bottom: 6 })

      TypingArea({
        text: this.targetText,
        states: this.charStates,
        typedIndex: this.typedIndex,
        showPinyin: false,
        fontSize: 26
      })

      TextInput({ text: this.inputText, placeholder: '在此输入，或点击下方虚拟键盘' })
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

      VirtualKeyboard({
        currentKey: this.currentKey,
        onKeyTap: (item: KeyDef) => {
          this.handleVirtualTap(item);
        }
      })
        .margin({ top: 10 })

      KeyFingerGuide({ activeFinger: fingerForKey(this.currentKey) })
        .margin({ top: 10 })

      Row() {
        Button('结束练习')
          .layoutWeight(1)
          .height(44)
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor('#6366F1')
          .borderRadius(22)
          .onClick(() => {
            this.finishLesson();
          })
        Button('返回课程')
          .layoutWeight(1)
          .height(44)
          .fontSize(15)
          .fontColor('#475569')
          .backgroundColor('#F1F5F9')
          .borderRadius(22)
          .margin({ left: 12 })
          .onClick(() => {
            this.stopTimer();
            this.phase = 'list';
          })
      }
      .width('100%')
      .margin({ top: 14, bottom: 24 })
    }
    .width('100%')
  }

  @Builder
  finishedView() {
    Column() {
      ResultCard({
        result: this.finishedResult,
        title: '课程完成',
        onRestart: () => {
          this.saved = false;
          this.startLesson(this.finishLessonById(this.finishedLessonId));
        },
        onHome: () => {
          this.phase = 'list';
          this.loadProgress();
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
            if (this.phase === 'list') {
              router.back();
            } else {
              this.stopTimer();
              this.phase = 'list';
              this.loadProgress();
            }
          })
        Text('键位课程')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0F172A')
        Blank()
      }
      .width('100%')
      .height(52)
      .padding({ left: 12, right: 16 })
      .backgroundColor('#F5F7FB')

      Scroll() {
        Column() {
          if (this.phase === 'list') {
            this.listView()
          } else if (this.phase === 'practice') {
            this.practiceView()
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
