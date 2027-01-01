import UIAbility from "@ohos.app.ability.UIAbility";
import window from "@ohos.window";
import hilog from "@ohos.hilog";
import { BusinessError } from "@ohos.base";

const TAG: string = "HarmonyAqua";
const DOMAIN: number = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want, launchParam): void {
    hilog.info(DOMAIN, TAG, "EntryAbility onCreate");
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, "EntryAbility onDestroy");
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, "EntryAbility onWindowStageCreate");
    windowStage.loadContent("pages/Index", (err: BusinessError) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, "Failed to load content: %{public}s", JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, "Succeeded in loading content");
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, "EntryAbility onWindowStageDestroy");
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, "EntryAbility onForeground");
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, "EntryAbility onBackground");
  }
}
