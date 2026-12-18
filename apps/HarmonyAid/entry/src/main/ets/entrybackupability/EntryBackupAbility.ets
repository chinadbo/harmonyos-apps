import BackupExtensionAbility from '@ohos.application.BackupExtensionAbility';
import hilog from '@ohos.hilog';

const DOMAIN: number = 0x0000;
const TAG: string = 'HarmonyAid';

export default class EntryBackupAbility extends BackupExtensionAbility {
  async onBackup(): Promise<void> {
    hilog.info(DOMAIN, TAG, '%{public}s', 'EntryBackupAbility onBackup');
  }

  async onRestore(): Promise<void> {
    hilog.info(DOMAIN, TAG, '%{public}s', 'EntryBackupAbility onRestore');
  }
}
