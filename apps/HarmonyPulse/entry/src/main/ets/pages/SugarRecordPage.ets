import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RecordInput } from '../components/RecordInput';
import { SugarService } from '../service/SugarService';
import {
  SugarRecord,
  SUGAR_PHASE_OPTIONS,
  sugarPhaseLabel,
  sugarPhaseRangeText,
  isSugarInRange
} from '../model/SugarRecord';
import { DateUtil } from '../common/DateUtil';
import { Theme } from '../common/Theme';

@Entry
@Component
struct SugarRecordPage {
  @State valueText: string = '';
  @State phase: number = 0;
  @State noteText: string = '';
  @State measureTs: number = Date.now();
  @State saving: boolean = false;

  private valueNumber(): number {
    return Number.parseFloat(this.valueText);
  }

  private statusText(): string {
    const v: number = this.valueNumber();
    if (Number.isNaN(v) || v <= 0) {
      return '录入后显示参考判断';
    }
    if (isSugarInRange(v, this.phase)) {
      return '处于参考范围';
    }
    if (v < 3.9) {
      return '低于参考范围';
    }
    return '高于参考范围';
  }

  private statusColor(): string {
    const v: number = this.valueNumber();
    if (Number.isNaN(v) || v <= 0) {
      return Theme.textMuted;
    }
    if (isSugarInRange(v, this.phase)) {
      return Theme.success;
    }
    return v < 3.9 ? Theme.danger : Theme.warning;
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
    const v: number = this.valueNumber();
    if (Number.isNaN(v) || v <= 0 || v > 40) {
      promptAction.showToast({ message: '血糖值需在 0 - 40 mmol/L 之间' });
      return;
    }
    this.saving = true;
    try {
      const record: SugarRecord = {
        id: 0,
        value: Math.round(v * 10) / 10,
        phase: this.phase,
        measureTime: this.measureTs,
        note: this.noteText,
        createdAt: Date.now()
      };
      await SugarService.add(record);
      AppStorage.SetOrCreate('todayRecorded', 1);
      promptAction.showToast({ message: '血糖记录已保存' });
      router.back();
    } catch (err) {
      const e = err as Error;
      console.error(`[SugarRecordPage] save failed: ${e.message}`);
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
        Text('记录血糖')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.textPrimary)
        Text('按测量时点记录')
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

  @Builder
  PhaseChip(index: number) {
    Text(sugarPhaseLabel(index))
      .fontSize(13)
      .fontColor(this.phase === index ? Color.White : Theme.textSecondary)
      .backgroundColor(this.phase === index ? Theme.sugarColor : '#F3F4F6')
      .borderRadius(16)
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .margin({ right: 8, bottom: 8 })
      .onClick(() => {
        this.phase = index;
      })
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column({ space: 14 }) {
          Row({ space: 10 }) {
            Circle({ width: 10, height: 10 })
              .fill(this.statusColor())
            Text(this.statusText())
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.statusColor())
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(12)

          Column({ space: 10 }) {
            Text('测量时点')
              .fontSize(15)
              .fontColor(Theme.textPrimary)
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(SUGAR_PHASE_OPTIONS, (item: number) => {
                this.PhaseChip(item)
              }, (item: number) => `phase-${item}`)
            }
            .width('100%')
            Text(sugarPhaseRangeText(this.phase))
              .fontSize(11)
              .fontColor(Theme.textMuted)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(14)

          Column() {
            RecordInput({
              label: '血糖值',
              unit: 'mmol/L',
              placeholder: '如 5.6',
              decimal: true,
              value: $valueText
            })
          }
          .width('100%')
          .padding({ left: 14, right: 14 })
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
            TextArea({ text: this.noteText, placeholder: '可选，如饮食内容' })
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
            .backgroundColor(Theme.sugarColor)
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
