import notificationManager from '@ohos.notificationManager';
import hilog from '@ohos.hilog';
import { BusinessError } from '@ohos.base';

const DOMAIN: number = 0x0000;
const TAG: string = 'NotifyService';

export class NotifyService {
  static async publish(id: number, title: string, text: string): Promise<void> {
    try {
      const enabled: boolean = await notificationManager.isNotificationEnabled();
      if (!enabled) {
        return;
      }
      const normal: notificationManager.NotificationBasicContent = {
        title: title,
        text: text
      };
      const content: notificationManager.NotificationContent = {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: normal
      };
      const request: notificationManager.NotificationRequest = {
        id: id,
        content: content
      };
      await notificationManager.publish(request);
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      hilog.warn(DOMAIN, TAG, 'publish ignored: %{public}s', err.message);
    }
  }
}
