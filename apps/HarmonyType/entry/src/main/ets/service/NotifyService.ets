import notificationManager from '@ohos.notificationManager';
import common from '@ohos.app.ability.common';

export class NotifyService {
  static async isEnabled(): Promise<boolean> {
    try {
      return await notificationManager.isNotificationEnabled();
    } catch (err) {
      console.error(`isNotificationEnabled failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  static async requestEnable(context: common.UIAbilityContext): Promise<boolean> {
    try {
      await notificationManager.requestEnableNotification(context);
    } catch (err) {
      console.error(`requestEnableNotification failed: ${JSON.stringify(err)}`);
    }
    return await NotifyService.isEnabled();
  }

  static async publishReminder(title: string, content: string): Promise<void> {
    const request: notificationManager.NotificationRequest = {
      id: 1001,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: title,
          text: content
        }
      }
    };
    await notificationManager.publish(request);
  }
}
