import vibrator from '@ohos.vibrator';
import { BrewStepPlan } from '../model/BrewStep';

export enum TimerStatus {
  IDLE = 0,
  RUNNING = 1,
  PAUSED = 2,
  FINISHED = 3
}

export interface TimerSnapshot {
  status: TimerStatus;
  stepIndex: number;
  stepElapsed: number;
  stepDuration: number;
  totalElapsed: number;
  totalDuration: number;
  waterThisStep: number;
  waterCumulative: number;
  waterTotal: number;
}

export type TimerTickHandler = (snapshot: TimerSnapshot) => void;
export type TimerFinishHandler = () => void;

export class TimerEngine {
  private steps: BrewStepPlan[] = [];
  private status: TimerStatus = TimerStatus.IDLE;
  private stepIndex: number = 0;
  private stepElapsed: number = 0;
  private totalElapsed: number = 0;
  private runStartAt: number = 0;
  private elapsedBase: number = 0;
  private intervalId: number = -1;
  private vibrationEnabled: boolean = true;
  private onTick: TimerTickHandler = (snapshot: TimerSnapshot) => {};
  private onFinish: TimerFinishHandler = () => {};

  constructor(steps: BrewStepPlan[]) {
    this.steps = steps;
    this.totalElapsed = 0;
    this.stepIndex = 0;
    this.stepElapsed = 0;
  }

  setCallbacks(onTick: TimerTickHandler, onFinish: TimerFinishHandler): void {
    this.onTick = onTick;
    this.onFinish = onFinish;
  }

  setVibrationEnabled(enabled: boolean): void {
    this.vibrationEnabled = enabled;
  }

  private totalDuration(): number {
    let sum = 0;
    this.steps.forEach((item: BrewStepPlan) => {
      sum += item.durationSec;
    });
    return sum;
  }

  private totalWater(): number {
    let sum = 0;
    this.steps.forEach((item: BrewStepPlan) => {
      sum += item.waterAmount;
    });
    return sum;
  }

  private cumulativeWaterUpTo(index: number): number {
    let sum = 0;
    for (let i = 0; i <= index && i < this.steps.length; i++) {
      sum += this.steps[i].waterAmount;
    }
    return sum;
  }

  currentSnapshot(): TimerSnapshot {
    const safeIndex: number = Math.min(this.stepIndex, Math.max(this.steps.length - 1, 0));
    const stepDuration: number = this.steps.length > 0 ? this.steps[safeIndex].durationSec : 0;
    const waterThisStep: number = this.steps.length > 0 ? this.steps[safeIndex].waterAmount : 0;
    return {
      status: this.status,
      stepIndex: safeIndex,
      stepElapsed: this.stepElapsed,
      stepDuration: stepDuration,
      totalElapsed: this.totalElapsed,
      totalDuration: this.totalDuration(),
      waterThisStep: waterThisStep,
      waterCumulative: this.cumulativeWaterUpTo(safeIndex),
      waterTotal: this.totalWater()
    };
  }

  private emit(): void {
    this.onTick(this.currentSnapshot());
  }

  private startInterval(): void {
    this.stopInterval();
    this.intervalId = setInterval(() => {
      this.tick();
    }, 1000);
  }

  private stopInterval(): void {
    if (this.intervalId >= 0) {
      clearInterval(this.intervalId);
      this.intervalId = -1;
    }
  }

  start(): void {
    if (this.steps.length === 0 || this.status === TimerStatus.RUNNING) {
      return;
    }
    if (this.status === TimerStatus.FINISHED) {
      this.stepIndex = 0;
      this.stepElapsed = 0;
      this.totalElapsed = 0;
      this.elapsedBase = 0;
    }
    this.status = TimerStatus.RUNNING;
    this.runStartAt = Date.now();
    this.emit();
    this.startInterval();
  }

  pause(): void {
    if (this.status !== TimerStatus.RUNNING) {
      return;
    }
    this.elapsedBase = this.elapsedSeconds();
    this.applyElapsed(this.elapsedBase);
    if (this.status === TimerStatus.FINISHED) {
      return;
    }
    this.status = TimerStatus.PAUSED;
    this.runStartAt = 0;
    this.stopInterval();
    this.emit();
  }

  resume(): void {
    if (this.status !== TimerStatus.PAUSED) {
      return;
    }
    this.status = TimerStatus.RUNNING;
    this.runStartAt = Date.now();
    this.emit();
    this.startInterval();
  }

  toggle(): void {
    if (this.status === TimerStatus.RUNNING) {
      this.pause();
    } else if (this.status === TimerStatus.IDLE || this.status === TimerStatus.PAUSED) {
      this.start();
    }
  }

  skip(): void {
    if (this.steps.length === 0) {
      return;
    }
    if (this.stepIndex >= this.steps.length - 1) {
      this.finish();
      return;
    }
    this.stepIndex++;
    this.stepElapsed = 0;
    let base: number = 0;
    for (let i = 0; i < this.stepIndex; i++) {
      base += this.steps[i].durationSec;
    }
    this.elapsedBase = base;
    this.totalElapsed = base;
    if (this.status === TimerStatus.RUNNING) {
      this.runStartAt = Date.now();
    }
    this.vibrate(220);
    this.emit();
  }

  reset(): void {
    this.stopInterval();
    this.status = TimerStatus.IDLE;
    this.stepIndex = 0;
    this.stepElapsed = 0;
    this.totalElapsed = 0;
    this.elapsedBase = 0;
    this.runStartAt = 0;
    this.emit();
  }

  dispose(): void {
    this.stopInterval();
  }

  private elapsedSeconds(): number {
    if (this.status === TimerStatus.RUNNING && this.runStartAt > 0) {
      return this.elapsedBase + Math.floor((Date.now() - this.runStartAt) / 1000);
    }
    return this.elapsedBase;
  }

  private applyElapsed(totalSec: number): void {
    if (this.steps.length === 0) {
      return;
    }
    const prevIndex: number = this.stepIndex;
    let remaining: number = totalSec;
    let idx: number = 0;
    while (idx < this.steps.length && remaining >= this.steps[idx].durationSec) {
      remaining -= this.steps[idx].durationSec;
      idx++;
    }
    if (idx >= this.steps.length) {
      this.stepIndex = this.steps.length - 1;
      this.stepElapsed = this.steps[this.steps.length - 1].durationSec;
      this.totalElapsed = this.totalDuration();
      this.elapsedBase = this.totalElapsed;
      if (this.status === TimerStatus.RUNNING) {
        this.finish();
      }
      return;
    }
    this.stepIndex = idx;
    this.stepElapsed = remaining;
    this.totalElapsed = totalSec;
    if (idx !== prevIndex) {
      this.vibrate(220);
    }
  }

  private tick(): void {
    if (this.status !== TimerStatus.RUNNING) {
      return;
    }
    this.applyElapsed(this.elapsedSeconds());
    if (this.status === TimerStatus.RUNNING) {
      this.emit();
    }
  }

  private finish(): void {
    this.stopInterval();
    this.elapsedBase = this.totalElapsed;
    this.runStartAt = 0;
    this.status = TimerStatus.FINISHED;
    this.vibrate(600);
    this.emit();
    this.onFinish();
  }

  private vibrate(durationMs: number): void {
    if (!this.vibrationEnabled) {
      return;
    }
    try {
      vibrator.startVibration({ type: 'time', duration: durationMs }, { id: 0, usage: 'unknown' })
        .then(() => {
        })
        .catch(() => {
          console.error('vibrate failed');
        });
    } catch (err) {
      console.error('vibrate error');
    }
  }
}
