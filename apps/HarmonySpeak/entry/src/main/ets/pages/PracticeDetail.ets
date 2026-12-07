import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { AppStore } from '../store/AppStore';
import { Script } from '../model/ScriptModel';
import { Practice, practiceCpm } from '../model/PracticeModel';
import { FormatUtils } from '../core/FormatUtils';
import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { AudioService } from '../service/AudioService';
import { PlayerProgress, PlayerService, PlayerStatus } from '../service/PlayerService';
import { SpeedGauge } from '../components/SpeedGauge';

interface PracticeDetailParam {
  practiceId: string;
}

@Entry
@Component
struct PracticeDetail {
  @StorageProp('practices') @Watch('reloadFromStorage') practices: Practice[] = [];
  @StorageProp('scripts') scripts: Script[] = [];

  @State practice: Practice = {
    id: '',
    scriptId: '',
    startedAt: 0,
    durationMs: 0,
    charCount: 0,
    note: '',
    audioPath: ''
  };
  @State scriptTitle: string = '';
  @State noteInput: string = '';
  @State hasRecord: boolean = false;
  @State ready: boolean = false;
  @State loading: boolean = false;
  @State loaded: boolean = false;
  @State playing: boolean = false;
  @State positionMs: number = 0;
  @State audioDurationMs: number = 0;
  @State savingNote: boolean = false;

  private practiceId: string = '';
  private player: PlayerService = PlayerService.getInstance();

  aboutToAppear(): void {
    this.prepare();
  }

  onPageHide(): void {
    this.player.pause();
  }

  aboutToDisappear(): void {
    this.releasePlayer();
  }

  private async prepare(): Promise<void> {
    await AppStore.getInstance().init(getContext(this));
    const raw: Object = router.getParams();
    if (raw !== undefined && raw !== null) {
      const params: PracticeDetailParam = raw as PracticeDetailParam;
      if (params.practiceId !== undefined) {
        this.practiceId = params.practiceId;
      }
    }
    this.reloadFromStorage();
    this.bindPlayer();
    if (this.hasRecord) {
      await this.loadAudio();
    }
    this.ready = true;
  }

  private reloadFromStorage(): void {
    if (this.practiceId.length === 0) {
      return;
    }
    const found: Practice | null = AppStore.getInstance().getPracticeById(this.practiceId);
    if (found === null) {
      return;
    }
    const isDifferent: boolean = found.id !== this.practice.id;
    this.practice = found;
    this.hasRecord = found.audioPath.length > 0;
    this.scriptTitle = this.resolveTitle(found.scriptId);
    if (isDifferent) {
      this.noteInput = found.note;
      this.audioDurationMs = found.durationMs;
    }
  }

  private resolveTitle(scriptId: string): string {
    for (let i = 0; i < this.scripts.length; i++) {
      if (this.scripts[i].id === scriptId) {
        return this.scripts[i].title.length > 0 ? this.scripts[i].title : '未命名稿件';
      }
    }
    const script: Script | null = AppStore.getInstance().getScriptById(scriptId);
    return script !== null && script.title.length > 0 ? script.title : '未知稿件';
  }

  private bindPlayer(): void {
    this.player.setProgressListener((progress: PlayerProgress) => {
      this.positionMs = progress.positionMs;
      if (progress.durationMs > 0) {
        this.audioDurationMs = progress.durationMs;
      }
    });
    this.player.setFinishListener(() => {
      this.playing = false;
      this.positionMs = this.audioDurationMs;
    });
    this.player.setStatusListener((status: PlayerStatus) => {
      this.playing = status === PlayerStatus.PLAYING;
      if (status === PlayerStatus.READY) {
        this.loaded = true;
      }
    });
  }

  private async loadAudio(): Promise<void> {
    if (this.practice.audioPath.length === 0 || this.loading) {
      return;
    }
    this.loading = true;
    try {
      await this.player.load(this.practice.audioPath);
      this.loaded = true;
      if (this.player.getDurationMs() > 0) {
        this.audioDurationMs = this.player.getDurationMs();
      } else if (this.audioDurationMs <= 0) {
        this.audioDurationMs = this.practice.durationMs;
      }
    } catch (err) {
      const e = err as Error;
      this.loaded = false;
      this.toast(e.message.length > 0 ? e.message : '录音加载失败');
    } finally {
      this.loading = false;
    }
  }

  private async releasePlayer(): Promise<void> {
    try {
      await this.player.release();
    } catch (err) {
      console.error(`[HarmonySpeak] player release failed: ${JSON.stringify(err)}`);
    }
    this.player.clearListeners();
  }

  private async togglePlay(): Promise<void> {
    if (!this.hasRecord) {
      this.toast('本场练习没有录音');
      return;
    }
    if (!this.loaded) {
      if (this.loading) {
        return;
      }
      await this.loadAudio();
      if (!this.loaded) {
        return;
      }
    }
    try {
      if (this.playing) {
        await this.player.pause();
      } else {
        await this.player.play();
      }
    } catch (err) {
      const e = err as Error;
      this.toast(e.message.length > 0 ? e.message : '播放失败');
    }
  }

  private cpm(): number {
    return practiceCpm(this.practice);
  }

  private ratingLabel(): string {
    return this.cpm() > 0 ? SpeedAnalyzer.rate(this.cpm()).label : '--';
  }

  private async saveNote(): Promise<void> {
    if (this.practice.id.length === 0 || this.savingNote) {
      return;
    }
    this.savingNote = true;
    const updated: Practice = {
      id: this.practice.id,
      scriptId: this.practice.scriptId,
      startedAt: this.practice.startedAt,
      durationMs: this.practice.durationMs,
      charCount: this.practice.charCount,
      note: this.noteInput.trim(),
      audioPath: this.practice.audioPath
    };
    try {
      await AppStore.getInstance().savePractice(updated);
      this.toast('备注已保存');
    } catch (err) {
      console.error(`[HarmonySpeak] save note failed: ${JSON.stringify(err)}`);
      this.toast('保存失败，请重试');
    } finally {
      this.savingNote = false;
    }
  }

  private confirmDelete(): void {
    if (this.practice.id.length === 0) {
      return;
    }
    AlertDialog.show({
      title: '删除练习记录',
      message: '本次练习的录音文件将一并删除，且无法恢复。',
      autoCancel: true,
      primaryButton: {
        value: '取消'
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  private async doDelete(): Promise<void> {
    if (this.practice.id.length === 0) {
      return;
    }
    await this.releasePlayer();
    AudioService.deleteFile(this.practice.audioPath);
    await AppStore.getInstance().deletePractice(this.practice.id);
    this.toast('练习记录已删除');
    router.back();
  }

  private toast(message: string): void {
    try {
      promptAction.showToast({ message: message });
    } catch (err) {
      console.error(`[HarmonySpeak] showToast failed: ${JSON.stringify(err)}`);
    }
  }

  @Builder
  metric(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(28)
          .fontColor($r('app.color.text_primary'))
          .width(32)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back();
          })

        Text('练习详情')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        if (this.practice.id.length > 0) {
          Text('删除')
            .fontSize(13)
            .fontColor($r('app.color.danger'))
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .onClick(() => {
              this.confirmDelete();
            })
        }
      }
      .width('100%')
      .padding({ left: 14, right: 16, top: 14, bottom: 10 })
      .alignItems(VerticalAlign.Center)

      if (!this.ready) {
        Column() {
          LoadingProgress()
            .width(28)
            .height(28)
            .color($r('app.color.accent'))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.practice.id.length === 0) {
        Column({ space: 10 }) {
          Text('练习记录不存在')
            .fontSize(15)
            .fontColor($r('app.color.text_secondary'))
          Text('返回列表')
            .fontSize(13)
            .fontColor($r('app.color.accent'))
            .onClick(() => {
              router.back();
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 14 }) {
            Column({ space: 14 }) {
              Row({ space: 10 }) {
                Column({ space: 4 }) {
                  Text(this.scriptTitle)
                    .fontSize(17)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(FormatUtils.relativeTime(this.practice.startedAt))
                    .fontSize(11)
                    .fontColor($r('app.color.text_tertiary'))
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(this.ratingLabel())
                  .fontSize(11)
                  .fontColor(this.cpm() > 0 ? $r('app.color.accent') : $r('app.color.text_tertiary'))
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                  .backgroundColor($r('app.color.accent_dim'))
                  .borderRadius(10)
              }
              .width('100%')

              SpeedGauge({ cpm: this.cpm(), size: 156 })

              Row({ space: 8 }) {
                this.metric('练习时长', FormatUtils.formatDurationCn(this.practice.durationMs))
                this.metric('有效字数', `${this.practice.charCount}`)
                this.metric('开始时间', FormatUtils.formatTime(this.practice.startedAt))
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(16)
            .border({ width: 1, color: $r('app.color.border_subtle') })
            .alignItems(HorizontalAlign.Center)

            Column({ space: 10 }) {
              Row() {
                Text('录音回放')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text(this.hasRecord ? (this.loading ? '加载中…' : (this.loaded ? '已就绪' : '待加载')) : '无录音')
                  .fontSize(11)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .width('100%')

              if (this.hasRecord) {
                Row({ space: 12 }) {
                  Button(this.playing ? '暂停' : '播放')
                    .fontSize(13)
                    .fontColor('#0F1117')
                    .backgroundColor($r('app.color.accent'))
                    .width(72)
                    .height(40)
                    .borderRadius(20)
                    .onClick(() => {
                      this.togglePlay();
                    })

                  Slider({
                    value: this.positionMs,
                    min: 0,
                    max: this.audioDurationMs > 0 ? this.audioDurationMs : 1,
                    step: 100,
                    style: SliderStyle.OutSet
                  })
                    .layoutWeight(1)
                    .enabled(this.loaded)
                    .selectedColor($r('app.color.accent'))
                    .trackColor($r('app.color.border_subtle'))
                    .blockColor($r('app.color.accent'))
                    .onChange((value: number, mode: SliderChangeMode) => {
                      this.positionMs = value;
                      if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                        this.player.seek(value);
                      }
                    })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text(FormatUtils.formatDuration(this.positionMs))
                    .fontSize(11)
                    .fontColor($r('app.color.text_tertiary'))
                  Blank()
                  Text(FormatUtils.formatDuration(this.audioDurationMs))
                    .fontSize(11)
                    .fontColor($r('app.color.text_tertiary'))
                }
                .width('100%')
              } else {
                Text('本场练习未开启录音，只有时长与语速数据。')
                  .fontSize(12)
                  .fontColor($r('app.color.text_tertiary'))
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(16)
            .border({ width: 1, color: $r('app.color.border_subtle') })

            Column({ space: 10 }) {
              Text('练习备注')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))

              TextArea({ text: this.noteInput, placeholder: '记录这次练习的感受、卡壳的句子或下次的改进目标' })
                .fontSize(13)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .caretColor($r('app.color.accent'))
                .backgroundColor($r('app.color.bg_surface'))
                .border({ width: 1, color: $r('app.color.border_subtle') })
                .borderRadius(10)
                .height(96)
                .padding(12)
                .onChange((value: string) => {
                  this.noteInput = value;
                })

              Row() {
                Blank()
                Button(this.savingNote ? '保存中…' : '保存备注')
                  .fontSize(13)
                  .fontColor('#0F1117')
                  .backgroundColor($r('app.color.accent'))
                  .height(36)
                  .borderRadius(18)
                  .onClick(() => {
                    this.saveNote();
                  })
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(16)
            .border({ width: 1, color: $r('app.color.border_subtle') })

            Column({ space: 6 }) {
              Text(`开始时间：${FormatUtils.formatDateTime(this.practice.startedAt)}`)
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
              Text(this.cpm() > 0
                ? `平均语速：${SpeedAnalyzer.formatSpeed(this.cpm())}（${SpeedAnalyzer.rate(this.cpm()).hint}）`
                : '平均语速：本场时长过短，暂无有效语速数据')
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding({ left: 4, right: 4, bottom: 8 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 8, bottom: 28 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
