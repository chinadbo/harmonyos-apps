/**
 * ReminderService —— 黄金时刻本地提醒
 *
 * 使用 @ohos.reminderAgentManager 发布定时提醒（权限 PUBLISH_AGENT_REMINDER）。
 * 每次只维护最近一次提醒：重新发布前会取消上一条，避免重复打扰。
 */

import reminderAgentManager from '@ohos.reminderAgentManager'
import common from '@ohos.app.ability.common'
import { BusinessError } from '@ohos.base'
import { ReminderConfig, SavedLocation, TriggerCandidate } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'
import { SolarTimeEngine } from '../core/SolarTimeEngine'
import { AppStore } from '../store/AppStore'

const TAG: string = 'HarmonyGolden/Reminder'

export interface ScheduleResult {
  ok: boolean
  message: string
  trigger: TriggerCandidate | null
}

export class ReminderService {
  static targetLabel(target: string): string {
    if (target === AppConst.TARGET_SUNRISE) {
      return '日出'
    }
    if (target === AppConst.TARGET_SUNSET) {
      return '日落'
    }
    return '黄金时刻'
  }

  private static addCandidate(list: TriggerCandidate[], dayStart: number, minute: number | null,
    leadMinutes: number, label: string, nowMs: number): void {
    if (minute === null) {
      return
    }
    const eventMs = dayStart + minute * 60000
    const triggerMs = eventMs - leadMinutes * 60000
    if (triggerMs <= nowMs + 5000) {
      return
    }
    const candidate: TriggerCandidate = {
      eventMs: eventMs,
      triggerMs: triggerMs,
      label: label,
      eventMinutes: minute
    }
    list.push(candidate)
  }

  /** 计算未来两天内最近一次可提醒的目标时刻 */
  static nextTrigger(config: ReminderConfig, location: SavedLocation): TriggerCandidate | null {
    const now = new Date()
    const nowMs = now.getTime()
    const today = SolarTimeEngine.buildDay(now, location.lat, location.lon, location.tzOffsetMin)
    const tomorrowDate = SolarTimeEngine.addDays(now, 1)
    const tomorrow = SolarTimeEngine.buildDay(tomorrowDate, location.lat, location.lon,
      location.tzOffsetMin)
    const todayStart = SolarTimeEngine.dayStartUtcForDate(now, location.tzOffsetMin)
    const tomorrowStart = SolarTimeEngine.dayStartUtcForDate(tomorrowDate, location.tzOffsetMin)
    const lead = config.leadMinutes

    const list: TriggerCandidate[] = []
    if (config.targetEvent === AppConst.TARGET_SUNRISE) {
      ReminderService.addCandidate(list, todayStart, today.sunrise, lead, '日出', nowMs)
      ReminderService.addCandidate(list, tomorrowStart, tomorrow.sunrise, lead, '日出', nowMs)
    } else if (config.targetEvent === AppConst.TARGET_SUNSET) {
      ReminderService.addCandidate(list, todayStart, today.sunset, lead, '日落', nowMs)
      ReminderService.addCandidate(list, tomorrowStart, tomorrow.sunset, lead, '日落', nowMs)
    } else {
      ReminderService.addCandidate(list, todayStart, today.goldenMorningStart, lead, '晨光黄金时刻', nowMs)
      ReminderService.addCandidate(list, todayStart, today.goldenEveningStart, lead, '暮光黄金时刻', nowMs)
      ReminderService.addCandidate(list, tomorrowStart, tomorrow.goldenMorningStart, lead,
        '晨光黄金时刻', nowMs)
      ReminderService.addCandidate(list, tomorrowStart, tomorrow.goldenEveningStart, lead,
        '暮光黄金时刻', nowMs)
    }
    if (list.length === 0) {
      return null
    }
    list.sort((a: TriggerCandidate, b: TriggerCandidate): number => a.triggerMs - b.triggerMs)
    return list[0]
  }

  static async schedule(context: common.UIAbilityContext, config: ReminderConfig,
    location: SavedLocation): Promise<ScheduleResult> {
    try {
      if (!config.enabled) {
        await ReminderService.cancel(context)
        const disabled: ScheduleResult = { ok: true, message: '提醒已关闭', trigger: null }
        return disabled
      }

      const trigger = ReminderService.nextTrigger(config, location)
      if (trigger === null) {
        const none: ScheduleResult = {
          ok: false,
          message: '未来两天没有可提醒的目标时刻（可能为极昼/极夜）',
          trigger: null
        }
        return none
      }

      // 取消上一条提醒，保证只保留最近一次
      await ReminderService.cancel(context)

      const reminderId = Math.floor(Date.now() % 100000000) + 1
      const timeLabel = SolarTimeEngine.formatTime(trigger.eventMinutes, AppConst.TIME_FORMAT_24)
      const content = `${location.name} ${trigger.label} 将于 ${timeLabel} 开始，` +
        `提前 ${config.leadMinutes} 分钟提醒您。带上相机，准备出发。`

      const request: reminderAgentManager.ReminderRequest = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
        actionButton: [],
        wantAgent: {
          wants: [
            {
              bundleName: AppConst.BUNDLE_NAME,
              abilityName: AppConst.ABILITY_NAME
            }
          ],
          operationType: reminderAgentManager.OperationType.START_ABILITY
        },
        title: `${trigger.label}提醒`,
        content: content,
        slotType: reminderAgentManager.SlotType.SERVICE_INFORMATION,
        reminderId: reminderId,
        triggerTimeInSeconds: Math.floor(trigger.triggerMs / 1000)
      }

      const publishedId = await reminderAgentManager.publishReminder(request)
      const finalId = publishedId > 0 ? publishedId : reminderId
      await AppStore.setReminderId(context, finalId)

      const triggerMinute = ((trigger.eventMinutes - config.leadMinutes) % 1440 + 1440) % 1440
      const triggerTime = SolarTimeEngine.formatTime(triggerMinute, AppConst.TIME_FORMAT_24)
      const ok: ScheduleResult = {
        ok: true,
        message: `已设置提醒：${trigger.label} 前 ${config.leadMinutes} 分钟（约 ${triggerTime}）`,
        trigger: trigger
      }
      return ok
    } catch (error) {
      const err = error as BusinessError
      console.error(`${TAG}: schedule failed ${err.code} ${err.message}`)
      const failed: ScheduleResult = {
        ok: false,
        message: `提醒设置失败（${err.code}），请检查通知/提醒权限`,
        trigger: null
      }
      return failed
    }
  }

  static async cancel(context: common.UIAbilityContext): Promise<void> {
    try {
      const id = await AppStore.getReminderId(context)
      if (id > 0) {
        await reminderAgentManager.cancelReminder(id)
        await AppStore.setReminderId(context, 0)
      }
    } catch (error) {
      const err = error as BusinessError
      console.error(`${TAG}: cancel failed ${err.code} ${err.message}`)
    }
  }
}
