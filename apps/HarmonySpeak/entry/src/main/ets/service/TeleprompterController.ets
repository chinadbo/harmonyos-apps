import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { DEFAULT_SCROLL_SPEED, LOG_TAG, SCROLL_SPEED_MAX, SCROLL_SPEED_MIN } from '../model/Constants';

/** 提词滚动模式（避开系统 PlayMode 命名） */
export enum SpeakScrollMode {
  MANUAL = 'manual',
  AUTO = 'auto'
}

/** 提词状态 */
export enum TeleprompterStatus {
  IDLE = 'idle',
  RUNNING = 'running',
  PAUSED = 'paused',
  FINISHED = 'finished'
}

const TICK_MS: number = 200;
/** 基准语速：240 字/分，按当前速度倍率缩放每句停留时长 */
const BASE_CPM: number = 240;
const MIN_SENTENCE_MS: number = 800;

/**
 * TeleprompterController —— 提词滚动状态机（纯逻辑，不含 UI）
 *
 * - 自动模式：按句子有效字数估算停留时长，定时推进当前句索引
 * - 手动模式：由页面调用 next()/prev()/setIndex() 推进
 * - 速度档位 0.5x–2.0x 缩放停留时长
 * - 通过监听器把索引/状态变化交给 TeleprompterView 滚动定位
 */
export class TeleprompterController {
  private sentences: string[] = [];
  private currentIndex: number = 0;
  private mode: SpeakScrollMode = SpeakScrollMode.AUTO;
  private status: TeleprompterStatus = TeleprompterStatus.IDLE;
  private speed: number = DEFAULT_SCROLL_SPEED;

  private timerId: number = -1;
  private lastTick: number = 0;
  private accumulated: number = 0;

  private indexListener: ((index: number) => void) | null = null;
  private statusListener: ((status: TeleprompterStatus) => void) | null = null;
  private finishListener: (() => void) | null = null;

  /** 载入句子（保留当前模式与速度），索引重置到合法起点 */
  load(sentences: string[], startIndex: number = 0): void {
    this.stopTimer();
    this.sentences = sentences.slice();
    this.currentIndex = this.sentences.length === 0
      ? 0
      : Math.min(Math.max(0, startIndex), this.sentences.length - 1);
    this.accumulated = 0;
    this.lastTick = Date.now();
    this.status = TeleprompterStatus.IDLE;
    this.notifyStatus();
    this.notifyIndex();
  }

  start(): void {
    if (this.sentences.length === 0) {
      return;
    }
    if (this.status === TeleprompterStatus.FINISHED) {
      this.reset();
    }
    this.status = TeleprompterStatus.RUNNING;
    if (this.mode === SpeakScrollMode.AUTO) {
      this.startTimer();
    }
    this.notifyStatus();
  }

  pause(): void {
    if (this.status !== TeleprompterStatus.RUNNING) {
      return;
    }
    this.stopTimer();
    this.status = TeleprompterStatus.PAUSED;
    this.notifyStatus();
  }

  resume(): void {
    if (this.status === TeleprompterStatus.RUNNING || this.sentences.length === 0) {
      return;
    }
    if (this.status === TeleprompterStatus.FINISHED) {
      this.reset();
    }
    this.status = TeleprompterStatus.RUNNING;
    if (this.mode === SpeakScrollMode.AUTO) {
      this.startTimer();
    }
    this.notifyStatus();
  }

  /** 播放/暂停切换 */
  toggle(): void {
    if (this.status === TeleprompterStatus.RUNNING) {
      this.pause();
    } else {
      this.resume();
    }
  }

  /** 回到开头并停止 */
  reset(): void {
    this.stopTimer();
    this.currentIndex = 0;
    this.accumulated = 0;
    this.lastTick = Date.now();
    this.status = TeleprompterStatus.IDLE;
    this.notifyIndex();
    this.notifyStatus();
  }

  /** 停止并销毁定时器与监听（页面 aboutToDisappear 调用） */
  destroy(): void {
    this.stopTimer();
    this.indexListener = null;
    this.statusListener = null;
    this.finishListener = null;
    this.status = TeleprompterStatus.IDLE;
  }

  // ------------------------- 手动推进 -------------------------

  setIndex(index: number): void {
    if (this.sentences.length === 0) {
      return;
    }
    const target: number = Math.min(Math.max(0, index), this.sentences.length - 1);
    if (target === this.currentIndex) {
      return;
    }
    this.currentIndex = target;
    this.accumulated = 0;
    this.lastTick = Date.now();
    this.notifyIndex();
  }

  next(): void {
    if (this.sentences.length === 0) {
      return;
    }
    if (this.currentIndex < this.sentences.length - 1) {
      this.currentIndex++;
      this.accumulated = 0;
      this.lastTick = Date.now();
      this.notifyIndex();
    } else if (this.status === TeleprompterStatus.RUNNING) {
      this.finish();
    }
  }

  prev(): void {
    if (this.sentences.length === 0) {
      return;
    }
    this.currentIndex = Math.max(0, this.currentIndex - 1);
    this.accumulated = 0;
    this.lastTick = Date.now();
    this.notifyIndex();
  }

  // ------------------------- 配置 -------------------------

  setMode(mode: SpeakScrollMode): void {
    if (this.mode === mode) {
      return;
    }
    this.mode = mode;
    if (this.status === TeleprompterStatus.RUNNING) {
      if (mode === SpeakScrollMode.AUTO) {
        this.startTimer();
      } else {
        this.stopTimer();
      }
    }
    console.info(`${LOG_TAG} teleprompter mode: ${mode}`);
  }

  getMode(): SpeakScrollMode {
    return this.mode;
  }

  setSpeed(speed: number): void {
    if (!Number.isFinite(speed)) {
      return;
    }
    this.speed = Math.min(SCROLL_SPEED_MAX, Math.max(SCROLL_SPEED_MIN, speed));
  }

  getSpeed(): number {
    return this.speed;
  }

  // ------------------------- 查询 -------------------------

  getSentences(): string[] {
    return this.sentences;
  }

  getCurrentIndex(): number {
    return this.currentIndex;
  }

  getCurrentSentence(): string {
    if (this.currentIndex < 0 || this.currentIndex >= this.sentences.length) {
      return '';
    }
    return this.sentences[this.currentIndex];
  }

  getStatus(): TeleprompterStatus {
    return this.status;
  }

  isRunning(): boolean {
    return this.status === TeleprompterStatus.RUNNING;
  }

  isEmpty(): boolean {
    return this.sentences.length === 0;
  }

  /** 0–1 的整篇进度（按句） */
  getProgress(): number {
    if (this.sentences.length === 0) {
      return 0;
    }
    return (this.currentIndex + 1) / this.sentences.length;
  }

  /** 当前句已停留比例 0–1（自动模式进度条用） */
  getSentenceProgress(): number {
    const duration: number = this.sentenceDurationMs(this.currentIndex);
    if (duration <= 0) {
      return 0;
    }
    return Math.min(1, Math.max(0, this.accumulated / duration));
  }

  // ------------------------- 监听器 -------------------------

  setOnIndexChange(listener: (index: number) => void): void {
    this.indexListener = listener;
  }

  setOnStatusChange(listener: (status: TeleprompterStatus) => void): void {
    this.statusListener = listener;
  }

  setOnFinish(listener: () => void): void {
    this.finishListener = listener;
  }

  // ------------------------- 内部实现 -------------------------

  private startTimer(): void {
    this.stopTimer();
    this.lastTick = Date.now();
    this.timerId = setInterval(() => {
      this.onTick();
    }, TICK_MS) as number;
  }

  private stopTimer(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private onTick(): void {
    if (this.status !== TeleprompterStatus.RUNNING || this.mode !== SpeakScrollMode.AUTO) {
      return;
    }
    const now: number = Date.now();
    const delta: number = Math.max(0, now - this.lastTick);
    this.lastTick = now;
    this.accumulated += delta;

    let changed: boolean = false;
    while (this.accumulated >= this.sentenceDurationMs(this.currentIndex)) {
      this.accumulated -= this.sentenceDurationMs(this.currentIndex);
      if (this.currentIndex >= this.sentences.length - 1) {
        this.currentIndex = this.sentences.length - 1;
        this.finish();
        this.notifyIndex();
        return;
      }
      this.currentIndex++;
      changed = true;
    }
    if (changed) {
      this.notifyIndex();
    }
  }

  private sentenceDurationMs(index: number): number {
    if (index < 0 || index >= this.sentences.length) {
      return MIN_SENTENCE_MS;
    }
    const chars: number = SpeedAnalyzer.countChars(this.sentences[index]);
    const base: number = Math.max(MIN_SENTENCE_MS, Math.round((chars / BASE_CPM) * 60000));
    return Math.round(base / this.speed);
  }

  private finish(): void {
    this.stopTimer();
    this.status = TeleprompterStatus.FINISHED;
    this.notifyStatus();
    if (this.finishListener !== null) {
      this.finishListener();
    }
  }

  private notifyIndex(): void {
    if (this.indexListener !== null) {
      this.indexListener(this.currentIndex);
    }
  }

  private notifyStatus(): void {
    if (this.statusListener !== null) {
      this.statusListener(this.status);
    }
  }
}
