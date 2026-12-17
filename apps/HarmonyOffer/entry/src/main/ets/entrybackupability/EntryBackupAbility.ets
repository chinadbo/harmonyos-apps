import { BackupExtensionAbility, BundleVersion } from '@ohos.application.BackupExtensionAbility';
import hilog from '@ohos.hilog';

const DOMAIN: number = 0x0000;
const TAG: string = 'EntryBackupAbility';

export default class EntryBackupAbility extends BackupExtensionAbility {
  async onBackup(): Promise<void> {
    hilog.info(DOMAIN, TAG, '%{public}s', 'onBackup ok');
  }

  async onRestore(bundleVersion: BundleVersion): Promise<void> {
    hilog.info(DOMAIN, TAG, 'onRestore ok %{public}s', JSON.stringify(bundleVersion));
  }
}
