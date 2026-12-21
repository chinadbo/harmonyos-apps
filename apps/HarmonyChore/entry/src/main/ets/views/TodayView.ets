import promptAction from '@ohos.promptAction';
import vibrator from '@ohos.vibrator';
import { Scheduler } from '../service/Scheduler';
import { RemindService } from '../service/RemindService';
import { MemberDao } from '../db/MemberDao';
import { ChoreLogDao } from '../db/ChoreLogDao';
import { Member } from '../model/Member';
import { ChoreLog } from '../model/ChoreLog';
import { DutyTask, taskKeyOf } from '../model/DutyTask';
import { DateUtil } from '../util/DateUtil';
import { MemberAvatar } from '../components/MemberAvatar';
import { TaskCard } from '../components/TaskCard';
import { EmptyView } from '../components/EmptyView';

@Component
export struct TodayView {
  @Prop @Watch('onActiveChange') active: boolean = false;
  onGoMember: () => void = () => {};

  @State loading: boolean = true;
  @State tasks: DutyTask[] = [];
  @State members: Member[] = [];
  @State activeCount: number = 0;
  @State selectedDate: string = DateUtil.todayStr();
  @State remindEnabled: boolean = false;
  @State remindTime: string = '19:00';

  private memberDao: MemberDao = new MemberDao();
  private logDao: ChoreLogDao = new ChoreLogDao();
  private pendingTask: DutyTask | null = null;

  private skipDialog: CustomDialogController = new CustomDialogController({
    builder: SkipDialog({
      onConfirm: (reason: string): void => {
        this.doSkip(reason);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  private swapDialog: CustomDialogController = new CustomDialogController({
    builder: SwapDialog({
      getTitle: (): string => this.pendingTask !== null ? this.pendingTask.title : '',
      getCurrentId: (): number => this.pendingTask !== null ? this.pendingTask.assigneeId : 0,
      getMembers: (): Member[] => this.activeMembers(),
      onPick: (memberId: number): void => {
        this.doSwap(memberId);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  private remindDialog: CustomDialogController = new CustomDialogController({
    builder: RemindDialog({
      getEnabled: (): boolean => this.remindEnabled,
      getTime: (): string => this.remindTime,
      onSave: (enabled: boolean, time: string): void => {
        this.saveRemind(enabled, time);
      },
      onTest: (): void => {
        this.sendTestRemind();
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    if (this.active) {
      this.loadAll();
    }
  }

  onActiveChange(propName: string): void {
    if (this.active) {
      this.loadAll();
    }
  }

  private async loadAll(): Promise<void> {
    try {
      const allMembers: Member[] = await this.memberDao.queryAll();
      this.members = allMembers;
      let cnt: number = 0;
      for (let i = 0; i < allMembers.length; i++) {
        if (!allMembers[i].offDuty) {
          cnt++;
        }
      }
      this.activeCount = cnt;
      this.remindEnabled = await RemindService.isEnabled();
      this.remindTime = await RemindService.getTime();
      await this.loadTasks();
    } catch (err) {
      console.error('TodayView load failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private async loadTasks(): Promise<void> {
    try {
      this.tasks = await Scheduler.dueTasks(this.selectedDate);
    } catch (err) {
      console.error('TodayView loadTasks failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '排班加载失败' });
    }
  }

  private isToday(): boolean {
    return this.selectedDate === DateUtil.todayStr();
  }

  private pageTitle(): string {
    if (this.isToday()) {
      return '今日家务';
    }
    return '补卡 · ' + DateUtil.shortDate(this.selectedDate);
  }

  private totalTasks(): number {
    return this.tasks.length;
  }

  private doneCount(): number {
    let cnt: number = 0;
    for (let i = 0; i < this.tasks.length; i++) {
      if (this.tasks[i].done) {
        cnt++;
      }
    }
    return cnt;
  }

  private skippedCount(): number {
    let cnt: number = 0;
    for (let i = 0; i < this.tasks.length; i++) {
      if (this.tasks[i].skipped && !this.tasks[i].done) {
        cnt++;
      }
    }
    return cnt;
  }

  private pendingCount(): number {
    let cnt: number = 0;
    for (let i = 0; i < this.tasks.length; i++) {
      if (!this.tasks[i].done && !this.tasks[i].skipped) {
        cnt++;
      }
    }
    return cnt;
  }

  private activeMembers(): Member[] {
    const list: Member[] = [];
    for (let i = 0; i < this.members.length; i++) {
      if (!this.members[i].offDuty) {
        list.push(this.members[i]);
      }
    }
    return list;
  }

  private changeDay(delta: number): void {
    const today: string = DateUtil.todayStr();
    const next: string = DateUtil.addDays(this.selectedDate, delta);
    if (next > today) {
      return;
    }
    this.selectedDate = next;
    this.loadTasks();
  }

  private backToToday(): void {
    if (this.selectedDate !== DateUtil.todayStr()) {
      this.selectedDate = DateUtil.todayStr();
      this.loadTasks();
    }
  }

  private async vibrate(): Promise<void> {
    try {
      await vibrator.startVibration({
        type: 'preset',
        effectId: 'haptic.clock.timer',
        count: 1
      }, {
        usage: 'touch'
      });
    } catch (err) {
      console.error('vibrate failed: ' + JSON.stringify(err));
    }
  }

  private async doCheck(task: DutyTask): Promise<void> {
    if (task.assigneeId <= 0) {
      promptAction.showToast({ message: '请先到成员页添加成员' });
      return;
    }
    try {
      const log: ChoreLog = new ChoreLog();
      log.choreId = task.choreId;
      log.memberId = task.assigneeId;
      if (task.dateStr === DateUtil.todayStr()) {
        log.doneAt = Date.now();
      } else {
        log.doneAt = DateUtil.parseDate(task.dateStr).getTime() + 12 * 60 * 60 * 1000;
      }
      log.dateStr = task.dateStr;
      log.skipped = false;
      log.reason = '';
      await this.logDao.insert(log);
      await this.vibrate();
      promptAction.showToast({ message: task.dateStr === DateUtil.todayStr() ? '打卡成功，辛苦啦！' : '补卡成功' });
      await this.loadTasks();
    } catch (err) {
      console.error('doCheck failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '打卡失败，请重试' });
    }
  }

  private openSkip(task: DutyTask): void {
    this.pendingTask = task;
    this.skipDialog.open();
  }

  private async doSkip(reason: string): Promise<void> {
    const task: DutyTask | null = this.pendingTask;
    this.pendingTask = null;
    if (task === null) {
      return;
    }
    try {
      const log: ChoreLog = new ChoreLog();
      log.choreId = task.choreId;
      log.memberId = task.assigneeId;
      log.doneAt = task.dateStr === DateUtil.todayStr()
        ? Date.now()
        : DateUtil.parseDate(task.dateStr).getTime() + 12 * 60 * 60 * 1000;
      log.dateStr = task.dateStr;
      log.skipped = true;
      log.reason = reason;
      await this.logDao.insert(log);
      promptAction.showToast({ message: '已跳过并记录原因' });
      await this.loadTasks();
    } catch (err) {
      console.error('doSkip failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '跳过失败，请重试' });
    }
  }

  private openSwap(task: DutyTask): void {
    this.pendingTask = task;
    this.swapDialog.open();
  }

  private async doSwap(memberId: number): Promise<void> {
    const task: DutyTask | null = this.pendingTask;
    this.pendingTask = null;
    if (task === null || memberId === task.assigneeId) {
      return;
    }
    try {
      await Scheduler.setOverride(task.dateStr, task.choreId, task.slot, memberId);
      promptAction.showToast({ message: '已换人' });
      await this.loadTasks();
    } catch (err) {
      console.error('doSwap failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '换人失败，请重试' });
    }
  }

  private async doUnskip(task: DutyTask): Promise<void> {
    if (task.logId <= 0) {
      return;
    }
    try {
      await this.logDao.deleteById(task.logId);
      promptAction.showToast({ message: '已撤销跳过' });
      await this.loadTasks();
    } catch (err) {
      console.error('doUnskip failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '撤销失败，请重试' });
    }
  }

  private async saveRemind(enabled: boolean, time: string): Promise<void> {
    try {
      await RemindService.setEnabled(enabled);
      await RemindService.setTime(time);
      this.remindEnabled = enabled;
      this.remindTime = time;
      if (enabled) {
        const pending: number = await RemindService.publishToday();
        promptAction.showToast({
          message: pending > 0 ? '已开启每日 ' + time + ' 提醒，今日还有 ' + pending.toString() + ' 项待办' : '已开启每日 ' + time + ' 提醒'
        });
      } else {
        await RemindService.cancelReminder();
        promptAction.showToast({ message: '已关闭提醒' });
      }
    } catch (err) {
      console.error('saveRemind failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '提醒设置保存失败' });
    }
  }

  private async sendTestRemind(): Promise<void> {
    try {
      await RemindService.sendTest();
      promptAction.showToast({ message: '已发送测试提醒，请下拉通知栏查看' });
    } catch (err) {
      console.error('sendTestRemind failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '测试提醒发送失败' });
    }
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Row() {
          Column({ space: 3 }) {
            Text(DateUtil.monthDayLabel(this.selectedDate) + ' ' + DateUtil.weekdayLabel(this.selectedDate))
              .fontSize(12)
              .fontColor('#7C8B8F')
            Text(this.pageTitle())
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2A2E')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          if (!this.isToday()) {
            Text('回到今天')
              .fontSize(12)
              .fontColor('#2E9B8A')
              .padding({ left: 10, right: 10, top: 6, bottom: 6 })
              .backgroundColor('#E7F4F1')
              .borderRadius(12)
              .margin({ right: 8 })
              .onClick(() => {
                this.backToToday();
              })
          }

          Stack({ alignContent: Alignment.Center }) {
            Text('🔔')
              .fontSize(18)
            if (this.remindEnabled) {
              Circle()
                .width(8)
                .height(8)
                .fill('#F5A623')
                .position({ x: 27, y: 5 })
            }
          }
          .width(38)
          .height(38)
          .backgroundColor(Color.White)
          .borderRadius(19)
          .onClick(() => {
            this.remindDialog.open();
          })
        }
        .width('100%')

        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Text('◀')
              .fontSize(12)
              .fontColor('#5B6B6F')
          }
          .width(34)
          .height(34)
          .backgroundColor(Color.White)
          .borderRadius(17)
          .onClick(() => {
            this.changeDay(-1);
          })

          Column({ space: 1 }) {
            Text(DateUtil.monthDayLabel(this.selectedDate) + ' · ' + DateUtil.weekdayLabel(this.selectedDate))
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2A2E')
            Text(this.isToday() ? '今天' : '补卡模式 · 可补记过去日期的打卡')
              .fontSize(10)
              .fontColor(this.isToday() ? '#2E9B8A' : '#D98B10')
          }
          .layoutWeight(1)

          Stack({ alignContent: Alignment.Center }) {
            Text('▶')
              .fontSize(12)
              .fontColor(this.isToday() ? '#C5D0D2' : '#5B6B6F')
          }
          .width(34)
          .height(34)
          .backgroundColor(Color.White)
          .borderRadius(17)
          .onClick(() => {
            if (!this.isToday()) {
              this.changeDay(1);
            }
          })
        }
        .width('100%')
        .padding({ left: 8, right: 8, top: 6, bottom: 6 })
        .backgroundColor('#FAFCFB')
        .borderRadius(18)

        if (this.loading) {
          Column({ space: 10 }) {
            LoadingProgress()
              .width(36)
              .height(36)
              .color('#2E9B8A')
            Text('正在加载家务安排…')
              .fontSize(12)
              .fontColor('#8A979B')
          }
          .width('100%')
          .padding({ top: 60 })
        } else if (this.members.length === 0) {
          EmptyView({
            icon: '👪',
            title: '先添加家庭成员',
            subtitle: '添加成员后，家务会按「近30天完成数最少」的原则自动轮值指派',
            actionText: '去添加成员',
            onAction: () => {
              this.onGoMember();
            }
          })
        } else {
          Column({ space: 10 }) {
            Row() {
              Column({ space: 2 }) {
                Text(this.isToday() ? '今日进度' : '当日进度')
                  .fontSize(12)
                  .fontColor('#7C8B8F')
                Text(this.doneCount().toString() + ' / ' + this.totalTasks().toString() + ' 项已完成')
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2A2E')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              if (this.skippedCount() > 0) {
                Text('跳过 ' + this.skippedCount().toString())
                  .fontSize(11)
                  .fontColor('#7C8B8F')
                  .margin({ right: 8 })
              }
              Text(this.pendingCount() > 0 ? '还剩 ' + this.pendingCount().toString() + ' 项' :
                (this.totalTasks() > 0 ? '全部搞定 🎉' : '今日无家务'))
                .fontSize(12)
                .fontColor(this.pendingCount() > 0 ? '#D98B10' : '#2E9B8A')
            }
            .width('100%')

            Progress({
              value: this.doneCount(),
              total: Math.max(1, this.totalTasks()),
              type: ProgressType.Linear
            })
              .width('100%')
              .color('#2E9B8A')
              .backgroundColor('#E2ECEA')
              .style({ strokeWidth: 8 })
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Color.White)
          .borderRadius(18)
          .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })

          if (this.activeCount === 0) {
            Row({ space: 6 }) {
              Text('⚠️')
                .fontSize(13)
              Text('所有成员都在免值中，暂时无法轮值指派。请到成员页开启值班或调整免值状态。')
                .fontSize(12)
                .fontColor('#B7791F')
                .lineHeight(18)
                .layoutWeight(1)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFF7E8')
            .borderRadius(14)
            .alignItems(VerticalAlign.Top)
          }

          if (this.tasks.length === 0) {
            EmptyView({
              icon: '🌿',
              title: '这一天没有安排家务',
              subtitle: '可以好好休息，或者到家务库添加更多家务',
              actionText: ''
            })
          } else {
            Column({ space: 12 }) {
              ForEach(this.tasks, (task: DutyTask) => {
                TaskCard({
                  task: task,
                  onCheck: (t: DutyTask): void => {
                    this.doCheck(t);
                  },
                  onSkip: (t: DutyTask): void => {
                    this.openSkip(t);
                  },
                  onSwap: (t: DutyTask): void => {
                    this.openSwap(t);
                  },
                  onUnskip: (t: DutyTask): void => {
                    this.doUnskip(t);
                  }
                })
              }, (task: DutyTask): string => taskKeyOf(task))
            }
            .width('100%')
          }
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F7F6')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}

@CustomDialog
struct SkipDialog {
  controller?: CustomDialogController;
  onConfirm: (reason: string) => void = () => {};
  @State reason: string = '';
  @State hint: string = '';

  build() {
    Column({ space: 14 }) {
      Text('跳过这项家务')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2A2E')
      Text('跳过会记录在日志中，但不会计入完成数。')
        .fontSize(12)
        .fontColor('#8A979B')
      TextInput({ text: this.reason, placeholder: '请填写跳过原因（必填）' })
        .height(46)
        .backgroundColor('#F3F6F6')
        .borderRadius(12)
        .maxLength(60)
        .onChange((value: string) => {
          this.reason = value;
          if (value.trim() !== '') {
            this.hint = '';
          }
        })
      if (this.hint !== '') {
        Text(this.hint)
          .fontSize(12)
          .fontColor('#E86A5E')
          .width('100%')
      }
      Row({ space: 10 }) {
        Button('取消')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#5B6B6F')
          .backgroundColor('#EEF2F2')
          .onClick(() => {
            this.controller?.close();
          })
        Button('确认跳过')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#F5A623')
          .onClick(() => {
            const r: string = this.reason.trim();
            if (r === '') {
              this.hint = '请填写跳过原因';
              return;
            }
            this.onConfirm(r);
            this.controller?.close();
          })
      }
      .width('100%')
    }
    .width('88%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(22)
  }
}

@CustomDialog
struct SwapDialog {
  controller?: CustomDialogController;
  getTitle: () => string = () => '';
  getCurrentId: () => number = () => 0;
  getMembers: () => Member[] = () => [];
  onPick: (memberId: number) => void = () => {};
  @State title: string = '';
  @State currentId: number = 0;
  @State members: Member[] = [];

  aboutToAppear(): void {
    this.title = this.getTitle();
    this.currentId = this.getCurrentId();
    this.members = this.getMembers();
  }

  build() {
    Column({ space: 12 }) {
      Text('换人 · ' + this.title)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2A2E')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text('选择接替该项家务的成员（仅显示在值成员）')
        .fontSize(12)
        .fontColor('#8A979B')

      if (this.members.length === 0) {
        Text('没有可指派的在值成员')
          .fontSize(13)
          .fontColor('#8A979B')
          .padding({ top: 12, bottom: 12 })
      } else {
        Scroll() {
          Column({ space: 8 }) {
            ForEach(this.members, (m: Member) => {
              Row({ space: 10 }) {
                MemberAvatar({ name: m.name, colorHex: m.colorHex, size: 34 })
                Text(m.name)
                  .fontSize(15)
                  .fontColor('#1F2A2E')
                  .layoutWeight(1)
                if (m.id === this.currentId) {
                  Text('当前')
                    .fontSize(11)
                    .fontColor('#2E9B8A')
                    .backgroundColor('#E7F4F1')
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(10)
                }
              }
              .width('100%')
              .padding(10)
              .backgroundColor(m.id === this.currentId ? '#F0F8F6' : '#F7FAF9')
              .borderRadius(14)
              .onClick(() => {
                this.onPick(m.id);
                this.controller?.close();
              })
            }, (m: Member): string => m.id.toString() + '|' + m.name + '|' + m.colorHex)
          }
          .width('100%')
        }
        .constraintSize({ maxHeight: 260 })
        .scrollBar(BarState.Off)
      }

      Button('取消')
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontColor('#5B6B6F')
        .backgroundColor('#EEF2F2')
        .onClick(() => {
          this.controller?.close();
        })
    }
    .width('88%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(22)
  }
}

@CustomDialog
struct RemindDialog {
  controller?: CustomDialogController;
  getEnabled: () => boolean = () => false;
  getTime: () => string = () => '19:00';
  onSave: (enabled: boolean, time: string) => void = () => {};
  onTest: () => void = () => {};
  @State enabled: boolean = false;
  @State hour: number = 19;
  @State minute: number = 0;

  aboutToAppear(): void {
    this.enabled = this.getEnabled();
    const parts: string[] = this.getTime().split(':');
    if (parts.length === 2) {
      const h: number = parseInt(parts[0], 10);
      const m: number = parseInt(parts[1], 10);
      if (!Number.isNaN(h)) {
        this.hour = Math.min(23, Math.max(0, h));
      }
      if (!Number.isNaN(m)) {
        this.minute = Math.min(59, Math.max(0, m));
      }
    }
  }

  private timeText(): string {
    return DateUtil.pad2(this.hour) + ':' + DateUtil.pad2(this.minute);
  }

  private selectedTime(): Date {
    return new Date(2026, 0, 1, this.hour, this.minute);
  }

  build() {
    Column({ space: 12 }) {
      Text('每日家务提醒')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2A2E')

      Row() {
        Column({ space: 2 }) {
          Text('开启提醒')
            .fontSize(15)
            .fontColor('#1F2A2E')
          Text('到达设定时间时提醒今日待办')
            .fontSize(11)
            .fontColor('#8A979B')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.enabled })
          .selectedColor('#2E9B8A')
          .onChange((isOn: boolean) => {
            this.enabled = isOn;
          })
      }
      .width('100%')

      if (this.enabled) {
        Column({ space: 4 }) {
          Text('提醒时间')
            .fontSize(13)
            .fontColor('#5B6B6F')
            .width('100%')
          TimePicker({ selected: this.selectedTime() })
            .useMilitaryTime(true)
            .height(160)
            .onChange((value: TimePickerResult) => {
              this.hour = value.hour;
              this.minute = value.minute;
            })
        }
        .width('100%')
      }

      Text('提醒为纯本地通知：开启后，当应用启动或回到前台且已到提醒时间时，会发送一条当日待办通知（每天最多一次）。')
        .fontSize(11)
        .fontColor('#8A979B')
        .lineHeight(17)

      Row({ space: 10 }) {
        Button('测试提醒')
          .layoutWeight(1)
          .height(42)
          .fontSize(13)
          .fontColor('#2E9B8A')
          .backgroundColor('#E7F4F1')
          .onClick(() => {
            this.onTest();
          })
        Button('保存')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#2E9B8A')
          .onClick(() => {
            this.onSave(this.enabled, this.timeText());
            this.controller?.close();
          })
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .width('90%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(22)
  }
}
