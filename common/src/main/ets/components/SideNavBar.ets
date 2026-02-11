/**
 * 平板端侧边导航栏
 * 完全还原React原型 SideNav.tsx
 */

import { AiChatDialog } from './AiChatDialog'
import { EditProfileDialog } from './EditProfileDialog'
import { SettingsDialog } from './SettingsDialog'
import { BreakpointType } from '../utils/BreakpointSystem'
import { UserRepository } from '../db/UserRepository'
import { UserData } from '../model/UserData'
import { DistributedFileUtil } from '../utils/DistributedFileUtil'
import { RdbManager } from '../db/RdbManager'
import relationalStore from '@ohos.data.relationalStore';

// 导航项数据类
class NavTabItem {
  id: string
  label: string
  icon: Resource | string

  constructor(id: string, label: string, icon: Resource | string) {
    this.id = id
    this.label = label
    this.icon = icon
  }
}

@Component
export struct SideNavBar {
  @Link currentTab: string
  @StorageProp('statusBarHeight') statusBarHeight: number = 0
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State userData: UserData = new UserData()
  @StorageProp('userDataUpdateTrigger') @Watch('onLocalUserDataChange') localUpdateTrigger: number = 0
  onTabChange: (tabId: string) => void = () => {}

  onLocalUserDataChange() {
    this.refreshUserData()
  }

  async refreshUserData() {
    this.userData = await UserRepository.getUser()
  }

  aiDialogController: CustomDialogController | null = null

  private editProfileDialogController: CustomDialogController = new CustomDialogController({
    builder: EditProfileDialog({ userData: $userData }),
    customStyle: true,
    alignment: DialogAlignment.Center,
    autoCancel: true
  })

  private settingsDialogController: CustomDialogController = new CustomDialogController({
    builder: SettingsDialog(),
    customStyle: true,
    alignment: DialogAlignment.Center,
    autoCancel: true
  })

  @StorageProp('isDBReady') @Watch('onDBReadyChange') isDBReady: boolean = false

  onDBReadyChange() {
    if (this.isDBReady) {
      this.refreshUserData();
      this.listenForUserDataChanges();
    }
  }

  async aboutToAppear() {
    // Attempt load if DB is already ready
    if (this.isDBReady) {
      this.userData = await UserRepository.getUser()
      this.listenForUserDataChanges()
    }
  }

  listenForUserDataChanges() {
    const store = RdbManager.getInstance().getStore()
    if (store) {
      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, async (devices) => {
        this.userData = await UserRepository.getUser()
      })
    }
  }

  private navTabs: NavTabItem[] = [
    new NavTabItem('home', '首页', '🏠'),
    new NavTabItem('plan', '运动计划', '📋'),
    new NavTabItem('social', '社交论坛', '💬'),
    new NavTabItem('profile', '个人中心', '👤')
  ]

  build() {
    Column() {
      // 状态栏避让
      Row()
        .height(this.statusBarHeight)
        .width('100%')
        .backgroundColor(Color.Transparent)

      // Logo 区域 - 对应 React 的 p-6 border-b
      Row() {
        // Logo图标
        Stack({ alignContent: Alignment.Center }) {
          Text('❤️')
            .fontSize(24)
            .fontColor(Color.White)
        }
        .width(48)
        .height(48)
        .borderRadius(12)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [['#14B8A6', 0], ['#10B981', 1]]
        })
        .shadow({
          radius: 8,
          color: 'rgba(20, 184, 166, 0.3)',
          offsetY: 4
        })

        Column() {
          Text('鸿蒙健康')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')

          Text('HarmonyOS Health')
            .fontSize(11)
            .fontColor('#9CA3AF')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')
      .padding(24)
      .border({
        width: { bottom: 1 },
        color: '#F3F4F6'
      })

      // 导航菜单 - 对应 React 的 flex-1 py-4 px-3
      Column() {
        ForEach(this.navTabs, (tab: NavTabItem) => {
          this.NavItem(tab)
        })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 16, bottom: 16 })
      .layoutWeight(1)

      // AI助手卡片 - 对应 React 的 快捷操作
      Column() {
        Row() {
          Text('✨')
            .fontSize(16)
          Text('AI 助手')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ left: 8 })
        }
        .width('100%')
        .margin({ bottom: 8 })

        Text('获取个性化运动建议')
          .fontSize(12)
          .fontColor('rgba(255, 255, 255, 0.8)')
          .width('100%')

        Button('开始对话')
          .type(ButtonType.Normal)
          .fontSize(13)
          .fontColor(Color.White)
          .backgroundColor('rgba(255, 255, 255, 0.2)')
          .borderRadius(8)
          .width('100%')
          .height(36)
          .margin({ top: 12 })
          .onClick(() => {
            this.aiDialogController = new CustomDialogController({
              builder: AiChatDialog({
                promptType: 'chat'
              }),
              alignment: DialogAlignment.Center,
              customStyle: true
            })
            this.aiDialogController.open()
          })
      }
      .width('90%')
      .padding(16)
      .margin({ left: 16, right: 16, bottom: 8 })
      .borderRadius(12)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [['#8B5CF6', 0], ['#7C3AED', 1]]
      })

      // 用户信息 - 对应 React 的底部用户信息
      Row() {
        // 头像
        Stack({ alignContent: Alignment.Center }) {
          if (this.userData.avatar.length > 2 && (this.userData.avatar.startsWith('http') || this.userData.avatar.startsWith('file') || this.userData.avatar.startsWith('datashare'))) {
             Image(this.userData.avatar)
               .width(40)
               .height(40)
               .borderRadius(20)
               .objectFit(ImageFit.Cover)
          } else if (this.userData.avatar && !this.userData.avatar.includes('/') && this.userData.avatar.includes('.')) {
             Image(DistributedFileUtil.resolveImagePath(this.userData.avatar))
               .width(40)
               .height(40)
               .borderRadius(20)
               .objectFit(ImageFit.Cover)
          } else {
             Text(this.userData.avatar)
               .fontSize(20)
          }
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [['#FB923C', 0], ['#EC4899', 1]]
        })

        Column() {
          Text(this.userData.nickname)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(this.userData.membership.level || 'VIP会员')
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })
        .onClick(() => {
          this.editProfileDialogController.open()
        })

        // 设置按钮
        Text('⚙️')
          .fontSize(18)
          .onClick(() => {
            this.settingsDialogController.open()
          })
      }
      .width('100%')
      .padding(16)
      .border({
        width: { top: 1 },
        color: '#F3F4F6'
      })
    }
    .width(256) // React: w-64 = 256px
    .height('100%')
    .backgroundColor(Color.White)
    .border({
      width: { right: 1 },
      color: '#F3F4F6'
    })
  }

  @Builder
  NavItem(tab: NavTabItem) {
    Row() {
      Text(tab.icon as string)
        .fontSize(20)

      Text(tab.label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.currentTab === tab.id ? Color.White : '#4B5563')
        .margin({ left: 12 })

      Blank()

      // 选中指示点
      if (this.currentTab === tab.id) {
        Circle()
          .width(8)
          .height(8)
          .fill(Color.White)
      }
    }
    .width('100%')
    .height(52)
    .padding({ left: 16, right: 16 })
    .borderRadius(12)
    .backgroundColor(this.currentTab === tab.id ? '#14B8A6' : Color.Transparent)
    .linearGradient(this.currentTab === tab.id ? {
      direction: GradientDirection.Right,
      colors: [['#14B8A6', 0], ['#10B981', 1]]
    } : {
      colors: [['transparent', 0], ['transparent', 1]]
    })
    .shadow(this.currentTab === tab.id ? {
      radius: 8,
      color: 'rgba(20, 184, 166, 0.3)',
      offsetY: 4
    } : {
      radius: 0,
      color: 'transparent',
      offsetY: 0
    })
    .margin({ bottom: 4 })
    .onClick(() => {
      this.onTabChange(tab.id)
    })
  }
}