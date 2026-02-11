import { notificationManager } from '@kit.NotificationKit';
import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { common, wantAgent, WantAgent } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

export class NotificationUtil {
  
  /**
   * 初始化通知渠道
   */
  static async initNotificationSlots(): Promise<void> {
    try {
      // 1. 运动进行中（高优先级，有震动）
      const workoutSlot: notificationManager.NotificationSlot = {
        notificationType: notificationManager.SlotType.SERVICE_INFORMATION,
        level: notificationManager.SlotLevel.LEVEL_HIGH,
        desc: '运动状态实时通知',
        vibrationEnabled: true
      };

      // 2. 社交互动（默认优先级，标准提示音）
      const socialSlot: notificationManager.NotificationSlot = {
        notificationType: notificationManager.SlotType.SOCIAL_COMMUNICATION,
        level: notificationManager.SlotLevel.LEVEL_DEFAULT,
        desc: '社交点赞与评论通知',
        vibrationEnabled: true
      };

      // 3. 日报/营销（低优先级，无声）
      const dailySlot: notificationManager.NotificationSlot = {
        notificationType: notificationManager.SlotType.CONTENT_INFORMATION,
        level: notificationManager.SlotLevel.LEVEL_LOW,
        desc: '每日AI健康简报',
        vibrationEnabled: false
      };

      await notificationManager.addSlot(notificationManager.SlotType.SERVICE_INFORMATION);
      await notificationManager.addSlot(notificationManager.SlotType.SOCIAL_COMMUNICATION);
      await notificationManager.addSlot(notificationManager.SlotType.CONTENT_INFORMATION);

      // 为代理提醒单独注册通知通道（reminderAgent 有独立的 slot 管理）
      await reminderAgentManager.addNotificationSlot({
        notificationType: notificationManager.SlotType.SOCIAL_COMMUNICATION
      });
      
      console.info('NotificationUtil: Slots initialized successfully');
    } catch (error) {
      console.error(`NotificationUtil: Failed to init slots. Code: ${(error as BusinessError).code}, Message: ${(error as BusinessError).message}`);
    }
  }

  /**
   * 发布普通文本通知
   */
  static async publishNotification(
    id: number,
    title: string,
    content: string,
    slotType: notificationManager.SlotType,
    extraWant?: WantAgent
  ): Promise<void> {
    const notificationRequest: notificationManager.NotificationRequest = {
      id: id,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: title,
          text: content,
          additionalText: ''
        }
      },
      notificationSlotType: slotType
    };
    
    // extraWant 是可选的，只有存在时才赋值，避免 undefined 导致的 401 错误
    if (extraWant) {
        notificationRequest.wantAgent = extraWant;
    }

    try {
      await notificationManager.publish(notificationRequest);
      console.info(`NotificationUtil: Published notification ${id}`);
    } catch (error) {
      console.error(`NotificationUtil: Failed to publish notification. Code: ${(error as BusinessError).code}, Message: ${(error as BusinessError).message}`);
    }
  }

  /**
   * 发布长文本通知 (用于AI日报)
   */
  static async publishLongTextNotification(
    id: number,
    title: string,
    brief: string,
    longText: string,
    slotType: notificationManager.SlotType,
    extraWant?: WantAgent
  ): Promise<void> {
    const notificationRequest: notificationManager.NotificationRequest = {
      id: id,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_LONG_TEXT,
        longText: {
          title: title,
          text: brief,
          longText: longText,
          briefText: '',
          expandedTitle: title
        }
      },
      notificationSlotType: slotType
    };
    
    if (extraWant) {
        notificationRequest.wantAgent = extraWant;
    }

    try {
      await notificationManager.publish(notificationRequest);
      console.info(`NotificationUtil: Published long text notification ${id}`);
    } catch (error) {
       console.error(`NotificationUtil: Failed to publish long text. Code: ${(error as BusinessError).code}, Message: ${(error as BusinessError).message}`);
    }
  }

  /**
   * 发布多行文本通知 (用于社交列表)
   */
  static async publishMultiLineNotification(
    id: number,
    title: string,
    brief: string,
    lines: string[],
    slotType: notificationManager.SlotType,
    extraWant?: WantAgent
  ): Promise<void> {
    const notificationRequest: notificationManager.NotificationRequest = {
      id: id,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_MULTILINE,
        multiLine: {
          title: title,
          text: brief,
          longTitle: title,
          lines: lines,
          briefText: ''
        }
      },
      notificationSlotType: slotType
    };
    
    if (extraWant) {
        notificationRequest.wantAgent = extraWant;
    }

    try {
      await notificationManager.publish(notificationRequest);
      console.info(`NotificationUtil: Published multiline notification ${id}`);
    } catch (error) {
       console.error(`NotificationUtil: Failed to publish multiline. Code: ${(error as BusinessError).code}, Message: ${(error as BusinessError).message}`);
    }
  }

  /**
   * 发布每日提醒 (ReminderAgent)
   * 文档要求：publishReminder 必须在 requestEnableNotification 授权成功后调用
   */
  static async publishDailyReminder(
    hour: number, 
    minute: number, 
    title: string, 
    content: string,
    targetBundle: string,
    targetAbility: string,
    context?: common.UIAbilityContext
  ): Promise<number> {
    
    // 步骤1：确保通知权限已授权（官方文档明确要求）
    if (context) {
      try {
        await notificationManager.requestEnableNotification(context);
        console.info('NotificationUtil: Notification permission granted for reminder');
      } catch (error) {
        const err = error as BusinessError;
        if (err.code === 1600004) {
          // 1600004 = 通知已开启，正常继续
          console.info('NotificationUtil: Notification already enabled');
        } else {
          console.error(`NotificationUtil: Notification not enabled. Code: ${err.code}, Message: ${err.message}`);
          return -1;
        }
      }
    }

    // 步骤2：构建闹钟提醒（参考官方示例）
    const alarmReminder: reminderAgentManager.ReminderRequestAlarm = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
        hour: hour,
        minute: minute,
        daysOfWeek: [1, 2, 3, 4, 5, 6, 7], // 每天
        title: title,
        content: content,
        expiredContent: '您的AI健康简报已过期，点击查看',
        actionButton: [
            {
                title: '关闭',
                type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE
            }
        ],
        wantAgent: {
            pkgName: targetBundle,
            abilityName: targetAbility
        },
        notificationId: 2000,
        snoozeTimes: 0,
        timeInterval: 0,
        ringDuration: 10,
        slotType: notificationManager.SlotType.SOCIAL_COMMUNICATION
    };

    // 步骤3：发布提醒
    try {
      const reminderId = await reminderAgentManager.publishReminder(alarmReminder);
      console.info(`NotificationUtil: Published reminder ${reminderId}, scheduled at ${hour}:${minute}`);
      return reminderId;
    } catch (error) {
      const err = error as BusinessError;
      console.error(`NotificationUtil: Failed to publish reminder. Code: ${err.code}, Message: ${err.message}`);
      return -1;
    }
  }

  /**
   * 取消通知
   */
  static async cancelNotification(id: number): Promise<void> {
    try {
      await notificationManager.cancel(id);
    } catch (error) {
      console.error(`NotificationUtil: Failed to cancel notification ${id}. Code: ${(error as BusinessError).code}, Message: ${(error as BusinessError).message}`);
    }
  }
  
  /**
   * 取消提醒
   */
  static async cancelReminder(reminderId: number): Promise<void> {
      try {
          await reminderAgentManager.cancelReminder(reminderId);
      } catch (error) {
          console.error(`NotificationUtil: Failed to cancel reminder ${reminderId}. Code: ${(error as BusinessError).code}, Message: ${(error as BusinessError).message}`);
      }
  }
}
