import notificationManager from '@ohos.notificationManager';
import promptAction from '@ohos.promptAction';

export class NotifyService {
  /** 本地通知授权预检：未开启时提示用户，而不是静默失败 */
  static async ensureEnabled(): Promise<boolean> {
    try {
      const enabled: boolean = await notificationManager.isNotificationEnabled();
      if (!enabled) {
        promptAction.showToast({ message: '通知权限未开启，提醒将无法弹出，请在系统设置中允许通知' });
      }
      return enabled;
    } catch (err) {
      console.error('check notify enabled failed: ' + JSON.stringify(err));
      return true;
    }
  }

  static async publish(id: number, title: string, text: string): Promise<void> {
    const enabled: boolean = await NotifyService.ensureEnabled();
    if (!enabled) {
      return;
    }
    try {
      const request: notificationManager.NotificationRequest = {
        id: id,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: title,
            text: text,
            additionalText: ''
          }
        }
      };
      await notificationManager.publish(request);
    } catch (err) {
      console.error('publish notify failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '提醒发送失败，请检查系统通知权限' });
    }
  }

  static async cancel(id: number): Promise<void> {
    try {
      await notificationManager.cancel(id);
    } catch (err) {
      console.error('cancel notify failed: ' + JSON.stringify(err));
    }
  }

  static async publishTaskReminder(id: number, taskTitle: string, dueDate: string): Promise<void> {
    const text: string = dueDate === '' ? '这项筹备任务该安排起来了' : '计划日期：' + dueDate;
    await NotifyService.publish(id, '筹备提醒：' + taskTitle, text);
  }

  static async publishWeddingCountdown(id: number, days: number): Promise<void> {
    if (days > 0) {
      await NotifyService.publish(id, '婚礼倒计时', '距离婚礼还有 ' + days.toString() + ' 天，记得检查筹备清单');
    } else if (days === 0) {
      await NotifyService.publish(id, '今天就是婚礼', '祝你们新婚快乐，一切顺利');
    }
  }
}
