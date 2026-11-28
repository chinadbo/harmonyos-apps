import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { Database } from '../model/Database';
import { DEFAULT_SETTINGS, GoalService, UserSettings } from '../service/GoalService';
import { NotifyService } from '../service/NotifyService';

@Entry
@Component
struct SettingsPage {
  @State settings: UserSettings = {
    dailyMinutes: 10,
    dailySessions: 3,
    reminderEnabled: false,
    reminderHour: 20,
    reminderMinute: 0,
    soundEnabled: true
  };
  @State streakDays: number = 0;
  @State notifyEnabled: boolean = false;

  aboutToAppear(): void {
    this.load();
  }

  onPageShow(): void {
    this.load();
  }

  private context(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private async load(): Promise<void> {
    try {
      const context: common.UIAbilityContext = this.context();
      await Database.getInstance().init(context);
      const settings: UserSettings = await GoalService.getSettings(context);
      const streak: number = await GoalService.getStreak(context);
      const notifyEnabled: boolean = await NotifyService.isEnabled();
      this.settings = settings;
      this.streakDays = streak;
      this.notifyEnabled = notifyEnabled;
      AppStorage.setOrCreate('goalSessions', settings.dailySessions);
      AppStorage.setOrCreate('goalMinutes', settings.dailyMinutes);
      AppStorage.setOrCreate('streakDays', streak);
    } catch (err) {
      console.error(`Load settings failed: ${JSON.stringify(err)}`);
    }
  }

  private cloneSettings(): UserSettings {
    const source: UserSettings = this.settings;
    const copy: UserSettings = {
      dailyMinutes: source.dailyMinutes,
      dailySessions: source.dailySessions,
      reminderEnabled: source.reminderEnabled,
      reminderHour: source.reminderHour,
      reminderMinute: source.reminderMinute,
      soundEnabled: source.soundEnabled
    };
    return copy;
  }

  private applySettings(next: UserSettings): void {
    this.settings = next;
    AppStorage.setOrCreate('goalSessions', next.dailySessions);
    AppStorage.setOrCreate('goalMinutes', next.dailyMinutes);
    this.persist(next);
  }

  private async persist(next: UserSettings): Promise<void> {
    try {
      await GoalService.saveSettings(this.context(), next);
    } catch (err) {
      console.error(`Save settings failed: ${JSON.stringify(err)}`);
    }
  }

  private setMinutes(delta: number): void {
    const next: UserSettings = this.cloneSettings();
    next.dailyMinutes = Math.max(0, Math.min(180, next.dailyMinutes + delta));
    this.applySettings(next);
  }

  private setSessions(delta: number): void {
    const next: UserSettings = this.cloneSettings();
    next.dailySessions = Math.max(1, Math.min(20, next.dailySessions + delta));
    this.applySettings(next);
  }

  private async toggleReminder(isOn: boolean): Promise<void> {
    try {
      if (isOn) {
        let enabled: boolean = await NotifyService.isEnabled();
        if (!enabled) {
          enabled = await NotifyService.requestEnable(this.context());
        }
        this.notifyEnabled = enabled;
        if (!enabled) {
          promptAction.showToast({ message: '系统通知未开启，无法发送每日提醒' });
          const off: UserSettings = this.cloneSettings();
          off.reminderEnabled = false;
          this.applySettings(off);
          return;
        }
      }
      const next: UserSettings = this.cloneSettings();
      next.reminderEnabled = isOn;
      this.applySettings(next);
    } catch (err) {
      console.error(`Toggle reminder failed: ${JSON.stringify(err)}`);
    }
  }

  private setSound(isOn: boolean): void {
    const next: UserSettings = this.cloneSettings();
    next.soundEnabled = isOn;
    this.applySettings(next);
  }

  private updateReminderTime(hour: number, minute: number): void {
    const next: UserSettings = this.cloneSettings();
    next.reminderHour = hour;
    next.reminderMinute = minute;
    this.applySettings(next);
  }

  private async enableNotify(): Promise<void> {
    const enabled: boolean = await NotifyService.requestEnable(this.context());
    this.notifyEnabled = enabled;
    promptAction.showToast({ message: enabled ? '系统通知已开启' : '未获得通知权限，请到系统设置中允许' });
  }

  private async clearData(): Promise<void> {
    try {
      const context: common.UIAbilityContext = this.context();
      const db: Database = Database.getInstance();
      await db.init(context);
      await db.clearAll();
      await GoalService.reset(context);
      const def: UserSettings = {
        dailyMinutes: DEFAULT_SETTINGS.dailyMinutes,
        dailySessions: DEFAULT_SETTINGS.dailySessions,
        reminderEnabled: DEFAULT_SETTINGS.reminderEnabled,
        reminderHour: DEFAULT_SETTINGS.reminderHour,
        reminderMinute: DEFAULT_SETTINGS.reminderMinute,
        soundEnabled: DEFAULT_SETTINGS.soundEnabled
      };
      this.settings = def;
      this.streakDays = 0;
      AppStorage.setOrCreate('goalSessions', def.dailySessions);
      AppStorage.setOrCreate('goalMinutes', def.dailyMinutes);
      AppStorage.setOrCreate('streakDays', 0);
      promptAction.showToast({ message: '全部数据已清除' });
    } catch (err) {
      console.error(`Clear data failed: ${JSON.stringify(err)}`);
    }
  }

  private reminderDate(): Date {
    const d: Date = new Date();
    d.setHours(this.settings.reminderHour, this.settings.reminderMinute, 0, 0);
    return d;
  }

  private pad(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }

  @Builder
  stepButton(text: string, danger: boolean, onTap: () => void) {
    Text(text)
      .fontSize(20)
      .fontColor(danger ? '#DC2626' : '#6366F1')
      .width(36)
      .height(36)
      .textAlign(TextAlign.Center)
      .backgroundColor(danger ? '#FEE2E2' : '#EEF2FF')
      .borderRadius(10)
      .onClick(onTap)
  }

  @Builder
  stepperRow(label: string, desc: string, value: string, onMinus: () => void, onPlus: () => void) {
    Row() {
      Column() {
        Text(label)
          .fontSize(14)
          .fontColor('#0F172A')
        Text(desc)
          .fontSize(10)
          .fontColor('#94A3B8')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      this.stepButton('−', false, onMinus)
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#0F172A')
        .width(64)
        .textAlign(TextAlign.Center)
      this.stepButton('+', false, onPlus)
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(30)
          .fontColor('#0F172A')
          .width(40)
          .onClick(() => {
            router.back();
          })
        Text('设置')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0F172A')
        Blank()
      }
      .width('100%')
      .height(52)
      .padding({ left: 12, right: 16 })
      .backgroundColor('#F5F7FB')

      Scroll() {
        Column() {
          Column() {
            Row() {
              Text('每日目标')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0F172A')
              Blank()
              Text(`连续 ${this.streakDays} 天`)
                .fontSize(11)
                .fontColor('#EA580C')
            }
            .width('100%')
            .margin({ bottom: 4 })

            this.stepperRow('每日练习次数', '建议每天至少完成 3 次测试', `${this.settings.dailySessions} 次`,
              () => {
                this.setSessions(-1);
              },
              () => {
                this.setSessions(1);
              })

            Divider().color('#F1F5F9')

            this.stepperRow('每日练习时长', '以分钟为单位的目标时长', `${this.settings.dailyMinutes} 分钟`,
              () => {
                this.setMinutes(-5);
              },
              () => {
                this.setMinutes(5);
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 8 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            Row() {
              Column() {
                Text('每日练习提醒')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#0F172A')
                Text('到点后打开 App 会收到本地通知')
                  .fontSize(10)
                  .fontColor('#94A3B8')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.settings.reminderEnabled })
                .selectedColor('#6366F1')
                .onChange((isOn: boolean) => {
                  this.toggleReminder(isOn);
                })
            }
            .width('100%')

            if (this.settings.reminderEnabled) {
              Row() {
                Text('提醒时间')
                  .fontSize(13)
                  .fontColor('#475569')
                Blank()
                Text(`${this.pad(this.settings.reminderHour)}:${this.pad(this.settings.reminderMinute)}`)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#6366F1')
              }
              .width('100%')
              .margin({ top: 8 })

              TimePicker({ selected: this.reminderDate() })
                .useMilitaryTime(true)
                .width('100%')
                .onChange((value: TimePickerResult) => {
                  this.updateReminderTime(value.hour, value.minute);
                })
            }

            Row() {
              Text(this.notifyEnabled ? '系统通知：已开启' : '系统通知：未开启')
                .fontSize(11)
                .fontColor(this.notifyEnabled ? '#16A34A' : '#DC2626')
              Blank()
              if (!this.notifyEnabled) {
                Text('去开启')
                  .fontSize(12)
                  .fontColor('#6366F1')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor('#EEF2FF')
                  .borderRadius(10)
                  .onClick(() => {
                    this.enableNotify();
                  })
              }
            }
            .width('100%')
            .margin({ top: 10 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            Row() {
              Column() {
                Text('声音反馈')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#0F172A')
                Text('记录声音偏好，跟随输入法提示音')
                  .fontSize(10)
                  .fontColor('#94A3B8')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.settings.soundEnabled })
                .selectedColor('#6366F1')
                .onChange((isOn: boolean) => {
                  this.setSound(isOn);
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            Text('数据与隐私')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#0F172A')
            Text('所有测试记录、错键统计与课程进度仅保存在本机 RDB 与 Preferences 中，App 不联网、不上传任何数据。')
              .fontSize(11)
              .fontColor('#64748B')
              .lineHeight(18)
              .margin({ top: 6 })

            Row() {
              Text('清除全部数据')
                .fontSize(14)
                .fontColor('#DC2626')
              Blank()
              Text('›')
                .fontSize(18)
                .fontColor('#CBD5E1')
            }
            .width('100%')
            .padding({ top: 14, bottom: 10 })
            .onClick(() => {
              AlertDialog.show({
                title: '清除全部数据',
                message: '将删除所有测试记录、错键统计、课程进度与偏好设置，此操作不可恢复。',
                primaryButton: {
                  value: '取消',
                  action: () => {
                  }
                },
                secondaryButton: {
                  value: '确认清除',
                  fontColor: '#DC2626',
                  action: () => {
                    this.clearData();
                  }
                }
              });
            })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12 })
          .alignItems(HorizontalAlign.Start)

          Text('HarmonyType 1.0.0 · HarmonyOS API 12 · 数据仅本地存储')
            .fontSize(10)
            .fontColor('#94A3B8')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 16, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FB')
  }
}
