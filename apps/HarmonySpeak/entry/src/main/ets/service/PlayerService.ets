import media from '@ohos.multimedia.media';
import fs from '@ohos.file.fs';
import { BusinessError } from '@ohos.base';
import { LOG_TAG } from '../model/Constants';

/** 播放器状态（命名避开系统 PlayMode / PlaybackSpeed） */
export enum PlayerStatus {
  IDLE = 'idle',
  LOADING = 'loading',
  READY = 'ready',
  PLAYING = 'playing',
  PAUSED = 'paused',
  STOPPED = 'stopped',
  COMPLETED = 'completed'
}

export interface PlayerProgress {
  positionMs: number;
  durationMs: number;
}

/**
 * PlayerService —— AVPlayer 本地音频回放封装（单例）
 *
 * - 本地文件通过 fdSrc 播放（fs.openSync READ_ONLY 取 fd）
 * - 监听 'stateChange'：initialized → prepare()，prepared → 可用/play()
 * - 监听 'error' 与 'timeUpdate'
 * - 页面 onPageHide / aboutToDisappear 必须 release()
 */
export class PlayerService {
  private static instance: PlayerService | null = null;

  private player: media.AVPlayer | null = null;
  private file: fs.File | null = null;
  private sourcePath: string = '';
  private status: PlayerStatus = PlayerStatus.IDLE;
  private durationMs: number = 0;
  private positionMs: number = 0;

  private loadTimer: number = -1;
  private loadResolve: (() => void) | null = null;
  private loadReject: ((reason: Error) => void) | null = null;

  private progressListener: ((progress: PlayerProgress) => void) | null = null;
  private finishListener: (() => void) | null = null;
  private statusListener: ((status: PlayerStatus) => void) | null = null;

  static getInstance(): PlayerService {
    if (PlayerService.instance === null) {
      PlayerService.instance = new PlayerService();
    }
    return PlayerService.instance;
  }

  /** 加载音频并等待 prepared（超时 8s） */
  async load(path: string): Promise<void> {
    if (!path || path.length === 0) {
      throw new Error('音频路径为空');
    }
    await this.release();

    let file: fs.File;
    try {
      file = fs.openSync(path, fs.OpenMode.READ_ONLY);
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} open audio failed: ${e.code} ${e.message}`);
      throw new Error('音频文件不存在或无法打开');
    }
    this.file = file;
    this.sourcePath = path;

    let player: media.AVPlayer;
    try {
      player = await media.createAVPlayer();
    } catch (err) {
      const e = err as BusinessError;
      fs.closeSync(file);
      this.file = null;
      this.sourcePath = '';
      console.error(`${LOG_TAG} createAVPlayer failed: ${e.code} ${e.message}`);
      throw new Error('播放器创建失败');
    }
    this.player = player;
    this.status = PlayerStatus.LOADING;
    this.bindEvents(player);
    this.notifyStatus();

    const ready: Promise<void> = new Promise<void>(
      (resolve: () => void, reject: (reason: Error) => void) => {
        this.loadResolve = resolve;
        this.loadReject = reject;
      });
    this.loadTimer = setTimeout(() => {
      this.rejectLoad(new Error('播放器准备超时'));
    }, 8000) as number;

    // 触发 initialized → prepared
    try {
      player.fdSrc = {
        fd: file.fd,
        offset: 0,
        length: -1
      };
    } catch (err) {
      const e = err as BusinessError;
      this.rejectLoad(new Error(`设置音频源失败：${e.message}`));
    }

    await ready;
  }

  async play(): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      throw new Error('请先加载音频');
    }
    try {
      if (this.status === PlayerStatus.STOPPED) {
        // stopped 状态不能直接 prepare，需要 reset 回 idle 后重新挂载 fdSrc
        await this.restartFromStopped();
      }
      if (this.status === PlayerStatus.COMPLETED) {
        await player.seek(0);
        this.positionMs = 0;
      }
      await player.play();
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} play failed: ${e.code} ${e.message}`);
      throw new Error(`播放失败：${e.message}`);
    }
  }

  async pause(): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    if (player === null || this.status !== PlayerStatus.PLAYING) {
      return;
    }
    try {
      await player.pause();
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} pause failed: ${e.code} ${e.message}`);
    }
  }

  /** 停止播放（AVPlayer 进入 stopped，再次 play 会 reset 后重新挂载音频） */
  async stop(): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      return;
    }
    const stoppable: boolean = this.status === PlayerStatus.PLAYING
      || this.status === PlayerStatus.PAUSED
      || this.status === PlayerStatus.READY;
    try {
      if (stoppable) {
        await player.stop();
      }
    } catch (err) {
      const e = err as BusinessError;
      console.warn(`${LOG_TAG} stop failed: ${e.code} ${e.message}`);
    }
    this.positionMs = 0;
    this.status = PlayerStatus.STOPPED;
    this.notifyProgress();
    this.notifyStatus();
  }

  async seek(positionMs: number): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      return;
    }
    const max: number = this.durationMs > 0 ? this.durationMs : positionMs;
    const target: number = Math.min(Math.max(0, positionMs), max);
    try {
      await player.seek(target);
      this.positionMs = target;
      this.notifyProgress();
    } catch (err) {
      const e = err as BusinessError;
      console.warn(`${LOG_TAG} seek failed: ${e.code} ${e.message}`);
    }
  }

  /** 释放播放器与 fd；幂等。页面离开时必须调用 */
  async release(): Promise<void> {
    this.rejectLoad(new Error('播放器已释放'));

    const player: media.AVPlayer | null = this.player;
    this.player = null;
    if (player !== null) {
      try {
        await player.release();
      } catch (err) {
        const e = err as BusinessError;
        console.warn(`${LOG_TAG} player release failed: ${e.code} ${e.message}`);
      }
    }

    const file: fs.File | null = this.file;
    this.file = null;
    if (file !== null) {
      try {
        fs.closeSync(file);
      } catch (err) {
        const e = err as BusinessError;
        console.warn(`${LOG_TAG} close player fd failed: ${e.code} ${e.message}`);
      }
    }

    this.sourcePath = '';
    this.status = PlayerStatus.IDLE;
    this.positionMs = 0;
    this.durationMs = 0;
    this.notifyStatus();
  }

  getStatus(): PlayerStatus {
    return this.status;
  }

  isPlaying(): boolean {
    return this.status === PlayerStatus.PLAYING;
  }

  getPositionMs(): number {
    return this.positionMs;
  }

  getDurationMs(): number {
    return this.durationMs;
  }

  setProgressListener(listener: (progress: PlayerProgress) => void): void {
    this.progressListener = listener;
  }

  setFinishListener(listener: () => void): void {
    this.finishListener = listener;
  }

  setStatusListener(listener: (status: PlayerStatus) => void): void {
    this.statusListener = listener;
  }

  /** 解绑页面监听，避免单例持有已销毁页面的闭包 */
  clearListeners(): void {
    this.progressListener = null;
    this.finishListener = null;
    this.statusListener = null;
  }

  // ------------------------- 内部实现 -------------------------

  private bindEvents(player: media.AVPlayer): void {
    player.on('stateChange', (state: media.AVPlayerState, reason: media.StateChangeReason) => {
      if (this.player !== player) {
        return;
      }
      console.info(`${LOG_TAG} player state: ${state}`);
      this.handleState(state);
    });

    player.on('error', (err: BusinessError) => {
      console.error(`${LOG_TAG} player error: ${err.code} ${err.message}`);
      if (this.player === player) {
        this.rejectLoad(new Error(`播放出错：${err.message}`));
      }
    });

    player.on('timeUpdate', (time: number) => {
      if (this.player !== player) {
        return;
      }
      this.positionMs = time;
      this.notifyProgress();
    });
  }

  private handleState(state: media.AVPlayerState): void {
    const player: media.AVPlayer | null = this.player;
    if (state === media.AVPlayerState.initialized) {
      if (player !== null) {
        player.prepare().catch((err: BusinessError) => {
          this.rejectLoad(new Error(`播放器准备失败：${err.message}`));
        });
      }
    } else if (state === media.AVPlayerState.prepared) {
      if (player !== null) {
        this.durationMs = player.duration;
      }
      // 防止 prepare 事件迟到覆盖 playing/completed 等更新状态
      if (this.status === PlayerStatus.LOADING || this.status === PlayerStatus.STOPPED
        || this.status === PlayerStatus.IDLE) {
        this.status = PlayerStatus.READY;
        this.notifyStatus();
      }
      this.resolveLoad();
      this.notifyProgress();
    } else if (state === media.AVPlayerState.playing) {
      this.status = PlayerStatus.PLAYING;
      this.notifyStatus();
    } else if (state === media.AVPlayerState.paused) {
      this.status = PlayerStatus.PAUSED;
      this.notifyStatus();
    } else if (state === media.AVPlayerState.completed) {
      this.status = PlayerStatus.COMPLETED;
      this.positionMs = this.durationMs;
      this.notifyStatus();
      this.notifyProgress();
      if (this.finishListener !== null) {
        this.finishListener();
      }
    } else if (state === media.AVPlayerState.stopped) {
      this.status = PlayerStatus.STOPPED;
      this.notifyStatus();
    } else if (state === media.AVPlayerState.idle || state === media.AVPlayerState.released) {
      // reset 重启过程中会收到 idle，不要覆盖 LOADING
      if (this.status !== PlayerStatus.LOADING) {
        this.status = PlayerStatus.IDLE;
        this.notifyStatus();
      }
    }
  }

  /** stopped → reset(idle) → 重新设置 fdSrc → 等待 prepared */
  private async restartFromStopped(): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    const file: fs.File | null = this.file;
    if (player === null || file === null) {
      throw new Error('播放器不可用，请重新加载音频');
    }
    const ready: Promise<void> = new Promise<void>(
      (resolve: () => void, reject: (reason: Error) => void) => {
        this.loadResolve = resolve;
        this.loadReject = reject;
      });
    this.loadTimer = setTimeout(() => {
      this.rejectLoad(new Error('播放器准备超时'));
    }, 8000) as number;

    this.status = PlayerStatus.LOADING;
    this.notifyStatus();

    let resetError: Error | null = null;
    try {
      await player.reset();
      player.fdSrc = {
        fd: file.fd,
        offset: 0,
        length: -1
      };
    } catch (err) {
      const e = err as BusinessError;
      resetError = new Error(`播放器重置失败：${e.message}`);
      this.rejectLoad(resetError);
    }

    try {
      await ready;
    } catch (err) {
      throw resetError !== null ? resetError : (err as Error);
    }
    if (resetError !== null) {
      throw resetError;
    }
  }

  private resolveLoad(): void {
    if (this.loadTimer !== -1) {
      clearTimeout(this.loadTimer);
      this.loadTimer = -1;
    }
    const resolve: (() => void) | null = this.loadResolve;
    this.loadResolve = null;
    this.loadReject = null;
    if (resolve !== null) {
      resolve();
    }
  }

  private rejectLoad(error: Error): void {
    if (this.loadTimer !== -1) {
      clearTimeout(this.loadTimer);
      this.loadTimer = -1;
    }
    const reject: ((reason: Error) => void) | null = this.loadReject;
    this.loadResolve = null;
    this.loadReject = null;
    if (reject !== null) {
      reject(error);
    }
  }

  private notifyProgress(): void {
    if (this.progressListener !== null) {
      const progress: PlayerProgress = {
        positionMs: this.positionMs,
        durationMs: this.durationMs
      };
      this.progressListener(progress);
    }
  }

  private notifyStatus(): void {
    if (this.statusListener !== null) {
      this.statusListener(this.status);
    }
  }
}
