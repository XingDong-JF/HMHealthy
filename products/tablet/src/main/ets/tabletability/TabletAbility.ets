/**
 * 平板端入口Ability
 */
import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'
import { notificationManager } from '@kit.NotificationKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { BreakpointSystem, BreakpointType, RdbManager, SocialRepository, PlanRepository, NotificationUtil } from '@ohos/common'

const TAG = 'TabletAbility'
const DOMAIN = 0x0000

export default class TabletAbility extends UIAbility {
  private breakpointSystem: BreakpointSystem = new BreakpointSystem()

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate')
    AppStorage.setOrCreate('currentBreakpoint', BreakpointType.LG)
    
    // 初始化AI建议缓存
    AppStorage.setOrCreate('aiSuggestion', 'AI正在思考中...')
    AppStorage.setOrCreate('lastSuggestionTime', 0)
    
    // 初始化数据库和数据
    AppStorage.setOrCreate('isDBReady', false)
    this.initData()
    
    // 初始化通知渠道
    NotificationUtil.initNotificationSlots()
  }

  async initData() {
    try {
      await RdbManager.getInstance().init(this.context)
      await SocialRepository.initData()
      await PlanRepository.initData()
      await SocialRepository.getPosts() 
      AppStorage.setOrCreate('isDBReady', true)
      hilog.info(DOMAIN, TAG, 'Data initialized successfully')
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to initialize data: %{public}s', JSON.stringify(err) ?? '')
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onDestroy')
    this.breakpointSystem.unregister()
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageCreate')

    // 设置窗口
    windowStage.getMainWindow().then((windowClass: window.Window) => {
      // 注册断点监听
      this.breakpointSystem.register(windowClass.getUIContext())

      // 设置沉浸式
      windowClass.setWindowLayoutFullScreen(true)

      // 获取安全区域
      const avoidArea = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
      AppStorage.setOrCreate('statusBarHeight', px2vp(avoidArea.topRect.height))
      AppStorage.setOrCreate('navigationBarHeight', px2vp(avoidArea.bottomRect.height))
    })

    // 请求通知权限（必须在 WindowStage 创建后才能弹出系统授权弹窗）
    notificationManager.requestEnableNotification(this.context).then(() => {
      hilog.info(DOMAIN, TAG, 'Notification permission granted')
    }).catch((err: BusinessError) => {
      hilog.warn(DOMAIN, TAG, 'Notification permission denied or already set. Code: %{public}d', err.code)
    })

    // 加载首页
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '')
        return
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.')
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onForeground')
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onBackground')
  }
}
