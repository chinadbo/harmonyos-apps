import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RecordInput } from '../components/RecordInput';
import { BpService } from '../service/BpService';
import { BpGrader, GradeResult } from '../service/BpGrader';
import { BpRecord } from '../model/BpRecord';
import { DateUtil } from '../common/DateUtil';
import { Theme } from '../common/Theme';

@Entry
@Component
struct BpRecordPage {
  @State systolicText: string = '';
  @State diastolicText: string = '';
  @State heartText: string = '';
  @State noteText: string = '';
  @State measureTs: number = Date.now();
  @State saving: boolean = false;

  private previewValid(): boolean {
    const sys: number = Number.parseInt(this.systolicText, 10);
    const dia: number = Number.parseInt(this.diastolicText, 10);
    return !Number.isNaN(sys) && sys > 0 && !Number.isNaN(dia) && dia > 0;
  }

  private previewColor(): string {
    if (!this.previewValid()) {
      return Theme.textMuted;
    }
    const grade: GradeResult =
      BpGrader.grade(Number.parseInt(this.systolicText, 10), Number.parseInt(this.diastolicText, 10));
    return grade.color;
  }

  private previewLabel(): string {
    if (!this.previewValid()) {
      return '录入后自动分级';
    }
    const grade: GradeResult =
      BpGrader.grade(Number.parseInt(this.systolicText, 10), Number.parseInt(this.diastolicText, 10));
    return grade.label;
  }

  private openDatePicker(): void {
    DatePickerDialog.show({
      start: new Date(2020, 0, 1),
      end: new Date(2100, 11, 31),
      selected: new Date(this.measureTs),
      onDateAccept: (value: Date) => {
        const current: Date = new Date(this.measureTs);
        this.measureTs = DateUtil.combine(value, current.getHours(), current.getMinutes());
      }
    });
  }

  private openTimePicker(): void {
    TimePickerDialog.show({
      selected: new Date(this.measureTs),
      useMilitaryTime: true,
      onAccept: (value: TimePickerResult) => {
        const current: Date = new Date(this.measureTs);
        this.measureTs = DateUtil.combine(current, value.hour, value.minute);
      }
    });
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return;
    }
    const sys: number = Number.parseInt(this.systolicText, 10);
    const dia: number = Number.parseInt(this.diastolicText, 10);
    if (Number.isNaN(sys) || sys < 50 || sys > 300) {
      promptAction.showToast({ message: '收缩压需在 50 - 300 之间' });
      return;
    }
    if (Number.isNaN(dia) || dia < 30 || dia > 200) {
      promptAction.showToast({ message: '舒张压需在 30 - 200 之间' });
      return;
    }
    if (sys <= dia) {
      promptAction.showToast({ message: '收缩压应高于舒张压' });
      return;
    }
    let hr: number = 0;
    if (this.heartText.length > 0) {
      hr = Number.parseInt(this.heartText, 10);
      if (Number.isNaN(hr) || hr < 30 || hr > 220) {
        promptAction.showToast({ message: '心率需在 30 - 220 之间' });
        return;
      }
    }
    this.saving = true;
    try {
      const record: BpRecord = {
        id: 0,
        systolic: sys,
        diastolic: dia,
        heartRate: hr,
        measureTime: this.measureTs,
        note: this.noteText,
        createdAt: Date.now()
      };
      await BpService.add(record);
      AppStorage.SetOrCreate('todayRecorded', 1);
      promptAction.showToast({ message: '血压记录已保存' });
      router.back();
    } catch (err) {
      const e = err as Error;
      console.error(`[BpRecordPage] save failed: ${e.message}`);
      promptAction.showToast({ message: '保存失败，请重试' });
    } finally {
      this.saving = false;
    }
  }

  @Builder
  Header() {
    Row({ space: 10 }) {
      Text('‹')
        .fontSize(30)
        .fontColor(Theme.primary)
        .onClick(() => {
          router.back();
        })
      Column({ space: 2 }) {
        Text('记录血压')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.textPrimary)
        Text('按 AHA 标准自动分级')
          .fontSize(11)
          .fontColor(Theme.textMuted)
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height(58)
    .padding({ left: 14, right: 16 })
    .backgroundColor(Theme.card)
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column({ space: 14 }) {
          Row({ space: 10 }) {
            Circle({ width: 10, height: 10 })
              .fill(this.previewColor())
            Text(this.previewLabel())
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.previewColor())
            Blank()
            if (this.previewValid()) {
              Text('自动分级')
                .fontSize(11)
                .fontColor(Theme.textMuted)
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(12)

          Column() {
            RecordInput({ label: '收缩压', unit: 'mmHg', placeholder: '如 120', value: $systolicText })
            Divider().color(Theme.divider)
            RecordInput({ label: '舒张压', unit: 'mmHg', placeholder: '如 80', value: $diastolicText })
            Divider().color(Theme.divider)
            RecordInput({ label: '心率', unit: '次/分', placeholder: '可选', value: $heartText })
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .backgroundColor(Theme.card)
          .borderRadius(14)

          Column({ space: 12 }) {
            Row() {
              Text('测量时间')
                .fontSize(15)
                .fontColor(Theme.textPrimary)
              Blank()
              Text(DateUtil.formatDateTime(this.measureTs))
                .fontSize(14)
                .fontColor(Theme.primary)
            }
            .width('100%')
            Row({ space: 12 }) {
              Button('选择日期')
                .fontSize(14)
                .fontColor(Theme.primary)
                .backgroundColor('#F3F4F6')
                .layoutWeight(1)
                .onClick(() => {
                  this.openDatePicker();
                })
              Button('选择时间')
                .fontSize(14)
                .fontColor(Theme.primary)
                .backgroundColor('#F3F4F6')
                .layoutWeight(1)
                .onClick(() => {
                  this.openTimePicker();
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(14)

          Column({ space: 8 }) {
            Text('备注')
              .fontSize(15)
              .fontColor(Theme.textPrimary)
            TextArea({ text: this.noteText, placeholder: '可选，如测量前是否运动、服药等' })
              .height(80)
              .fontSize(14)
              .backgroundColor('#F3F4F6')
              .borderRadius(10)
              .onChange((value: string) => {
                this.noteText = value;
              })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(14)

          Button(this.saving ? '保存中…' : '保存记录')
            .width('100%')
            .height(50)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .backgroundColor(Theme.bpColor)
            .enabled(!this.saving)
            .margin({ top: 4 })
            .onClick(() => {
              this.save();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 40 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.bg)
  }
}
