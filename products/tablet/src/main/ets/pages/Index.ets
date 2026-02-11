/**
 * 平板端主页面 - 使用侧边导航栏
 * 完全还原React原型效果
 */
import {
  Constants,
  BreakpointType,
  SideNavBar
} from '@ohos/common'
import { HomePage } from 'home'
import { PlanPage } from 'plan'
import { SocialPage } from 'social'
import { ProfilePage } from 'profile'
import { SplashPage } from './SplashPage'

@Entry
@Component
struct Index {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.LG
  @StorageProp('statusBarHeight') statusBarHeight: number = 0

  @State showSplash: boolean = true
  @StorageLink('currentTab') currentTab: string = Constants.NAV_HOME

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 主内容
      Row() {
        // 侧边导航栏
        SideNavBar({
          currentTab: $currentTab,
          onTabChange: (tabId: string) => {
            this.currentTab = tabId
          }
        })

        // 页面内容区域
        Column() {
          // 状态栏占位
          Row()
            .width('100%')
            .height(this.statusBarHeight)
            .backgroundColor(this.getStatusBarColor())

          // 页面内容
          Stack({ alignContent: Alignment.TopStart }) {
            if (this.currentTab === Constants.NAV_HOME) {
              HomePage({ currentTab: $currentTab })
                .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
            } else if (this.currentTab === Constants.NAV_PLAN) {
              PlanPage()
                .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
            } else if (this.currentTab === Constants.NAV_SOCIAL) {
              SocialPage()
                .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
            } else if (this.currentTab === Constants.NAV_PROFILE) {
              ProfilePage()
                .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
            }
          }
          .width('100%')
          .layoutWeight(1)
        }
        .layoutWeight(1)
        .backgroundColor('#F9FAFB')
      }
      .width('100%')
      .height('100%')

      // 启动页
      if (this.showSplash) {
        SplashPage({
          onFinish: () => {
            this.showSplash = false
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }

  private getStatusBarColor(): ResourceColor {
    switch (this.currentTab) {
      case Constants.NAV_PLAN:
        return '#14B8A6'
      case Constants.NAV_PROFILE:
        return '#14B8A6'
      default:
        return '#F9FAFB'
    }
  }
}
