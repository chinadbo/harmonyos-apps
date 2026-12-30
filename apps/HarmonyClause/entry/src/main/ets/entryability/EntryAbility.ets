import UIAbility from "@ohos.app.ability.UIAbility";
import window from "@ohos.window";
import { BusinessError } from "@ohos.base";
import hilog from "@ohos.hilog";

const TAG: string = "EntryAbility";

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent("pages/Index", (err: BusinessError) => {
      if (err.code) {
        hilog.error(0x0000, TAG, "Failed to load content: %{public}s", JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, TAG, "Succeeded in loading content");
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, TAG, "onWindowStageDestroy");
  }

  onForeground(): void {
    hilog.info(0x0000, TAG, "onForeground");
  }

  onBackground(): void {
    hilog.info(0x0000, TAG, "onBackground");
  }

  onDestroy(): void {
    hilog.info(0x0000, TAG, "onDestroy");
  }
}
