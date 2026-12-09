import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import { Database } from '../model/Database';
import { Prefs } from '../service/Prefs';

export default class EntryAbility extends UIAbility {
  onCreate(): void {
    Database.getInstance().setContext(this.context);
    Prefs.getInstance().setContext(this.context);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error('Failed to load the content. Cause: ' + JSON.stringify(err));
        return;
      }
    });
  }

  onWindowStageDestroy(): void {
  }

  onDestroy(): void {
  }
}
