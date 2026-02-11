import { Constants } from '../constants/Constants';
import { BreakpointType } from '../utils/BreakpointSystem';

@CustomDialog
export struct SettingsDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  
  // Use AppStorage to navigate to Profile tab
  @StorageLink('currentTab') currentTab: string = Constants.NAV_HOME

  private settingsItems: LocalMenuItemData[] = [
    new LocalMenuItemData('🎨', '主题外观', '', (): void => this.navigateToProfileSettings()),
    new LocalMenuItemData('🔒', '隐私设置', '', (): void => this.navigateToProfileSettings()),
    new LocalMenuItemData('❓', '帮助与反馈', '', (): void => this.navigateToProfileSettings()),
    new LocalMenuItemData('ℹ️', '关于我们', 'v2.0.1', (): void => this.navigateToProfileSettings())
  ]
  
  navigateToProfileSettings() {
    // 1. Close the dialog
    this.controller.close()
    
    // 2. Switch to Profile tab
    this.currentTab = Constants.NAV_PROFILE
    
    // 3. Trigger scroll to bottom (using a separate AppStorage key if needed, or relying on user finding it)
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
