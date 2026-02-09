import { BreakpointType } from '../utils/BreakpointSystem';
import { Constants } from '../constants/Constants';
import promptAction from '@ohos.promptAction';

@CustomDialog
export struct ThemeDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('主题外观').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      Row() {
        this.ThemeOption('浅色模式', '#FFFFFF', true)
        this.ThemeOption('深色模式', '#1F2937', false)
      }
      .width('100%').justifyContent(FlexAlign.SpaceAround).padding(20)
      
      Text('TODO: 实现真实主题切换').fontSize(12).fontColor('#9CA3AF').margin({ top: 20 })
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 300 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder ThemeOption(name: string, color: string, selected: boolean) {
    Column() {
      Circle().width(60).height(60).fill(color).stroke('#E5E7EB').strokeWidth(1)
      Text(name).fontSize(14).fontColor(selected ? '#14B8A6' : '#6B7280').margin({ top: 8 })
      if (selected) {
        Text('✓').fontSize(12).fontColor('#14B8A6').margin({ top: 4 })
      }
    }
  }
}

@CustomDialog
export struct RecentAchievementDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('最近成就详情').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('✕').fontSize(20).fontColor('#9CA3AF').onClick((): void => this.controller.close())
      }
      .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })

      Scroll() {
        Column() {
          Stack({ alignContent: Alignment.Center }) {
            Circle().width(120).height(120).fill('#FEF3C7')
            Text('🏆').fontSize(60)
          }

          Text('连续运动7天').fontSize(24).fontWeight(FontWeight.Bold).margin({ top: 24 }).fontColor('#1F2937')
          
          Row() {
            Text('📅 达成时间: 2023-10-25').fontSize(14).fontColor('#6B7280')
          }
          .margin({ top: 12 })
          
          Text('坚持就是胜利！继续保持！').fontSize(16).fontColor('#14B8A6').margin({ top: 8 })
          
          Button('分享成就')
            .backgroundColor('#14B8A6')
            .fontColor(Color.White)
            .margin({ top: 20 })
            .width('70%')
            .height(45)
            .onClick(() => {
              promptAction.showToast({ message: '已复制分享链接', duration: 2000 });
            })
        }
        .width('100%').padding(20).alignItems(HorizontalAlign.Center)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }
}
