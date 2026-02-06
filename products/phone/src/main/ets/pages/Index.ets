/**
 * 手机端主页面 - 使用底部导航栏
 * 完全还原React原型效果
 */
import {
  Constants,
  BreakpointType,
  BottomNavBar
} from '@ohos/common'
import { HomePage } from 'home'
import { PlanPage } from 'plan'
import { SocialPage } from 'social'
import { ProfilePage } from 'profile'
import { SplashPage } from './SplashPage'

@Entry
@Component
struct Index {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @StorageProp('statusBarHeight') statusBarHeight: number = 0
  @StorageProp('navigationBarHeight') navigationBarHeight: number = 0

  @State showSplash: boolean = true
  @State currentTab: string = Constants.NAV_HOME

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 主内容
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
          } else if (this.currentTab === Constants.NAV_PLAN) {
            PlanPage()
          } else if (this.currentTab === Constants.NAV_SOCIAL) {
            SocialPage()
          } else if (this.currentTab === Constants.NAV_PROFILE) {
            ProfilePage()
          }
        }
        .width('100%')
        .layoutWeight(1)

        // 底部导航栏
        BottomNavBar({
          currentTab: $currentTab,
          onTabChange: (tabId: string) => {
            this.currentTab = tabId
          }
        })

        // 导航栏安全区域占位
        Row()
          .width('100%')
          .height(this.navigationBarHeight)
          .backgroundColor(Color.White)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F9FAFB')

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
