import BackupExtensionAbility from '@ohos.application.BackupExtensionAbility';
import hilog from '@ohos.hilog';

const TAG: string = 'EntryBackupAbility';

export default class EntryBackupAbility extends BackupExtensionAbility {
  async onBackup(): Promise<void> {
    hilog.info(0x0000, TAG, 'onBackup ok');
    await Promise.resolve();
  }

  async onRestore(bundleVersion: Object): Promise<void> {
    hilog.info(0x0000, TAG, 'onRestore ok %{public}s', JSON.stringify(bundleVersion));
    await Promise.resolve();
  }
}
