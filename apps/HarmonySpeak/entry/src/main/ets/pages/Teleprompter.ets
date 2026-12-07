import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import abilityAccessCtrl from '@ohos.abilityAccessCtrl';
import type { Permissions } from '@ohos.abilityAccessCtrl';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import { AppStore } from '../store/AppStore';
import { Script, displayTitle } from '../model/ScriptModel';
import { createPractice } from '../model/PracticeModel';
import { ScriptSplitter } from '../core/ScriptSplitter';
import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { FormatUtils } from '../core/FormatUtils';
import { AudioService } from '../service/AudioService';
import {
  SpeakScrollMode,
  TeleprompterController,
  TeleprompterStatus
} from '../service/TeleprompterController';
import { TeleprompterView } from '../components/TeleprompterView';
import {
  FONT_SIZE_MAX,
  FONT_SIZE_MIN,
  SCROLL_SPEED_OPTIONS
} from '../model/Constants';

interface TeleprompterParam {
  scriptId: string;
}

interface PracticeRouteParam {
  practiceId: string;
}

@Entry
@Component
struct Teleprompter {
  @StorageProp('tp_font_size') @Watch('onFontSizeChanged') fontSize: number = 30;
  @StorageProp('tp_speed') @Watch('onSpeedChanged') speed: number = 1.0;
  @StorageProp('tp_auto_scroll') @Watch('onAutoScrollChanged') autoScroll: boolean = true;

  @State scriptTitle: string = '';
  @State sentences: string[] = [];
  @State currentIndex: number = 0;
  @State running: boolean = false;
  @State mode: SpeakScrollMode = SpeakScrollMode.AUTO;
  @State recording: boolean = false;
  @State recordingPaused: boolean = false;
  @State recordElapsed: number = 0;
  @State saving: boolean = false;

  private scriptId: string = '';
  private charCount: number = 0;
  private controller: TeleprompterController = new TeleprompterController();
  private audio: AudioService = AudioService.getInstance();
  private recordTimer: number = -1;
  private recordStartedAt: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  aboutToDisappear(): void {
    this.releaseResources();
  }

  onBackPress(): boolean {
    if (this.recording) {
      this.toast('请先结束本次录音');
      return true;
    }
    return false;
  }

  private async load(): Promise<void> {
    await AppStore.getInstance().init(getContext(this));
    const raw: Object = router.getParams();
    if (raw !== undefined && raw !== null) {
      const params: TeleprompterParam = raw as TeleprompterParam;
      if (params.scriptId !== undefined) {
        this.scriptId = params.scriptId;
      }
    }

    const script: Script | null = AppStore.getInstance().getScriptById(this.scriptId);
    if (script !== null) {
      this.scriptTitle = displayTitle(script);
      this.charCount = SpeedAnalyzer.countChars(script.content);
      this.sentences = ScriptSplitter.split(script.content);
    }

    const store: AppStore = AppStore.getInstance();
    this.mode = store.getAutoScroll() ? SpeakScrollMode.AUTO : SpeakScrollMode.MANUAL;

    this.controller.load(this.sentences, 0);
    this.controller.setSpeed(store.getScrollSpeed());
    this.controller.setMode(this.mode);
    this.controller.setOnIndexChange((index: number) => {
      this.currentIndex = index;
    });
    this.controller.setOnStatusChange((status: TeleprompterStatus) => {
      this.running = status === TeleprompterStatus.RUNNING;
    });
    this.controller.setOnFinish(() => {
      this.running = false;
      this.toast('已到最后一句');
    });
  }

  private async releaseResources(): Promise<void> {
    this.stopRecordTimer();
    this.controller.destroy();
    try {
      await this.audio.release();
    } catch (err) {
      console.error(`[HarmonySpeak] audio release failed: ${JSON.stringify(err)}`);
    }
  }

  // ------------------------- 设置联动 -------------------------

  private onFontSizeChanged(): void {
    // TeleprompterView 通过 @Prop 字号自动重排，无需额外处理
  }

  private onSpeedChanged(): void {
    this.controller.setSpeed(this.speed);
  }

  private onAutoScrollChanged(): void {
    this.mode = this.autoScroll ? SpeakScrollMode.AUTO : SpeakScrollMode.MANUAL;
    this.controller.setMode(this.mode);
  }

  private adjustFontSize(delta: number): void {
    const current: number = AppStore.getInstance().getFontSize();
    const next: number = Math.min(FONT_SIZE_MAX, Math.max(FONT_SIZE_MIN, current + delta));
    AppStore.getInstance().setFontSize(next).catch((err: BusinessError) => {
      console.error(`[HarmonySpeak] setFontSize failed: ${err.message}`);
    });
  }

  private adjustSpeed(direction: number): void {
    const current: number = AppStore.getInstance().getScrollSpeed();
    let nearest: number = 0;
    let best: number = Number.MAX_VALUE;
    for (let i = 0; i < SCROLL_SPEED_OPTIONS.length; i++) {
      const distance: number = Math.abs(SCROLL_SPEED_OPTIONS[i] - current);
      if (distance < best) {
        best = distance;
        nearest = i;
      }
    }
    const nextIndex: number =
      Math.min(SCROLL_SPEED_OPTIONS.length - 1, Math.max(0, nearest + direction));
    AppStore.getInstance().setScrollSpeed(SCROLL_SPEED_OPTIONS[nextIndex]).catch((err: BusinessError) => {
      console.error(`[HarmonySpeak] setSpeed failed: ${err.message}`);
    });
  }

  private speedLabel(): string {
    return this.speed === 1.0 ? '1.0×' : `${this.speed}×`;
  }

  private toggleMode(): void {
    const next: SpeakScrollMode =
      this.mode === SpeakScrollMode.AUTO ? SpeakScrollMode.MANUAL : SpeakScrollMode.AUTO;
    this.mode = next;
    this.controller.setMode(next);
    AppStore.getInstance().setAutoScroll(next === SpeakScrollMode.AUTO).catch((err: BusinessError) => {
      console.error(`[HarmonySpeak] setAutoScroll failed: ${err.message}`);
    });
  }

  // ------------------------- 提词控制 -------------------------

  private togglePlay(): void {
    if (this.sentences.length === 0) {
      return;
    }
    if (this.running) {
      this.controller.pause();
    } else {
      this.controller.start();
    }
  }

  private onSentenceTap(index: number): void {
    this.controller.setIndex(index);
  }

  private leave(): void {
    if (this.recording) {
      this.toast('请先结束本次录音');
      return;
    }
    router.back();
  }

  // ------------------------- 录音 -------------------------

  private async ensureMicPermission(): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const permissions: Permissions[] = ['ohos.permission.MICROPHONE'];
      const result = await atManager.requestPermissionsFromUser(context, permissions);
      return result.authResults.length > 0 && result.authResults[0] === 0;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`[HarmonySpeak] request permission failed: ${e.code} ${e.message}`);
      return false;
    }
  }

  private async startRecording(): Promise<void> {
    if (this.recording || this.saving) {
      return;
    }
    if (this.sentences.length === 0) {
      this.toast('这篇稿件还没有内容');
      return;
    }
    const granted: boolean = await this.ensureMicPermission();
    if (!granted) {
      this.toast('未获得麦克风权限，无法录音');
      return;
    }

    this.recordStartedAt = Date.now();
    try {
      await this.audio.start(getContext(this), `${this.recordStartedAt}`);
      this.recording = true;
      this.recordingPaused = false;
      this.recordElapsed = 0;
      this.startRecordTimer();
      if (this.mode === SpeakScrollMode.AUTO && !this.running) {
        this.controller.start();
      }
    } catch (err) {
      const e = err as Error;
      this.toast(e.message.length > 0 ? e.message : '录音启动失败');
    }
  }

  private startRecordTimer(): void {
    this.stopRecordTimer();
    this.recordTimer = setInterval(() => {
      this.recordElapsed = this.audio.getElapsedMs();
    }, 500) as number;
  }

  private stopRecordTimer(): void {
    if (this.recordTimer !== -1) {
      clearInterval(this.recordTimer);
      this.recordTimer = -1;
    }
  }

  private async toggleRecordPause(): Promise<void> {
    if (!this.recording) {
      return;
    }
    if (this.recordingPaused) {
      await this.audio.resume();
      this.recordingPaused = false;
      if (this.mode === SpeakScrollMode.AUTO && !this.running) {
        this.controller.resume();
      }
    } else {
      await this.audio.pause();
      this.recordingPaused = true;
      this.controller.pause();
    }
  }

  private async stopRecording(): Promise<void> {
    if (!this.recording || this.saving) {
      return;
    }
    this.saving = true;
    this.stopRecordTimer();
    const durationMs: number = this.audio.getElapsedMs();
    const path: string = await this.audio.stop();
    this.recording = false;
    this.recordingPaused = false;
    this.recordElapsed = durationMs;
    this.controller.pause();

    if (path.length === 0) {
      this.saving = false;
      this.toast('录音保存失败，请重试');
      return;
    }

    try {
      const practice = createPractice(
        this.scriptId,
        this.recordStartedAt,
        durationMs,
        this.charCount,
        path,
        ''
      );
      await AppStore.getInstance().addPractice(practice);
      this.saving = false;
      const params: PracticeRouteParam = { practiceId: practice.id };
      router.pushUrl({ url: 'pages/PracticeDetail', params: params });
    } catch (err) {
      this.saving = false;
      console.error(`[HarmonySpeak] save practice failed: ${JSON.stringify(err)}`);
      this.toast('练习记录保存失败');
    }
  }

  private toast(message: string): void {
    try {
      promptAction.showToast({ message: message });
    } catch (err) {
      console.error(`[HarmonySpeak] showToast failed: ${JSON.stringify(err)}`);
    }
  }

  // ------------------------- UI -------------------------

  @Builder
  stepButton(label: string, action: () => void) {
    Text(label)
      .fontSize(17)
      .fontColor($r('app.color.text_primary'))
      .width(30)
      .height(30)
      .textAlign(TextAlign.Center)
      .backgroundColor($r('app.color.bg_card'))
      .borderRadius(15)
      .onClick(() => {
        action();
      })
  }

  @Builder
  stepper(title: string, value: string, onMinus: () => void, onPlus: () => void) {
    Column({ space: 6 }) {
      Text(title)
        .fontSize(11)
        .fontColor($r('app.color.text_tertiary'))
      Row({ space: 8 }) {
        this.stepButton('−', onMinus)
        Text(value)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .width(44)
          .textAlign(TextAlign.Center)
        this.stepButton('＋', onPlus)
      }
    }
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(28)
          .fontColor($r('app.color.text_primary'))
          .width(30)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.leave();
          })

        Column({ space: 2 }) {
          Text(this.scriptTitle.length > 0 ? this.scriptTitle : '提词器')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(`${Math.min(this.currentIndex + 1, this.sentences.length)} / ${this.sentences.length} 句`)
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        if (this.recording) {
          Row({ space: 6 }) {
            Text('●')
              .fontSize(9)
              .fontColor($r('app.color.recording'))
            Text(FormatUtils.formatDuration(this.recordElapsed))
              .fontSize(13)
              .fontColor($r('app.color.recording'))
            Text(this.recordingPaused ? '已暂停' : '录音中')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
          }
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor($r('app.color.recording_soft'))
          .borderRadius(12)
        }
      }
      .width('100%')
      .padding({ left: 14, right: 16, top: 12, bottom: 8 })
      .alignItems(VerticalAlign.Center)

      Column() {
        TeleprompterView({
          sentences: this.sentences,
          currentIndex: this.currentIndex,
          fontSize: this.fontSize,
          onTapSentence: (index: number) => {
            this.onSentenceTap(index);
          }
        })
      }
      .width('100%')
      .layoutWeight(1)

      Column({ space: 14 }) {
        Row() {
          Text(this.mode === SpeakScrollMode.AUTO ? '自动滚动' : '手动模式')
            .fontSize(12)
            .fontColor(this.mode === SpeakScrollMode.AUTO
              ? $r('app.color.accent')
              : $r('app.color.text_secondary'))
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.mode === SpeakScrollMode.AUTO
              ? $r('app.color.accent_dim')
              : $r('app.color.bg_card'))
            .borderRadius(14)
            .onClick(() => {
              this.toggleMode();
            })

          Blank()

          Text('‹')
            .fontSize(20)
            .fontColor($r('app.color.text_secondary'))
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.controller.prev();
            })

          Button(this.running ? '暂停' : '播放')
            .fontSize(14)
            .fontColor('#0F1117')
            .backgroundColor($r('app.color.accent'))
            .width(84)
            .height(40)
            .borderRadius(20)
            .margin({ left: 8, right: 8 })
            .onClick(() => {
              this.togglePlay();
            })

          Text('›')
            .fontSize(20)
            .fontColor($r('app.color.text_secondary'))
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.controller.next();
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Row() {
          this.stepper('字号', `${this.fontSize}`,
            () => {
              this.adjustFontSize(-2);
            },
            () => {
              this.adjustFontSize(2);
            })
          Blank()
          this.stepper('滚动速度', this.speedLabel(),
            () => {
              this.adjustSpeed(-1);
            },
            () => {
              this.adjustSpeed(1);
            })
        }
        .width('100%')

        if (!this.recording) {
          Button('● 开始录音')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#0F1117')
            .backgroundColor($r('app.color.accent'))
            .width('100%')
            .height(48)
            .borderRadius(24)
            .onClick(() => {
              this.startRecording();
            })
        } else {
          Row({ space: 10 }) {
            Button(this.recordingPaused ? '继续' : '暂停')
              .fontSize(13)
              .fontColor($r('app.color.text_primary'))
              .backgroundColor($r('app.color.bg_card'))
              .width(80)
              .height(48)
              .borderRadius(24)
              .onClick(() => {
                this.toggleRecordPause();
              })

            Button(this.saving ? '保存中…' : `● ${FormatUtils.formatDuration(this.recordElapsed)}  结束录音`)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor($r('app.color.recording'))
              .layoutWeight(1)
              .height(48)
              .borderRadius(24)
              .onClick(() => {
                this.stopRecording();
              })
          }
          .width('100%')
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 20 })
      .backgroundColor($r('app.color.bg_surface'))
      .borderRadius({ topLeft: 20, topRight: 20 })
      .border({ width: { top: 1 }, color: $r('app.color.border_subtle') })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.teleprompter_bg'))
  }
}
