import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { DbHelper } from '../db/DbHelper';
import { Store } from '../service/Store';
import { TaskDao } from '../db/TaskDao';
import { BudgetDao } from '../db/BudgetDao';
import { PrepTask } from '../model/PrepTask';
import { BudgetItem } from '../model/BudgetItem';
import { TASK_TEMPLATES, TaskTemplateItem } from '../data/TaskTemplate';
import { BUDGET_PRESETS, BudgetPresetItem } from '../data/BudgetPreset';
import { OverviewView } from '../views/OverviewView';
import { GuestView } from '../views/GuestView';
import { BudgetView } from '../views/BudgetView';
import { TaskView } from '../views/TaskView';
import { SeatView } from '../views/SeatView';

@Entry
@Component
struct Index {
  @State tabIndex: number = 0;
  @State tick: number = 0;
  @State ready: boolean = false;
  @State initError: boolean = false;

  aboutToAppear(): void {
    this.bootstrap();
  }

  private async bootstrap(): Promise<void> {
    this.ready = false;
    this.initError = false;
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      if (!DbHelper.getInstance().isReady()) {
        await DbHelper.getInstance().init(context);
      }
      if (!Store.isReady()) {
        await Store.init(context);
      }
      await this.seedTasks();
      await this.seedBudget();
      this.ready = true;
    } catch (err) {
      console.error('Index bootstrap failed: ' + JSON.stringify(err));
      this.initError = true;
      promptAction.showToast({ message: '本地数据初始化失败，请重试' });
    }
  }

  private async seedTasks(): Promise<void> {
    const dao: TaskDao = new TaskDao();
    const total: number = await dao.count();
    if (total > 0) {
      return;
    }
    const list: PrepTask[] = [];
    for (let i = 0; i < TASK_TEMPLATES.length; i++) {
      const template: TaskTemplateItem = TASK_TEMPLATES[i];
      const task: PrepTask = new PrepTask();
      task.title = template.title;
      task.stage = template.stage;
      task.done = 0;
      task.dueDate = '';
      task.note = template.note;
      task.custom = 0;
      list.push(task);
    }
    await dao.batchInsert(list);
  }

  private async seedBudget(): Promise<void> {
    const dao: BudgetDao = new BudgetDao();
    const total: number = await dao.count();
    if (total > 0) {
      return;
    }
    const totalBudget: number = await Store.getTotalBudget();
    for (let i = 0; i < BUDGET_PRESETS.length; i++) {
      const preset: BudgetPresetItem = BUDGET_PRESETS[i];
      const item: BudgetItem = new BudgetItem();
      item.category = preset.category;
      item.name = preset.name;
      item.planned = totalBudget > 0 ? Math.round(totalBudget * preset.ratio / 100) : 0;
      item.actual = 0;
      item.paid = 0;
      item.vendor = '';
      item.note = preset.note;
      await dao.insert(item);
    }
  }

  @Builder
  TabBuilder(title: string, index: number, icon: string) {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(22)
        .opacity(this.tabIndex === index ? 1 : 0.45)
      Text(title)
        .fontSize(11)
        .fontColor(this.tabIndex === index ? '#FF6B8A' : '#999999')
        .fontWeight(this.tabIndex === index ? FontWeight.Bold : FontWeight.Normal)
    }
    .width('100%')
    .height(58)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      if (this.ready) {
        Tabs({ barPosition: BarPosition.End, index: this.tabIndex }) {
          TabContent() {
            OverviewView({ tabIndex: $tabIndex, tick: this.tick })
          }
          .tabBar(this.TabBuilder('概览', 0, '🏠'))

          TabContent() {
            GuestView({ tick: this.tick })
          }
          .tabBar(this.TabBuilder('宾客', 1, '👥'))

          TabContent() {
            BudgetView({ tick: this.tick })
          }
          .tabBar(this.TabBuilder('预算', 2, '💰'))

          TabContent() {
            TaskView({ tick: this.tick })
          }
          .tabBar(this.TabBuilder('任务', 3, '✅'))

          TabContent() {
            SeatView({ tick: this.tick })
          }
          .tabBar(this.TabBuilder('座位', 4, '🪑'))
        }
        .width('100%')
        .height('100%')
        .barHeight(62)
        .barBackgroundColor(Color.White)
        .barMode(BarMode.Fixed)
        .scrollable(false)
        .animationDuration(180)
        .divider({ strokeWidth: 0.5 })
        .onChange((index: number) => {
          this.tabIndex = index;
          this.tick = this.tick + 1;
        })
      } else if (this.initError) {
        Column({ space: 14 }) {
          Text('😢').fontSize(44)
          Text('初始化失败')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C2C31')
          Text('请重试以完成本地数据库初始化')
            .fontSize(13)
            .fontColor('#8A8A92')
          Button('重新尝试')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .fontColor(Color.White)
            .backgroundColor('#FF6B8A')
            .height(40)
            .padding({ left: 24, right: 24 })
            .margin({ top: 6 })
            .onClick(() => {
              this.bootstrap();
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Column({ space: 14 }) {
          LoadingProgress().width(46).height(46).color('#FF6B8A')
          Text('正在准备你的婚礼数据…')
            .fontSize(13)
            .fontColor('#8A8A92')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F9')
  }
}
