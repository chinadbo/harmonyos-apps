import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RemindService } from '../service/RemindService';
import { ExportService } from '../service/ExportService';
import { BpService } from '../service/BpService';
import { SugarService } from '../service/SugarService';
import { WeightService } from '../service/WeightService';
import { DateUtil } from '../common/DateUtil';
import { Theme } from '../common/Theme';

@Entry
@Component
struct SettingsPage {
  @State reminderEnabled: boolean = false;
  @State reminderTime: string = '08:00';
  @State weightUnit: string = 'kg';
  @State notificationEnabled: boolean = false;
  @State clearing: boolean = false;

  aboutToAppear(): void {
    this.loadSettings();
  }

  private async loadSettings(): Promise<void> {
    try {
      this.reminderEnabled = await RemindService.isReminderEnabled();
      this.reminderTime = await RemindService.getReminderTime();
      this.weightUnit = await RemindService.getWeightUnit();
      this.notificationEnabled = await RemindService.isNotificationEnabled();
    } catch (err) {
      const e = err as Error;
      console.error(`[SettingsPage] loadSettings failed: ${e.message}`);
    }
  }

  private async onToggleReminder(isOn: boolean): Promise<void> {
    try {
      if (isOn) {
        const granted: boolean = await RemindService.requestPermission();
        if (!granted) {
          this.reminderEnabled = false;
          promptAction.showToast({ message: '未获得通知权限，请在系统设置中允许通知' });
          return;
        }
      }
      await RemindService.setReminderEnabled(isOn);
      this.reminderEnabled = isOn;
      this.notificationEnabled = await RemindService.isNotificationEnabled();
      promptAction.showToast({ message: isOn ? '已开启每日提醒' : '已关闭每日提醒' });
    } catch (err) {
      const e = err as Error;
      console.error(`[SettingsPage] toggle reminder failed: ${e.message}`);
      this.reminderEnabled = !isOn;
      promptAction.showToast({ message: '设置失败，请重试' });
    }
  }

  private openTimePicker(): void {
    const parts: string[] = this.reminderTime.split(':');
    const hour: number = parts.length > 0 ? Number(parts[0]) : 8;
    const minute: number = parts.length > 1 ? Number(parts[1]) : 0;
    const selected: Date = new Date();
    selected.setHours(hour, minute, 0, 0);
    TimePickerDialog.show({
      selected: selected,
      useMilitaryTime: true,
      onAccept: (value: TimePickerResult) => {
        const time: string = `${DateUtil.pad2(value.hour)}:${DateUtil.pad2(value.minute)}`;
        this.saveReminderTime(time);
      }
    });
  }

  private async saveReminderTime(time: string): Promise<void> {
    try {
      await RemindService.setReminderTime(time);
      this.reminderTime = time;
      promptAction.showToast({ message: '提醒时间已更新' });
    } catch (err) {
      const e = err as Error;
      console.error(`[SettingsPage] saveReminderTime failed: ${e.message}`);
      promptAction.showToast({ message: '保存失败，请重试' });
    }
  }

  private async setUnit(unit: string): Promise<void> {
    try {
      await RemindService.setWeightUnit(unit);
      this.weightUnit = unit;
      promptAction.showToast({ message: unit === 'lb' ? '已切换为磅' : '已切换为千克' });
    } catch (err) {
      const e = err as Error;
      console.error(`[SettingsPage] setUnit failed: ${e.message}`);
      promptAction.showToast({ message: '切换失败，请重试' });
    }
  }

  private async copySummary(): Promise<void> {
    try {
      const ok: boolean = await ExportService.copySummary(this.weightUnit);
      promptAction.showToast({ message: ok ? '汇总已复制到剪贴板' : '暂无可导出的记录' });
    } catch (err) {
      const e = err as Error;
      console.error(`[SettingsPage] copySummary failed: ${e.message}`);
      promptAction.showToast({ message: '复制失败，请重试' });
    }
  }

  private confirmClear(): void {
    AlertDialog.show({
      title: '清空全部数据',
      message: '此操作不可恢复，将删除全部血压、血糖、体重记录，确定继续吗？',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '清空',
        fontColor: Theme.danger,
        action: () => {
          this.clearAll();
        }
      }
    });
  }

  private async clearAll(): Promise<void> {
    if (this.clearing) {
      return;
    }
    this.clearing = true;
    try {
      await BpService.clearAll();
      await SugarService.clearAll();
      await WeightService.clearAll();
      AppStorage.SetOrCreate('streakDays', 0);
      AppStorage.SetOrCreate('todayRecorded', 0);
      promptAction.showToast({ message: '数据已全部清空' });
    } catch (err) {
      const e = err as Error;
      console.error(`[SettingsPage] clearAll failed: ${e.message}`);
      promptAction.showToast({ message: '清空失败，请重试' });
    } finally {
      this.clearing = false;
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
      Text('设置')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.textPrimary)
    }
    .width('100%')
    .height(58)
    .padding({ left: 14, right: 16 })
    .backgroundColor(Theme.card)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  UnitChip(unit: string, label: string) {
    Text(label)
      .fontSize(13)
      .fontColor(this.weightUnit === unit ? Color.White : Theme.textSecondary)
      .backgroundColor(this.weightUnit === unit ? Theme.primary : '#F3F4F6')
      .borderRadius(16)
      .padding({ left: 20, right: 20, top: 7, bottom: 7 })
      .margin({ right: 10 })
      .onClick(() => {
        this.setUnit(unit);
      })
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column({ space: 14 }) {
          // Reminder
          Column() {
            Row() {
              Column({ space: 2 }) {
                Text('每日测量提醒')
                  .fontSize(15)
                  .fontColor(Theme.textPrimary)
                Text(this.notificationEnabled ? '通知权限已开启' : '开启时需授权通知')
                  .fontSize(11)
                  .fontColor(Theme.textMuted)
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.reminderEnabled })
                .selectedColor(Theme.primary)
                .onChange((isOn: boolean) => {
                  this.onToggleReminder(isOn);
                })
            }
            .width('100%')
            .padding({ top: 12, bottom: 12 })
            Divider().color(Theme.divider)
            Row() {
              Text('提醒时间')
                .fontSize(15)
                .fontColor(Theme.textPrimary)
              Blank()
              Text(this.reminderTime)
                .fontSize(15)
                .fontColor(Theme.primary)
              Text('›')
                .fontSize(18)
                .fontColor(Theme.textMuted)
                .margin({ left: 6 })
            }
            .width('100%')
            .padding({ top: 14, bottom: 14 })
            .onClick(() => {
              this.openTimePicker();
            })
          }
          .width('100%')
          .padding({ left: 14, right: 14 })
          .backgroundColor(Theme.card)
          .borderRadius(14)

          // Weight unit
          Column({ space: 10 }) {
            Text('体重单位')
              .fontSize(15)
              .fontColor(Theme.textPrimary)
            Row() {
              this.UnitChip('kg', '千克 kg')
              this.UnitChip('lb', '磅 lb')
            }
            .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(14)

          // Data actions
          Column() {
            Row() {
              Column({ space: 2 }) {
                Text('复制就诊汇总')
                  .fontSize(15)
                  .fontColor(Theme.textPrimary)
                Text('生成最近 20 条记录文本并复制')
                  .fontSize(11)
                  .fontColor(Theme.textMuted)
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Text('›')
                .fontSize(18)
                .fontColor(Theme.textMuted)
            }
            .width('100%')
            .padding({ top: 14, bottom: 14 })
            .onClick(() => {
              this.copySummary();
            })
            Divider().color(Theme.divider)
            Row() {
              Column({ space: 2 }) {
                Text('清空全部数据')
                  .fontSize(15)
                  .fontColor(Theme.danger)
                Text('删除本机所有健康记录')
                  .fontSize(11)
                  .fontColor(Theme.textMuted)
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Text('›')
                .fontSize(18)
                .fontColor(Theme.textMuted)
            }
            .width('100%')
            .padding({ top: 14, bottom: 14 })
            .onClick(() => {
              this.confirmClear();
            })
          }
          .width('100%')
          .padding({ left: 14, right: 14 })
          .backgroundColor(Theme.card)
          .borderRadius(14)

          // Privacy statement
          Column({ space: 8 }) {
            Text('隐私声明')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(Theme.textPrimary)
            Text('HarmonyPulse 为完全离线应用。您录入的血压、血糖、体重数据仅保存在本机数据库中，不会上传、联网或分享给任何第三方。')
              .fontSize(12)
              .fontColor(Theme.textSecondary)
              .lineHeight(19)
            Text('· 不收集任何个人身份、位置或设备信息')
              .fontSize(12)
              .fontColor(Theme.textSecondary)
              .lineHeight(19)
            Text('· 清单零权限，仅在开启提醒时于运行时请求通知权限')
              .fontSize(12)
              .fontColor(Theme.textSecondary)
              .lineHeight(19)
            Text('· 可随时删除单条记录或在设置中清空全部数据')
              .fontSize(12)
              .fontColor(Theme.textSecondary)
              .lineHeight(19)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .backgroundColor(Theme.card)
          .borderRadius(14)

          // About
          Column({ space: 6 }) {
            Text('HarmonyPulse 1.0.0')
              .fontSize(14)
              .fontColor(Theme.textPrimary)
            Text('血压 · 血糖 · 体重健康记录')
              .fontSize(12)
              .fontColor(Theme.textMuted)
            Text('数据仅供就医参考，不作为诊断依据。')
              .fontSize(11)
              .fontColor(Theme.textMuted)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding(16)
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
