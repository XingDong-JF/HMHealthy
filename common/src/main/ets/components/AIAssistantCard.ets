/**
 * AI智能助手卡片组件
 * 完全还原React原型效果
 */
import { Constants } from '../constants/Constants'
import { BreakpointType } from '../utils/BreakpointSystem'

@Component
export struct AIAssistantCard {
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM
  @Prop suggestion: string = '根据您的健康数据，建议今天进行30分钟有氧运动'

  private onViewDetail?: () => void
  private onStartChat?: () => void

  build() {
    Column() {
      Row() {
        // AI图标
        Stack({ alignContent: Alignment.Center }) {
          Text('✨')
            .fontSize(28)
        }
        .width(this.currentBreakpoint === BreakpointType.LG ? 56 : 48)
        .height(this.currentBreakpoint === BreakpointType.LG ? 56 : 48)
        .borderRadius(this.currentBreakpoint === BreakpointType.LG ? 28 : 24)
        .backgroundColor('rgba(255, 255, 255, 0.2)')

        Column() {
          Text('AI 健康助手')
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 18 : 16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text(this.suggestion)
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 4 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })
      }
      .width('100%')

      // 按钮区域
      if (this.currentBreakpoint === BreakpointType.LG) {
        // 平板端：垂直排列
        Column() {
          Button('查看详情')
            .width('100%')
            .height(40)
            .fontSize(14)
            .fontColor(Color.White)
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .borderRadius(Constants.RADIUS_FULL)
            .margin({ top: 16 })
            .onClick(() => this.onViewDetail?.())

          Button('开始对话')
            .width('100%')
            .height(40)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#8B5CF6')
            .backgroundColor(Color.White)
            .borderRadius(Constants.RADIUS_FULL)
            .margin({ top: 8 })
            .onClick(() => this.onStartChat?.())
        }
      } else {
        // 手机端：水平排列
        Row() {
          Button('查看详情')
            .layoutWeight(1)
            .height(36)
            .fontSize(13)
            .fontColor(Color.White)
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .borderRadius(Constants.RADIUS_FULL)
            .onClick(() => this.onViewDetail?.())

          Button('开始对话')
            .layoutWeight(1)
            .height(36)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#8B5CF6')
            .backgroundColor(Color.White)
            .borderRadius(Constants.RADIUS_FULL)
            .margin({ left: 8 })
            .onClick(() => this.onStartChat?.())
        }
        .width('100%')
        .margin({ top: 16 })
      }
    }
    .width('100%')
    .padding(this.currentBreakpoint === BreakpointType.LG ? 20 : 16)
    .borderRadius(Constants.RADIUS_LG)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [['#8B5CF6', 0], ['#A855F7', 1]]
    })
    .shadow({
      radius: 16,
      color: 'rgba(139, 92, 246, 0.3)',
      offsetY: 8
    })
  }
}
