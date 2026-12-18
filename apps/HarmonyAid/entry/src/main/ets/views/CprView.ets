import promptAction from '@ohos.promptAction';
import { CPR_TARGET_LABELS, CPR_TARGET_HINTS } from '../model/Enums';
import { DrillLog } from '../model/DrillLog';
import { DrillDao } from '../db/DrillDao';
import { Settings } from '../service/Settings';
import { VibratorService } from '../service/VibratorService';
import { cycleOf, bpmAdvise } from '../util/CprUtil';
import { todayStr, nowHHmm, formatDuration } from '../util/DateUtil';
import { PulseCanvas } from '../components/PulseCanvas';

@Component
export struct CprView {
  @Link @Watch('onRefresh') refreshTick: number;
  @Link @Watch('onTabChange') tabIndex: number;

  @State targetIdx: number = 0;
  @State bpm: number = 110;
  @State running: boolean = false;
  @State pressCount: number = 0;
  @State cycleCount: number = 0;
  @State elapsedSec: number = 0;
  @State phase: string = 'idle';
  @State hintText: string = '';
  @State pulseCount: number = 0;

  private timerId: number = -1;
  private anchorMs: number = 0;
  private beatIdx: number = 0;
  private secTimerId: number = -1;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  onTabChange(): void {
    if (this.tabIndex !== 2 && this.running) {
      this.stop();
    }
  }

  aboutToDisappear(): void {
    this.stop();
  }

  load(): void {
    try {
      this.bpm = Settings.getNumber('default_bpm', 110);
    } catch (err) {
      console.error('[CprView] load: ' + JSON.stringify(err));
    }
  }

  private tick(): void {
    const now: number = Date.now();
    this.beatIdx++;
    this.onBeat();
    const nextAt: number = this.anchorMs + this.beatIdx * (60000 / this.bpm);
    const delay: number = Math.max(10, nextAt - now);
    this.timerId = setTimeout(() => {
      this.tick();
    }, delay);
  }

  start(): void {
    if (this.running) {
      return;
    }
    this.pressCount = 0;
    this.cycleCount = 0;
    this.elapsedSec = 0;
    this.beatIdx = 0;
    this.anchorMs = Date.now();
    this.running = true;
    this.phase = 'compress';
    this.hintText = '开始按压，跟着节拍';
    this.tick();
    this.secTimerId = setInterval(() => {
      this.elapsedSec++;
    }, 1000);
  }

  stop(): void {
    clearTimeout(this.timerId);
    clearInterval(this.secTimerId);
    this.timerId = -1;
    this.secTimerId = -1;
    this.running = false;
    this.phase = 'idle';
  }

  onBeat(): void {
    this.pulseCount++;
    VibratorService.tap();
    this.pressCount++;
    if (this.pressCount % 30 === 0) {
      this.phase = 'breath';
      this.cycleCount = cycleOf(this.pressCount);
      this.hintText = '第 ' + this.cycleCount + ' 循环：2 次人工呼吸（约 10 秒）';
      if (this.cycleCount > 0 && this.cycleCount % 5 === 0) {
        this.hintText = this.hintText + '，已近 2 分钟，检查反应';
      }
    } else {
      this.phase = 'compress';
      this.hintText = this.pressCount === 0 ? '开始按压' : '继续按压（' + (30 - this.pressCount % 30) + ' 次后吹气）';
    }
  }

  async finish(): Promise<void> {
    try {
      this.stop();
      if (this.pressCount > 0) {
        const log: DrillLog = new DrillLog(0, this.targetIdx, this.bpm, this.elapsedSec,
          this.pressCount, this.cycleCount, todayStr(), nowHHmm());
        const dao: DrillDao = new DrillDao();
        await dao.insertLog(log);
        promptAction.showToast({ message: '已记录演练' });
        this.pressCount = 0;
        this.cycleCount = 0;
        this.elapsedSec = 0;
        this.hintText = '';
      }
    } catch (err) {
      console.error('[CprView] finish: ' + JSON.stringify(err));
      promptAction.showToast({ message: '记录演练失败' });
    }
  }

  private selectTarget(idx: number): void {
    if (this.targetIdx === idx) {
      return;
    }
    this.stop();
    this.pressCount = 0;
    this.cycleCount = 0;
    this.elapsedSec = 0;
    this.hintText = '';
    this.targetIdx = idx;
  }

  private changeBpm(delta: number): void {
    if (this.running) {
      promptAction.showToast({ message: '运行中不可调整 BPM' });
      return;
    }
    const next: number = this.bpm + delta;
    if (next < 100 || next > 120) {
      return;
    }
    this.bpm = next;
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        Row() {
          Text('CPR 节拍器')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .layoutWeight(1)
          Text('❤️')
            .fontSize(26)
        }
        .width('100%')
        .margin({ top: 16 })
        .alignItems(VerticalAlign.Center)

        Row({ space: 8 }) {
          ForEach(CPR_TARGET_LABELS, (label: string, idx: number) => {
            Text(label)
              .fontSize(13)
              .fontColor(this.targetIdx === idx ? '#FFFFFF' : '#7A828C')
              .backgroundColor(this.targetIdx === idx ? '#3B6FB6' : '#FFFFFF')
              .padding({ top: 7, bottom: 7, left: 16, right: 16 })
              .borderRadius(16)
              .onClick(() => {
                this.selectTarget(idx);
              })
          }, (label: string, idx: number) => 'target-' + idx + '-' + label)
        }
        .width('100%')

        Text(CPR_TARGET_HINTS[this.targetIdx])
          .fontSize(12)
          .fontColor('#7A828C')
          .width('100%')
          .lineHeight(18)

        PulseCanvas({ pulse: this.pulseCount, active: this.running, color: '#E5484D' })

        Text('' + this.pressCount)
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor('#E5484D')

        Text('累计按压')
          .fontSize(13)
          .fontColor('#7A828C')

        Row() {
          Column({ space: 4 }) {
            Text('' + this.cycleCount)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
            Text('已完成循环')
              .fontSize(12)
              .fontColor('#7A828C')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Column({ space: 4 }) {
            Text(formatDuration(this.elapsedSec))
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
            Text('时长')
              .fontSize(12)
              .fontColor('#7A828C')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 })
        .backgroundColor('#FFFFFF')
        .borderRadius(12)

        Row({ space: 12 }) {
          Text('-')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.bpm <= 100 ? '#C5CBD2' : '#3B6FB6')
            .width(44)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .onClick(() => {
              this.changeBpm(-5);
            })

          Text('BPM ' + this.bpm + ' · ' + bpmAdvise(this.bpm))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1B1F24')
            .textAlign(TextAlign.Center)
            .layoutWeight(1)

          Text('+')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.bpm >= 120 ? '#C5CBD2' : '#3B6FB6')
            .width(44)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .onClick(() => {
              this.changeBpm(5);
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        if (this.hintText !== '') {
          Text(this.hintText)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.phase === 'breath' ? '#8A5A00' : '#3B6FB6')
            .backgroundColor(this.phase === 'breath' ? '#FFF4DB' : '#E8F0FA')
            .padding({ top: 10, bottom: 10, left: 14, right: 14 })
            .borderRadius(8)
            .width('100%')
            .textAlign(TextAlign.Center)
        }

        Button(this.running ? '暂停' : '开始')
          .width('100%')
          .height(50)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .backgroundColor(this.running ? '#7A828C' : '#E5484D')
          .borderRadius(25)
          .onClick(() => {
            if (this.running) {
              this.stop();
            } else {
              this.start();
            }
          })

        if (this.pressCount > 0) {
          Button('结束并记录')
            .width('100%')
            .height(46)
            .fontSize(15)
            .fontColor('#3B6FB6')
            .backgroundColor('#FFFFFF')
            .borderRadius(23)
            .onClick(() => {
              this.finish();
            })
        }

        Text('仅用于节拍辅助，按压深度与手法请遵专业培训')
          .fontSize(11)
          .fontColor('#9AA3AD')
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 4, bottom: 8 })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
    .scrollBar(BarState.Off)
    .align(Alignment.Top)
  }
}
