/**
 * 手机端入口Ability
 */
import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'
import { BreakpointSystem, BreakpointType } from '@ohos/common'

const TAG = 'PhoneAbility'
const DOMAIN = 0x0000

export default class PhoneAbility extends UIAbility {
  private breakpointSystem: BreakpointSystem = new BreakpointSystem()

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate')
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onDestroy')

    // 注销断点监听
    this.breakpointSystem.unregister()
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageCreate')

    // 设置全屏
    windowStage.getMainWindow().then((windowClass: window.Window) => {
      // 注册断点监听
      this.breakpointSystem.register(windowClass.getUIContext())

      // 设置沉浸式状态栏
      windowClass.setWindowLayoutFullScreen(true)

      // 获取状态栏和导航栏高度
      const avoidArea = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)

      AppStorage.setOrCreate('navigationBarHeight', px2vp(avoidArea.bottomRect.height))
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
