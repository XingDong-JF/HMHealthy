import { Constants } from '../constants/Constants';
import { BreakpointType } from '../utils/BreakpointSystem';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { NotificationUtil } from '../utils/NotificationUtil';

const PREF_NAME = 'hm_healthy_prefs';
export const KEY_DAILY_REPORT = 'settings_daily_report';
export const KEY_WORKOUT_BG = 'settings_workout_bg';
export const KEY_SOCIAL_NOTIFY = 'settings_social_notify';
const KEY_DAILY_REMINDER_ID = 'settings_daily_reminder_id';

@CustomDialog
export struct SettingsDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  
  // Use AppStorage to navigate to Profile tab
  @StorageLink('currentTab') currentTab: string = Constants.NAV_HOME

  @State enableDailyReport: boolean = true
  @State enableWorkoutBg: boolean = true
  @State enableSocialNotify: boolean = true
  
  private preferences: preferences.Preferences | null = null

  async aboutToAppear() {
    await this.initPreferences();
  }

  async initPreferences() {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      this.preferences = await preferences.getPreferences(context, PREF_NAME);
      this.enableDailyReport = await this.preferences.get(KEY_DAILY_REPORT, true) as boolean;
      this.enableWorkoutBg = await this.preferences.get(KEY_WORKOUT_BG, true) as boolean;
      this.enableSocialNotify = await this.preferences.get(KEY_SOCIAL_NOTIFY, true) as boolean;
    } catch (e) {
      console.error('Failed to load preferences');
    }
  }

  async onToggleChange(key: string, value: boolean) {
     if (!this.preferences) return;
     await this.preferences.put(key, value);
     await this.preferences.flush();
     
     const context = getContext(this) as common.UIAbilityContext;

     if (key === KEY_DAILY_REPORT) {
        if (value) {
          // 开启提醒：每天 14:10
          const reminderId = await NotificationUtil.publishDailyReminder(
            14, 42,
            '早安健康', 
            '您的每日AI健康简报已生成，点击查看。',
            context.abilityInfo.bundleName,
            context.abilityInfo.name,
            context
          );
          if (reminderId >= 0) {
            await this.preferences.put(KEY_DAILY_REMINDER_ID, reminderId);
            await this.preferences.flush();
            promptAction.showToast({ message: 'AI晨报已开启，每天14:42提醒' });
          } else {
            promptAction.showToast({ message: '开启失败，请检查权限' });
            this.enableDailyReport = false; // 回滚状态
          }
        } else {
          // 关闭提醒
          const reminderId = await this.preferences.get(KEY_DAILY_REMINDER_ID, -1) as number;
          if (reminderId !== -1) {
            await NotificationUtil.cancelReminder(reminderId);
            await this.preferences.delete(KEY_DAILY_REMINDER_ID);
            await this.preferences.flush();
          }
          promptAction.showToast({ message: 'AI晨报已关闭' });
        }
     } else if (key === KEY_WORKOUT_BG) {
        promptAction.showToast({ message: value ? '后台保活已开启' : '后台保活已关闭' });
     } else if (key === KEY_SOCIAL_NOTIFY) {
        promptAction.showToast({ message: value ? '社交通知已开启' : '社交通知已关闭' });
     }
   }

  private settingsItems: LocalMenuItemData[] = [
    new LocalMenuItemData('🎨', '主题外观', '', (): void => this.navigateToProfileSettings()),
    new LocalMenuItemData('🔒', '隐私设置', '', (): void => this.navigateToProfileSettings()),
    new LocalMenuItemData('❓', '帮助与反馈', '', (): void => this.navigateToProfileSettings()),
    new LocalMenuItemData('ℹ️', '关于我们', 'v2.0.1', (): void => this.navigateToProfileSettings())
  ]
  
  navigateToProfileSettings() {
    this.controller.close()
    this.currentTab = Constants.NAV_PROFILE
    AppStorage.setOrCreate('triggerProfileScrollToBottom', Date.now())
  }

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      // 标题栏
      Row() {
        Text('设置')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
        
        Blank()
        
        Text('✕')
          .fontSize(20)
          .fontColor('#9CA3AF')
          .onClick(() => {
            this.controller.close()
          })
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 20, bottom: 20 })
      .border({ width: { bottom: 1 }, color: '#F3F4F6' })

      // 设置列表
      List() {
        // 通知设置组
        ListItem() {
          Column() {
            Text('通知设置')
              .fontSize(14)
              .fontColor('#6B7280')
              .width('100%')
              .margin({ bottom: 8, top: 8 })
              .padding({ left: 16 })

            this.ToggleItem('☀️', '每日AI晨报', this.enableDailyReport, (isOn) => {
              this.enableDailyReport = isOn;
              this.onToggleChange(KEY_DAILY_REPORT, isOn);
            })
            
            this.ToggleItem('🏃', '运动后台保活', this.enableWorkoutBg, (isOn) => {
              this.enableWorkoutBg = isOn;
              this.onToggleChange(KEY_WORKOUT_BG, isOn);
            })
            
            this.ToggleItem('💬', '社交通知', this.enableSocialNotify, (isOn) => {
              this.enableSocialNotify = isOn;
              this.onToggleChange(KEY_SOCIAL_NOTIFY, isOn);
            })
          }
        }

        ForEach(this.settingsItems, (item: LocalMenuItemData, index: number) => {
          ListItem() {
            this.MenuItem(item, index === this.settingsItems.length - 1)
          }
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? '400vp' : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 'auto' : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
    .clip(true)
  }

  @Builder
  ToggleItem(icon: string, label: string, isOn: boolean, onChange: (isOn: boolean) => void) {
    Row() {
      Row() {
        Text(icon).fontSize(20)
        Text(label)
          .fontSize(15)
          .fontColor('#374151')
          .margin({ left: 12 })
      }
      
      Blank()
      
      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor('#14B8A6')
        .onChange(onChange)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White) // 显式背景色
    .border({ width: { bottom: 1 }, color: '#F9FAFB' })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  MenuItem(item: LocalMenuItemData, isLast: boolean) {
    Row() {
      Text(item.iconText)
        .fontSize(20)

      Text(item.labelText)
        .fontSize(15)
        .fontColor('#374151')
        .margin({ left: 12 })

      Blank()

      if (item.badgeText !== '') {
        Text(item.badgeText)
          .fontSize(12)
          .fontColor('#9CA3AF')
          .margin({ right: 8 })
      }

      if (item.action) {
        Text('>')
          .fontSize(16)
          .fontColor('#D1D5DB')
      }
    }
    .width('100%')
    .padding(16)
    .border({
      width: { bottom: isLast ? 0 : 1 },
      color: '#F9FAFB'
    })
    .onClick(() => {
      if (item.action) {
        item.action()
      }
    })
  }
}

// 本地菜单项类
class LocalMenuItemData {
  iconText: string = ''
  labelText: string = ''
  badgeText: string = ''
  action?: () => void

  constructor(iconText: string, labelText: string, badgeText?: string, action?: () => void) {
    this.iconText = iconText
    this.labelText = labelText
    if (badgeText !== undefined) this.badgeText = badgeText
    this.action = action
  }
}
