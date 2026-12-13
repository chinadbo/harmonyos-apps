import notificationManager from '@ohos.notificationManager'
import common from '@ohos.app.ability.common'
import { BusinessError } from '@ohos.base'

export class NotifyService {
  // 运行时申请通知权限
  static async requestEnable(context: common.UIAbilityContext): Promise<void> {
    try {
      await notificationManager.requestEnableNotification(context)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[NotifyService] requestEnable failed: code=${e.code} message=${e.message}`)
      throw e
    }
  }

  // 发布一条基础文本通知
  static async publish(id: number, title: string, text: string): Promise<void> {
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
      }
      await notificationManager.publish(request)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[NotifyService] publish failed: code=${e.code} message=${e.message}`)
    }
  }
}
