import { BreakpointType } from '../utils/BreakpointSystem';
import { Constants } from '../constants/Constants';

@CustomDialog
export struct DeviceDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('设备管理').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      Column() {
        Text('⌚').fontSize(100)
        Text('HUAWEI WATCH GT 4').fontSize(18).fontWeight(FontWeight.Bold).margin({ top: 16 })
        Text('已连接 | 电量 85%').fontSize(14).fontColor('#14B8A6').margin({ top: 8 })
        
        Button('解除绑定').backgroundColor('#FEE2E2').fontColor('#EF4444').margin({ top: 32 }).width('80%')
        
        Text('TODO: 补充更多真实设备数据').fontSize(12).fontColor('#9CA3AF').margin({ top: 20 })
      }
      .width('100%').padding(32).alignItems(HorizontalAlign.Center)
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 500 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }
}

@CustomDialog
export struct NotificationDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('消息通知').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      List() {
        ListItem() { this.NotifItem('📢', '系统通知', '您的周报已生成，点击查看本周运动总结。', '10:00', true) }
        ListItem() { this.NotifItem('❤️', '互动消息', '用户 "晨跑小队长" 赞了你的动态 "完成5公里"。', '昨天', false) }
        ListItem() { this.NotifItem('📅', '活动提醒', '您报名的 "线上马拉松" 将在 2 天后开始，请做好准备。', '2天前', false) }
        ListItem() { this.NotifItem('🏅', '成就解锁', '恭喜！您已达成 "连续运动7天" 成就。', '3天前', false) }
      }
      .width('100%').padding(16)
      
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 600 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder NotifItem(icon: string, title: string, content: string, time: string, isUnread: boolean) {
    Row() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Text(icon).fontSize(24).padding(10).backgroundColor('#F3F4F6').borderRadius(22)
        if (isUnread) {
          Circle().width(8).height(8).fill('#EF4444').margin({ top: 0, right: 0 })
        }
      }
      .margin({ right: 12 })

      Column() {
        Row() {
          Text(title).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#1F2937')
          Blank()
          Text(time).fontSize(12).fontColor('#9CA3AF')
        }
        .width('100%')
        
        Text(content).fontSize(14).fontColor('#6B7280').margin({ top: 4 }).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
    }
    .width('100%').padding({ top: 12, bottom: 12 }).border({ width: { bottom: 1 }, color: '#F3F4F6' })
  }
}

@CustomDialog
export struct AchievementDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('成就勋章').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      Scroll() {
        Column() {
          // 概览
          Row() {
            Column() {
              Text('15').fontSize(32).fontWeight(FontWeight.Bold).fontColor('#EAB308')
              Text('已获得').fontSize(12).fontColor('#9CA3AF')
            }
            Divider().vertical(true).height(30).color('#E5E7EB').margin({ left: 20, right: 20 })
            Column() {
              Text('3').fontSize(32).fontWeight(FontWeight.Bold).fontColor('#F97316')
              Text('本月新得').fontSize(12).fontColor('#9CA3AF')
            }
            Blank()
            Text('查看规则 >').fontSize(12).fontColor('#9CA3AF')
          }
          .width('100%').padding(20).backgroundColor('#FEFCE8').borderRadius(Constants.RADIUS_MD).margin({ bottom: 20 })

          Text('我的勋章').fontSize(16).fontWeight(FontWeight.Bold).width('100%').margin({ bottom: 12 })

          Grid() {
            GridItem() { this.BadgeItem('🏆', '首跑达成', '完成第一次跑步', true) }
            GridItem() { this.BadgeItem('🔥', '燃脂达人', '累计消耗10000千卡', true) }
            GridItem() { this.BadgeItem('🌟', '连续打卡', '连续运动7天', true) }
            GridItem() { this.BadgeItem('🏃', '半马挑战', '单次跑步21公里', false) }
            GridItem() { this.BadgeItem('🔒', '百公里', '累计跑步100公里', false) }
            GridItem() { this.BadgeItem('🧘', '瑜伽大师', '累计瑜伽100小时', false) }
          }
          .columnsTemplate('1fr 1fr 1fr')
          .rowsGap(20)
          .columnsGap(10)
        }
        .padding(20)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 500 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 500 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder BadgeItem(icon: string, name: string, desc: string, unlocked: boolean) {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Circle().width(70).height(70).fill(unlocked ? '#FEF3C7' : '#F3F4F6')
        Text(icon).fontSize(36).opacity(unlocked ? 1 : 0.3)
      }
      
      Text(name).fontSize(14).fontWeight(FontWeight.Medium).fontColor(unlocked ? '#1F2937' : '#9CA3AF').margin({ top: 8 })
      Text(desc).fontSize(10).fontColor('#9CA3AF').textAlign(TextAlign.Center).margin({ top: 2 })
    }
  }
}

@CustomDialog
export struct PrivacySettingsDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('隐私设置').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      List() {
        ListItem() { this.SwitchItem('向好友公开我的运动数据', true) }
        ListItem() { this.SwitchItem('允许通过手机号搜索我', false) }
        ListItem() { this.SwitchItem('个性化广告推荐', true) }
      }
      .width('100%').padding(16)
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder SwitchItem(title: string, isOn: boolean) {
    Row() {
      Text(title).fontSize(16).fontColor('#1F2937')
      Blank()
      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor('#14B8A6')
        .switchPointColor('#FFFFFF')
    }
    .width('100%').padding({ top: 12, bottom: 12 }).border({ width: { bottom: 1 }, color: '#F3F4F6' })
  }
}

@CustomDialog
export struct HelpFeedbackDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('帮助与反馈').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      List() {
        ListItem() { this.HelpItem('常见问题') }
        ListItem() { this.HelpItem('功能介绍') }
        ListItem() { this.HelpItem('联系客服') }
        ListItem() { this.HelpItem('意见反馈') }
      }
      .width('100%').padding(16)
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder HelpItem(title: string) {
    Row() {
      Text(title).fontSize(16).fontColor('#1F2937')
      Blank()
      Text('>').fontSize(16).fontColor('#D1D5DB')
    }
    .width('100%').padding({ top: 16, bottom: 16 }).border({ width: { bottom: 1 }, color: '#F3F4F6' })
  }
}

@CustomDialog
export struct AboutUsDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('关于我们').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      Column() {
        Text('❤️').fontSize(80).margin({ top: 32 })
        Text('HMHealthy').fontSize(20).fontWeight(FontWeight.Bold).margin({ top: 16 })
        Text('Version 2.0.1').fontSize(14).fontColor('#9CA3AF').margin({ top: 8 })
        
        Text('HMHealthy 是一款专注于个人健康管理的 HarmonyOS 应用，致力于为您提供全方位的运动健康服务。')
          .fontSize(14).fontColor('#6B7280').textAlign(TextAlign.Center).margin({ top: 24, left: 24, right: 24 })
          
        Blank()
        
        Text('Copyright © 2024 HMHealthy. All rights reserved.')
          .fontSize(12).fontColor('#D1D5DB').margin({ bottom: 24 })
      }
      .width('100%').layoutWeight(1).alignItems(HorizontalAlign.Center)
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 500 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }
}
