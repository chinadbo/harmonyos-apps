import promptAction from '@ohos.promptAction';
import { GuestDao } from '../db/GuestDao';
import { BudgetDao } from '../db/BudgetDao';
import { TaskDao } from '../db/TaskDao';
import { PrepTask } from '../model/PrepTask';
import { BudgetItem } from '../model/BudgetItem';
import { STAGE_LABELS } from '../model/Enums';
import { fmt, pct, ratio } from '../util/MoneyUtil';
import { diffDaysFromToday, formatCnFromStr, parseDate, weekdayCn } from '../util/DateUtil';
import { Store } from '../service/Store';
import { BUDGET_PRESETS, BudgetPresetItem } from '../data/BudgetPreset';
import { RingProgress } from '../components/RingProgress';
import { EmptyState } from '../components/EmptyState';

@Component
export struct OverviewView {
  @Link tabIndex: number;
  @Prop @Watch('onTickChange') tick: number = 0;
  @StorageLink('weddingDate') @Watch('onWeddingDateChange') weddingDate: string = '';
  @StorageLink('totalBudget') @Watch('onBudgetChange') totalBudget: number = 0;

  @State loading: boolean = true;
  @State guestTotal: number = 0;
  @State guestYes: number = 0;
  @State guestPending: number = 0;
  @State guestNo: number = 0;
  @State giftTotal: number = 0;
  @State plannedTotal: number = 0;
  @State actualTotal: number = 0;
  @State taskTotal: number = 0;
  @State taskDone: number = 0;
  @State nextTasks: PrepTask[] = [];

  private guestDao: GuestDao = new GuestDao();
  private budgetDao: BudgetDao = new BudgetDao();
  private taskDao: TaskDao = new TaskDao();
  private settingsDialog: CustomDialogController = new CustomDialogController({
    builder: SettingsDialog({
      initialDate: '',
      initialBudget: 0,
      onSave: (date: string, budgetStr: string): boolean => this.handleSettingsSave(date, budgetStr)
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.refresh();
  }

  onTickChange(propName: string): void {
    this.refresh();
  }

  onWeddingDateChange(propName: string): void {
    this.refresh();
  }

  onBudgetChange(propName: string): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    try {
      const gTotal: number = await this.guestDao.count();
      const gYes: number = await this.guestDao.countByRsvp(1);
      const gPending: number = await this.guestDao.countByRsvp(0);
      const gNo: number = await this.guestDao.countByRsvp(2);
      const gifts: number = await this.guestDao.sumGift();
      const planned: number = await this.budgetDao.sumPlanned();
      const actual: number = await this.budgetDao.sumActual();
      const tTotal: number = await this.taskDao.count();
      const tDone: number = await this.taskDao.countDone();
      const todo: PrepTask[] = await this.taskDao.queryByDone(0);

      this.guestTotal = gTotal;
      this.guestYes = gYes;
      this.guestPending = gPending;
      this.guestNo = gNo;
      this.giftTotal = gifts;
      this.plannedTotal = planned;
      this.actualTotal = actual;
      this.taskTotal = tTotal;
      this.taskDone = tDone;
      const topN: number = todo.length > 3 ? 3 : todo.length;
      this.nextTasks = todo.slice(0, topN);
    } catch (err) {
      console.error('Overview refresh failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '概览数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private budgetBase(): number {
    return this.totalBudget > 0 ? this.totalBudget : this.plannedTotal;
  }

  private remaining(): number {
    return this.budgetBase() - this.actualTotal;
  }

  private doneRatio(): number {
    return ratio(this.taskDone, this.taskTotal);
  }

  private donePctText(): string {
    return pct(this.taskDone, this.taskTotal).toString() + '%';
  }

  private daysBig(): string {
    if (this.weddingDate === '') {
      return '--';
    }
    return Math.abs(diffDaysFromToday(this.weddingDate)).toString();
  }

  private countdownTitle(): string {
    if (this.weddingDate === '') {
      return '尚未设置婚期';
    }
    const diff: number = diffDaysFromToday(this.weddingDate);
    if (diff > 0) {
      return '距离婚礼还有';
    }
    if (diff === 0) {
      return '今天就是婚礼';
    }
    return '婚礼已经过去';
  }

  private countdownSub(): string {
    if (this.weddingDate === '') {
      return '设置婚期后自动开启倒计时';
    }
    const diff: number = diffDaysFromToday(this.weddingDate);
    if (diff > 0) {
      return '把每一天都过成喜欢的样子';
    }
    if (diff === 0) {
      return '新婚快乐，一切顺利';
    }
    return '回忆永远闪闪发光';
  }

  private dateLine(): string {
    if (this.weddingDate === '') {
      return '点击右上角设置婚期与预算';
    }
    return formatCnFromStr(this.weddingDate) + ' · ' + weekdayCn(parseDate(this.weddingDate));
  }

  private stageColor(stage: number): string {
    if (stage === 0) {
      return '#8E8FFA';
    }
    if (stage === 1) {
      return '#5BB4E5';
    }
    if (stage === 2) {
      return '#E8B23A';
    }
    if (stage === 3) {
      return '#FF9F68';
    }
    return '#FF6B8A';
  }

  private openSettings(): void {
    this.settingsDialog = new CustomDialogController({
      builder: SettingsDialog({
        initialDate: this.weddingDate,
        initialBudget: this.totalBudget,
        onSave: (date: string, budgetStr: string): boolean => this.handleSettingsSave(date, budgetStr)
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.settingsDialog.open();
  }

  private handleSettingsSave(date: string, budgetStr: string): boolean {
    let budget: number = 0;
    if (budgetStr !== '') {
      budget = Number(budgetStr);
      if (Number.isNaN(budget) || budget < 0) {
        promptAction.showToast({ message: '请输入有效的总预算' });
        return false;
      }
    }
    if (date !== '' && !this.isValidDate(date)) {
      promptAction.showToast({ message: '日期格式应为 YYYY-MM-DD' });
      return false;
    }
    this.persistSettings(date, budget);
    return true;
  }

  private isValidDate(s: string): boolean {
    if (s.length !== 10) {
      return false;
    }
    if (s.charAt(4) !== '-' || s.charAt(7) !== '-') {
      return false;
    }
    const parts: string[] = s.split('-');
    if (parts.length !== 3) {
      return false;
    }
    const y: number = Number(parts[0]);
    const m: number = Number(parts[1]);
    const d: number = Number(parts[2]);
    if (Number.isNaN(y) || Number.isNaN(m) || Number.isNaN(d)) {
      return false;
    }
    return m >= 1 && m <= 12 && d >= 1 && d <= 31 && y >= 2000 && y <= 2100;
  }

  private async persistSettings(date: string, budget: number): Promise<void> {
    try {
      await Store.setWeddingDate(date);
      await Store.setTotalBudget(budget);
      AppStorage.setOrCreate<string>('weddingDate', date);
      AppStorage.setOrCreate<number>('totalBudget', budget);
      if (budget > 0) {
        await this.applyBudgetPlan(budget);
      }
      promptAction.showToast({ message: '设置已保存' });
      await this.refresh();
    } catch (err) {
      console.error('save settings failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存设置失败' });
    }
  }

  private async applyBudgetPlan(total: number): Promise<void> {
    const items: BudgetItem[] = await this.budgetDao.queryAll();
    for (let i = 0; i < items.length; i++) {
      const item: BudgetItem = items[i];
      if (item.planned > 0) {
        continue;
      }
      for (let j = 0; j < BUDGET_PRESETS.length; j++) {
        const preset: BudgetPresetItem = BUDGET_PRESETS[j];
        if (preset.category === item.category) {
          item.planned = Math.round(total * preset.ratio / 100);
          await this.budgetDao.update(item);
          break;
        }
      }
    }
  }

  build() {
    Column() {
      Row() {
        Column({ space: 2 }) {
          Text('HarmonyVow')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C2C31')
          Text('我们的婚礼筹备')
            .fontSize(12)
            .fontColor('#9A9AA2')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('⚙️')
          .fontSize(22)
          .padding(6)
          .onClick(() => {
            this.openSettings();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      if (this.loading) {
        Column({ space: 12 }) {
          LoadingProgress().width(42).height(42).color('#FF6B8A')
          Text('正在整理你的婚礼数据…').fontSize(12).fontColor('#9A9AA2')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 12 }) {
            Column({ space: 6 }) {
              Row() {
                Text('D-DAY')
                  .fontSize(12)
                  .letterSpacing(3)
                  .fontColor('#E6FFFFFF')
                Blank()
                Text(this.dateLine())
                  .fontSize(11)
                  .fontColor('#DCFFFFFF')
              }
              .width('100%')

              Row({ space: 6 }) {
                Text(this.daysBig())
                  .fontSize(52)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                Text('天')
                  .fontSize(14)
                  .fontColor('#E6FFFFFF')
                  .margin({ top: 18 })
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)

              Text(this.countdownTitle())
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(Color.White)
              Text(this.countdownSub())
                .fontSize(12)
                .fontColor('#DCFFFFFF')
              if (this.weddingDate === '') {
                Button('设置婚期与总预算')
                  .type(ButtonType.Capsule)
                  .fontSize(12)
                  .fontColor('#FF6B8A')
                  .backgroundColor(Color.White)
                  .height(32)
                  .padding({ left: 16, right: 16 })
                  .margin({ top: 6 })
                  .onClick(() => {
                    this.openSettings();
                  })
              }
            }
            .width('100%')
            .padding(18)
            .borderRadius(18)
            .linearGradient({ angle: 135, colors: [['#FF8DA7', 0.0], ['#FF6B8A', 1.0]] })
            .shadow({ radius: 14, color: '#33FF6B8A', offsetY: 6 })
            .alignItems(HorizontalAlign.Start)

            Row({ space: 12 }) {
              Column({ space: 6 }) {
                Text('筹备完成度')
                  .fontSize(12)
                  .fontColor('#7A7A82')
                RingProgress({
                  progress: this.doneRatio(),
                  size: 124,
                  centerText: this.donePctText(),
                  centerSub: this.taskDone.toString() + '/' + this.taskTotal.toString() + ' 项'
                })
                Text(this.taskDone.toString() + ' 项已完成')
                  .fontSize(11)
                  .fontColor('#9A9AA2')
              }
              .layoutWeight(1)
              .height(192)
              .padding(12)
              .backgroundColor(Color.White)
              .borderRadius(16)
              .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
              .justifyContent(FlexAlign.Center)

              Column({ space: 2 }) {
                Text('宾客 RSVP')
                  .fontSize(12)
                  .fontColor('#7A7A82')
                  .margin({ bottom: 4 })
                Row({ space: 8 }) {
                  Circle({ width: 8, height: 8 }).fill('#2E9B5B')
                  Text('已确认').fontSize(12).fontColor('#7A7A82').layoutWeight(1)
                  Text(this.guestYes.toString() + ' 位').fontSize(13).fontColor('#2C2C31')
                }
                .width('100%')
                .height(26)
                Row({ space: 8 }) {
                  Circle({ width: 8, height: 8 }).fill('#C98A00')
                  Text('待定').fontSize(12).fontColor('#7A7A82').layoutWeight(1)
                  Text(this.guestPending.toString() + ' 位').fontSize(13).fontColor('#2C2C31')
                }
                .width('100%')
                .height(26)
                Row({ space: 8 }) {
                  Circle({ width: 8, height: 8 }).fill('#9A9AA2')
                  Text('缺席').fontSize(12).fontColor('#7A7A82').layoutWeight(1)
                  Text(this.guestNo.toString() + ' 位').fontSize(13).fontColor('#2C2C31')
                }
                .width('100%')
                .height(26)
                Divider().color('#F2EAEC').margin({ top: 4, bottom: 4 })
                Row() {
                  Text('共 ' + this.guestTotal.toString() + ' 位宾客')
                    .fontSize(11)
                    .fontColor('#9A9AA2')
                  Blank()
                  Text('份子钱 ' + fmt(this.giftTotal))
                    .fontSize(11)
                    .fontColor('#B58A2A')
                }
                .width('100%')
              }
              .layoutWeight(1)
              .height(192)
              .padding(12)
              .backgroundColor(Color.White)
              .borderRadius(16)
              .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
              .alignItems(HorizontalAlign.Start)
              .justifyContent(FlexAlign.Center)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)

            Column({ space: 12 }) {
              Row() {
                Text('预算总览')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2C2C31')
                Blank()
                Text(this.totalBudget > 0 ? '总预算 ' + fmt(this.totalBudget) : '尚未设置总预算')
                  .fontSize(11)
                  .fontColor(this.totalBudget > 0 ? '#9A9AA2' : '#FF6B8A')
                  .onClick(() => {
                    this.openSettings();
                  })
              }
              .width('100%')

              Row() {
                Column({ space: 4 }) {
                  Text('预算').fontSize(11).fontColor('#9A9AA2')
                  Text(fmt(this.budgetBase()))
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2C2C31')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Column({ space: 4 }) {
                  Text('已花').fontSize(11).fontColor('#9A9AA2')
                  Text(fmt(this.actualTotal))
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#FF6B8A')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Column({ space: 4 }) {
                  Text('剩余').fontSize(11).fontColor('#9A9AA2')
                  Text(fmt(this.remaining()))
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.remaining() < 0 ? '#E5484D' : '#2E9B5B')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')

              Progress({
                value: this.actualTotal,
                total: this.budgetBase() > 0 ? this.budgetBase() : 1,
                type: ProgressType.Linear
              })
                .width('100%')
                .height(8)
                .color(this.remaining() < 0 ? '#E5484D' : '#FF6B8A')
                .backgroundColor('#F3E9EC')
                .style({ strokeWidth: 8 })
              Text('已使用 ' + pct(this.actualTotal, this.budgetBase()).toString() + '%')
                .fontSize(10)
                .fontColor('#9A9AA2')
                .width('100%')
                .textAlign(TextAlign.End)
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
            .alignItems(HorizontalAlign.Start)

            Column({ space: 6 }) {
              Row() {
                Text('下一步待办')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2C2C31')
                Blank()
                Text('查看全部 ›')
                  .fontSize(12)
                  .fontColor('#FF6B8A')
                  .onClick(() => {
                    this.tabIndex = 3;
                  })
              }
              .width('100%')
              .margin({ bottom: 2 })

              if (this.nextTasks.length === 0) {
                EmptyState({ icon: '🎉', title: '所有任务都完成啦', desc: '筹备辛苦了，享受你们的婚礼吧' })
              } else {
                ForEach(this.nextTasks, (task: PrepTask) => {
                  Row({ space: 10 }) {
                    Text(STAGE_LABELS[task.stage])
                      .fontSize(10)
                      .fontColor(Color.White)
                      .backgroundColor(this.stageColor(task.stage))
                      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                      .borderRadius(8)
                    Column({ space: 2 }) {
                      Text(task.title)
                        .fontSize(14)
                        .fontColor('#2C2C31')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      if (task.dueDate !== '') {
                        Text('截止 ' + task.dueDate)
                          .fontSize(10)
                          .fontColor('#9A9AA2')
                      }
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    Text('›')
                      .fontSize(16)
                      .fontColor('#C9C9CF')
                  }
                  .width('100%')
                  .padding({ top: 8, bottom: 8 })
                  .onClick(() => {
                    this.tabIndex = 3;
                  })
                  if (task !== this.nextTasks[this.nextTasks.length - 1]) {
                    Divider().color('#F5EEF0')
                  }
                }, (task: PrepTask) => task.id.toString() + '|' + task.title + '|' + task.stage + '|' + task.dueDate)
                Text('还有 ' + (this.taskTotal - this.taskDone).toString() + ' 项待完成')
                  .fontSize(10)
                  .fontColor('#9A9AA2')
                  .width('100%')
                  .textAlign(TextAlign.End)
              }
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
            .alignItems(HorizontalAlign.Start)

            Column({ space: 10 }) {
              Text('快捷入口')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#2C2C31')
                .width('100%')
              Row({ space: 8 }) {
                Column({ space: 6 }) {
                  Text('👥').fontSize(24)
                  Text('宾客').fontSize(12).fontColor('#55555C')
                }
                .layoutWeight(1)
                .padding({ top: 12, bottom: 12 })
                .backgroundColor('#FFF0F4')
                .borderRadius(14)
                .onClick(() => {
                  this.tabIndex = 1;
                })
                Column({ space: 6 }) {
                  Text('💰').fontSize(24)
                  Text('预算').fontSize(12).fontColor('#55555C')
                }
                .layoutWeight(1)
                .padding({ top: 12, bottom: 12 })
                .backgroundColor('#FFF7E6')
                .borderRadius(14)
                .onClick(() => {
                  this.tabIndex = 2;
                })
                Column({ space: 6 }) {
                  Text('✅').fontSize(24)
                  Text('任务').fontSize(12).fontColor('#55555C')
                }
                .layoutWeight(1)
                .padding({ top: 12, bottom: 12 })
                .backgroundColor('#EDF7FF')
                .borderRadius(14)
                .onClick(() => {
                  this.tabIndex = 3;
                })
                Column({ space: 6 }) {
                  Text('🪑').fontSize(24)
                  Text('座位').fontSize(12).fontColor('#55555C')
                }
                .layoutWeight(1)
                .padding({ top: 12, bottom: 12 })
                .backgroundColor('#F2F0FF')
                .borderRadius(14)
                .onClick(() => {
                  this.tabIndex = 4;
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4, bottom: 24 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F9')
  }
}

@CustomDialog
struct SettingsDialog {
  controller: CustomDialogController;
  initialDate: string = '';
  initialBudget: number = 0;
  onSave: (date: string, budgetStr: string) => boolean = () => true;
  @State dateText: string = '';
  @State budgetText: string = '';

  aboutToAppear(): void {
    this.dateText = this.initialDate;
    this.budgetText = this.initialBudget > 0 ? this.initialBudget.toFixed(0) : '';
  }

  build() {
    Column({ space: 14 }) {
      Text('婚礼设置')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C2C31')
        .width('100%')
      Column({ space: 6 }) {
        Text('婚礼日期')
          .fontSize(12)
          .fontColor('#8A8A92')
          .width('100%')
        TextInput({ text: this.dateText, placeholder: '如 2027-05-20' })
          .height(44)
          .backgroundColor('#F7F3F4')
          .borderRadius(10)
          .onChange((v: string) => {
            this.dateText = v;
          })
      }
      .width('100%')
      Column({ space: 6 }) {
        Text('总预算（元）')
          .fontSize(12)
          .fontColor('#8A8A92')
          .width('100%')
        TextInput({ text: this.budgetText, placeholder: '如 200000' })
          .type(InputType.Number)
          .height(44)
          .backgroundColor('#F7F3F4')
          .borderRadius(10)
          .onChange((v: string) => {
            this.budgetText = v;
          })
      }
      .width('100%')
      Text('设置总预算后，会将空白计划项按预设比例自动填入')
        .fontSize(11)
        .fontColor('#A0A0A8')
        .width('100%')
      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#F2EAEC')
          .fontColor('#55555C')
          .onClick(() => {
            this.controller.close();
          })
        Button('保存')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#FF6B8A')
          .fontColor(Color.White)
          .onClick(() => {
            if (this.onSave(this.dateText.trim(), this.budgetText.trim())) {
              this.controller.close();
            }
          })
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .width('90%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}
