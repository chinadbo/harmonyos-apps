import UIAbility from '@ohos.app.ability.UIAbility';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { DbHelper } from '../db/DbHelper';
import { Store } from '../service/Store';
import { TaskDao } from '../db/TaskDao';
import { PrepTask } from '../model/PrepTask';
import { TASK_TEMPLATES, TaskTemplateItem } from '../data/TaskTemplate';

export default class EntryAbility extends UIAbility {
  private ready: Promise<void> = Promise.resolve();

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.ready = this.initApp();
  }

  private async initApp(): Promise<void> {
    try {
      const context: common.UIAbilityContext = this.context as common.UIAbilityContext;
      await DbHelper.getInstance().init(context);
      await Store.init(context);
      await this.seedTasks();
      const weddingDate: string = await Store.getWeddingDate();
      const totalBudget: number = await Store.getTotalBudget();
      AppStorage.setOrCreate<string>('weddingDate', weddingDate);
      AppStorage.setOrCreate<number>('totalBudget', totalBudget);
    } catch (err) {
      console.error('EntryAbility init failed: ' + JSON.stringify(err));
    }
  }

  private async seedTasks(): Promise<void> {
    const dao = new TaskDao();
    const total: number = await dao.count();
    if (total > 0) {
      return;
    }
    const tasks: PrepTask[] = [];
    for (let i = 0; i < TASK_TEMPLATES.length; i++) {
      const item: TaskTemplateItem = TASK_TEMPLATES[i];
      const task = new PrepTask();
      task.title = item.title;
      task.stage = item.stage;
      task.note = item.note;
      task.done = 0;
      task.dueDate = '';
      task.custom = 0;
      tasks.push(task);
    }
    await dao.batchInsert(tasks);
    await Store.putBool(Store.KEY_TASKS_SEEDED, true);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    this.ready.then(() => {
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          console.error('loadContent failed: ' + JSON.stringify(err));
        }
      });
    });
  }

  onWindowStageDestroy(): void {
  }

  onForeground(): void {
  }

  onBackground(): void {
  }

  onDestroy(): void {
  }
}
