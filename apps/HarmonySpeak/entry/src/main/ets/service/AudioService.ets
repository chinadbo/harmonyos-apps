import media from '@ohos.multimedia.media';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import { AUDIO_DIR_NAME, LOG_TAG } from '../model/Constants';

/** 录音状态：idle → recording ⇄ paused → idle */
export enum RecorderStatus {
  IDLE = 'idle',
  RECORDING = 'recording',
  PAUSED = 'paused'
}

/**
 * AudioService —— AVRecorder 录音封装（单例）
 *
 * - 文件写入应用沙箱 filesDir/audio/<practiceId>.m4a
 * - url 使用 fd://<fd>，fd 来自 fs.openSync(path, READ_WRITE|CREATE|TRUNC)
 * - 生命周期：start → pause/resume → stop（返回文件路径）；stop/cancel/release 后必须关闭 fd
 * - 页面 aboutToDisappear / onPageHide 必须调用 release()，避免麦克风占用与 fd 泄漏
 */
export class AudioService {
  private static instance: AudioService | null = null;

  private recorder: media.AVRecorder | null = null;
  private file: fs.File | null = null;
  private filePath: string = '';
  private status: RecorderStatus = RecorderStatus.IDLE;
  private startedAt: number = 0;
  private pausedAt: number = 0;
  private pausedTotal: number = 0;

  static getInstance(): AudioService {
    if (AudioService.instance === null) {
      AudioService.instance = new AudioService();
    }
    return AudioService.instance;
  }

  /** 开始录音，返回录音文件绝对路径 */
  async start(context: common.Context, practiceId: string): Promise<string> {
    if (this.recorder !== null || this.status !== RecorderStatus.IDLE) {
      throw new Error('录音已在进行中，请先停止');
    }

    const dir: string = `${context.filesDir}/${AUDIO_DIR_NAME}`;
    AudioService.ensureDir(dir);
    const safeId: string = practiceId.replace(/[^0-9A-Za-z_-]/g, '');
    const fileName: string = safeId.length > 0 ? safeId : `${Date.now()}`;
    const path: string = `${dir}/${fileName}.m4a`;

    const file: fs.File =
      fs.openSync(path, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    this.file = file;
    this.filePath = path;

    try {
      const recorder: media.AVRecorder = await media.createAVRecorder();
      this.recorder = recorder;

      recorder.on('stateChange', (state: media.AVRecorderState, reason: media.StateChangeReason) => {
        console.info(`${LOG_TAG} recorder state: ${state}`);
      });
      recorder.on('error', (err: BusinessError) => {
        console.error(`${LOG_TAG} recorder error: ${err.code} ${err.message}`);
      });

      // m4a 容器由 profile.fileFormat 指定，prepare 时通过 fd:// 直接写入沙箱文件
      const profile: media.AVRecorderProfile = {
        audioBitrate: 96000,
        audioChannels: 1,
        audioCodec: media.CodecMimeType.AUDIO_AAC,
        audioSampleRate: 44100,
        fileFormat: media.ContainerFormatType.CFT_MPEG_4A
      };
      const config: media.AVRecorderConfig = {
        audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
        profile: profile,
        url: `fd://${file.fd}`
      };

      await recorder.prepare(config);
      await recorder.start();

      this.startedAt = Date.now();
      this.pausedAt = 0;
      this.pausedTotal = 0;
      this.status = RecorderStatus.RECORDING;
      console.info(`${LOG_TAG} recording started: ${path}`);
      return path;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} start recording failed: ${e.code} ${e.message}`);
      await this.release();
      AudioService.deleteFile(path);
      throw new Error(`录音启动失败：${e.message}`);
    }
  }

  async pause(): Promise<void> {
    if (this.recorder === null || this.status !== RecorderStatus.RECORDING) {
      return;
    }
    try {
      await this.recorder.pause();
      this.pausedAt = Date.now();
      this.status = RecorderStatus.PAUSED;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} pause recording failed: ${e.code} ${e.message}`);
    }
  }

  async resume(): Promise<void> {
    if (this.recorder === null || this.status !== RecorderStatus.PAUSED) {
      return;
    }
    try {
      await this.recorder.resume();
      if (this.pausedAt > 0) {
        this.pausedTotal += Date.now() - this.pausedAt;
        this.pausedAt = 0;
      }
      this.status = RecorderStatus.RECORDING;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`${LOG_TAG} resume recording failed: ${e.code} ${e.message}`);
    }
  }

  /** 停止录音并释放资源，返回音频文件路径（未在录音时返回空串） */
  async stop(): Promise<string> {
    const path: string = this.filePath;
    const wasActive: boolean = this.recorder !== null;
    await this.release();
    return wasActive ? path : '';
  }

  /** 取消本次录音：停止并删除已写入的文件 */
  async cancel(): Promise<void> {
    const path: string = this.filePath;
    await this.release();
    AudioService.deleteFile(path);
  }

  /**
   * 释放录音器与文件描述符；幂等。
   * 页面 aboutToDisappear 必须调用。
   */
  async release(): Promise<void> {
    const recorder: media.AVRecorder | null = this.recorder;
    this.recorder = null;

    if (recorder !== null) {
      if (this.status === RecorderStatus.RECORDING || this.status === RecorderStatus.PAUSED) {
        try {
          await recorder.stop();
        } catch (err) {
          const e = err as BusinessError;
          console.warn(`${LOG_TAG} recorder stop before release failed: ${e.code} ${e.message}`);
        }
      }
      try {
        await recorder.release();
      } catch (err) {
        const e = err as BusinessError;
        console.warn(`${LOG_TAG} recorder release failed: ${e.code} ${e.message}`);
      }
    }

    const file: fs.File | null = this.file;
    this.file = null;
    if (file !== null) {
      try {
        fs.closeSync(file);
      } catch (err) {
        const e = err as BusinessError;
        console.warn(`${LOG_TAG} close audio fd failed: ${e.code} ${e.message}`);
      }
    }

    this.status = RecorderStatus.IDLE;
    this.startedAt = 0;
    this.pausedAt = 0;
    this.pausedTotal = 0;
    this.filePath = '';
  }

  getStatus(): RecorderStatus {
    return this.status;
  }

  isRecording(): boolean {
    return this.status === RecorderStatus.RECORDING;
  }

  isPaused(): boolean {
    return this.status === RecorderStatus.PAUSED;
  }

  isActive(): boolean {
    return this.status !== RecorderStatus.IDLE;
  }

  getFilePath(): string {
    return this.filePath;
  }

  /** 当前录音时长（ms），自动扣除暂停时间 */
  getElapsedMs(now: number = Date.now()): number {
    if (this.startedAt <= 0) {
      return 0;
    }
    const paused: number = this.pausedAt > 0 ? now - this.pausedAt : 0;
    return Math.max(0, now - this.startedAt - this.pausedTotal - paused);
  }

  /** 删除录音文件（练习记录删除时清理用） */
  static deleteFile(path: string): void {
    if (!path || path.length === 0) {
      return;
    }
    try {
      if (fs.accessSync(path)) {
        fs.unlinkSync(path);
      }
    } catch (err) {
      const e = err as BusinessError;
      console.warn(`${LOG_TAG} delete audio failed: ${e.code} ${e.message}`);
    }
  }

  private static ensureDir(dir: string): void {
    try {
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir);
      }
    } catch (err) {
      const e = err as BusinessError;
      console.warn(`${LOG_TAG} ensure audio dir failed: ${e.code} ${e.message}`);
    }
  }
}
