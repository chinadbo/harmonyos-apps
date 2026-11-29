import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RecordInput } from '../components/RecordInput';
import { WeightService } from '../service/WeightService';
import { RemindService } from '../service/RemindService';
import { WeightRecord, displayToKg, weightUnitLabel } from '../model/WeightRecord';
import { DateUtil } from '../common/DateUtil';
import { Theme } from '../common/Theme';

@Entry
@Component
struct WeightRecordPage {
  @State valueText: string = '';
  @State noteText: string = '';
  @State measureTs: number = Date.now();
  @State weightUnit: string = 'kg';
  @State saving: boolean = false;

  aboutToAppear(): void {
    this.loadUnit();
  }

  private async loadUnit(): Promise<void> {
    try {
      this.weightUnit = await RemindService.getWeightUnit();
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightRecordPage] loadUnit failed: ${e.message}`);
    }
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
    const input: number = Number.parseFloat(this.valueText);
    if (Number.isNaN(input) || input <= 0) {
      promptAction.showToast({ message: '请输入有效的体重' });
      return;
    }
    const kg: number = displayToKg(input, this.weightUnit);
    if (kg < 20 || kg > 500) {
      promptAction.showToast({ message: '体重超出合理范围，请检查数值' });
      return;
    }
    this.saving = true;
    try {
      const record: WeightRecord = {
        id: 0,
        value: Math.round(kg * 10) / 10,
        measureTime: this.measureTs,
        note: this.noteText,
        createdAt: Date.now()
      };
      await WeightService.add(record);
      AppStorage.SetOrCreate('todayRecorded', 1);
      promptAction.showToast({ message: '体重记录已保存' });
      router.back();
    } catch (err) {
      const e = err as Error;
      console.error(`[WeightRecordPage] save failed: ${e.message}`);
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
        Text('记录体重')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.textPrimary)
        Text(`当前单位：${weightUnitLabel(this.weightUnit)}`)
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
          Column({ space: 4 }) {
            Text(weightUnitLabel(this.weightUnit) === 'kg' ? '以千克记录体重' : '以磅记录体重')
              .fontSize(14)
              .fontColor(Theme.textPrimary)
            Text('可在「我的 - 设置」中切换 kg / lb，保存时自动换算为 kg 存储')
              .fontSize(11)
              .fontColor(Theme.textMuted)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(12)

          Column() {
            RecordInput({
              label: '体重',
              unit: weightUnitLabel(this.weightUnit),
              placeholder: weightUnitLabel(this.weightUnit) === 'kg' ? '如 65.5' : '如 144.4',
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
            TextArea({ text: this.noteText, placeholder: '可选，如测量时段' })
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
            .backgroundColor(Theme.weightColor)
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
