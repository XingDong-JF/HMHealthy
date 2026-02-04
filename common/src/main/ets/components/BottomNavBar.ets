/**
 * 底部导航栏组件 - 用于手机端
 * 完全还原React原型效果
 */
import { Constants } from '../constants/Constants'

/**
 * 导航项接口
 */
export interface NavItem {
  id: string
  label: string
  icon: Resource
  iconSelected: Resource
}

@Component
export struct BottomNavBar {
  @Link currentTab: string
  private onTabChange?: (tabId: string) => void

  build() {
    Column() {
      Row() {
        this.NavTabItem(Constants.NAV_HOME, '首页', '🏠')
        this.NavTabItem(Constants.NAV_PLAN, '运动计划', '📋')
        this.NavTabItem(Constants.NAV_SOCIAL, '社交论坛', '💬')
        this.NavTabItem(Constants.NAV_PROFILE, '个人中心', '👤')
      }
      .width('100%')
      .padding({top:4})
      .height(Constants.BOTTOM_NAV_HEIGHT)
      .justifyContent(FlexAlign.SpaceAround)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .border({
      width: { top: 1 },
      color: '#F3F4F6'
    })
  }

  @Builder
  NavTabItem(id: string, labelText: string, iconText: string) {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Text(iconText)
          .fontSize(24)
          .opacity(this.currentTab === id ? 1 : 0.5)
      }
      .width(28)
      .height(28)
      .scale({
        x: this.currentTab === id ? 1.1 : 1,
        y: this.currentTab === id ? 1.1 : 1
      })
      .animation({
        duration: Constants.ANIMATION_FAST,
        curve: Curve.EaseOut
      })

      Text(labelText)
        .fontSize(11)
        .fontColor(this.currentTab === id ? Constants.COLOR_PRIMARY : '#9CA3AF')
        .fontWeight(this.currentTab === id ? FontWeight.Medium : FontWeight.Normal)
        .margin({ top: 4 })

      // 选中指示点
      Circle()
        .width(4)
        .height(4)
        .fill(Constants.COLOR_PRIMARY)
        .margin({ top: 4 })
        .opacity(this.currentTab === id ? 1 : 0)
    }
    .height('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (this.currentTab !== id) {
        this.currentTab = id
        this.onTabChange?.(id)
      }
    })
  }
}

/**
 * 底部导航栏构建器
 */
@Builder
export function BottomNavBarBuilder(
  currentTab: string,
  onTabChange: (tabId: string) => void
) {
  Row() {
    NavTabItemBuilder(Constants.NAV_HOME, '首页', '🏠', currentTab, onTabChange)
    NavTabItemBuilder(Constants.NAV_PLAN, '运动计划', '📋', currentTab, onTabChange)
    NavTabItemBuilder(Constants.NAV_SOCIAL, '社交论坛', '💬', currentTab, onTabChange)
    NavTabItemBuilder(Constants.NAV_PROFILE, '个人中心', '👤', currentTab, onTabChange)
  }
  .width('100%')
  .height(Constants.BOTTOM_NAV_HEIGHT)
  .justifyContent(FlexAlign.SpaceAround)
  .backgroundColor(Color.White)
  .border({
    width: { top: 1 },
    color: '#F3F4F6'
  })
}

@Builder
function NavTabItemBuilder(
  id: string,
  labelText: string,
  iconText: string,
  currentTab: string,
  onTabChange: (tabId: string) => void
) {
  Column() {
    Text(iconText)
      .fontSize(24)
      .opacity(currentTab === id ? 1 : 0.5)

    Text(labelText)
      .fontSize(11)
      .fontColor(currentTab === id ? '#14B8A6' : '#9CA3AF')
      .fontWeight(currentTab === id ? FontWeight.Medium : FontWeight.Normal)
      .margin({ top: 4 })

    // 选中指示点
    if (currentTab === id) {
      Circle()
        .width(4)
        .height(4)
        .fill('#14B8A6')
        .margin({ top: 4 })
    }
  }
  .height('100%')
  .layoutWeight(1)
  .justifyContent(FlexAlign.Center)
  .onClick(() => {
    if (currentTab !== id) {
      onTabChange(id)
    }
  })
}