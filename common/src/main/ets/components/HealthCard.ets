/**
 * 健康指数卡片组件 - 2x2布局
 * 完全还原React原型效果
 * 左侧：心率(1x1) + 睡眠(1x1)
 * 右侧：步数(1x2)
 */
import { Constants } from '../constants/Constants'
import { HealthData } from '../model/HealthData'
import { BreakpointType } from '../utils/BreakpointSystem'

@Component
export struct HealthCard {
  @ObjectLink healthData: HealthData
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      // 标题行
      Row() {
        Text('健康指数')
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 20 : 18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')

        Blank()

        Text('今日更新')
          .fontSize(12)
          .fontColor('#9CA3AF')
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 2x2 网格布局
      Row() {
        // 左列：心率 + 睡眠（各占1格）
        Column() {
          // 心率卡片
          this.HeartRateCard()

          // 间距
          Row().height(12)

          // 睡眠卡片
          this.SleepCard()
        }
        .layoutWeight(1)

        // 间距
        Row().width(12)

        // 右列：步数（占2格高度）
        this.StepsCard()
      }
      .width('100%')
      .height(this.currentBreakpoint === BreakpointType.LG ? 260 : 220)
    }
    .width('100%')
    .padding(this.currentBreakpoint === BreakpointType.LG ? 24 : 16)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetY: 2
    })
  }

  @Builder
  HeartRateCard() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        // 图标
        Text('❤️')
          .fontSize(28)

        Blank()

        // 数值
        Row(){
          Text(this.healthData.heartRate.bpm.toString())
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 32 : 28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text('BPM')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 2,left: 10 })
        }

        // 状态和趋势
        Row() {
          Text(this.healthData.heartRate.status)
            .fontSize(11)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .borderRadius(Constants.RADIUS_FULL)

          Blank()

          Text(`+${this.healthData.heartRate.trend}`)
            .fontSize(11)
            .fontColor('rgba(255, 255, 255, 0.7)')
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .width('100%')
      .height('100%')
      .padding(12)
      .alignItems(HorizontalAlign.Start)

      // 背景装饰图标
      Text('❤️')
        .fontSize(36)
        .opacity(0.2)
        .margin({ top: 8, right: 8 })
    }
    .width('100%')
    .layoutWeight(1)
    .borderRadius(Constants.RADIUS_MD)
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: [['#FB7185', 0], ['#EF4444', 1]]
    })
  }

  @Builder
  SleepCard() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        // 图标
        Text('😴')
          .fontSize(28)

        Blank()

        // 数值
        Row(){
          Text(this.healthData.sleep.hours.toString())
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 32 : 28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text('小时')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 2, left: 10 })
        }

        // 状态和趋势
        Row() {
          Text(this.healthData.sleep.quality)
            .fontSize(11)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .borderRadius(Constants.RADIUS_FULL)

          Blank()

          Text(`+${this.healthData.sleep.trend}h`)
            .fontSize(11)
            .fontColor('rgba(255, 255, 255, 0.7)')
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .width('100%')
      .height('100%')
      .padding(12)
      .alignItems(HorizontalAlign.Start)

      // 背景装饰图标
      Text('😴')
        .fontSize(36)
        .opacity(0.2)
        .margin({ top: 8, right: 8 })
    }
    .width('100%')
    .layoutWeight(1)
    .borderRadius(Constants.RADIUS_MD)
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: [['#818CF8', 0], ['#8B5CF6', 1]]
    })
  }

  @Builder
  StepsCard() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        // 图标
        Text('👟')
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 40 : 36)

        Blank()

        // 数值区域
        Row() {
          Text(this.healthData.steps.current.toLocaleString())
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 36 : 32)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text('步')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 4 ,left: 10})
        }
        .justifyContent(FlexAlign.Start)

        Blank()

        // 进度条区域
        Column() {
          Row() {
            Text(`今日目标 ${this.healthData.steps.target.toLocaleString()}步`)
              .fontSize(10)
              .fontColor('rgba(255, 255, 255, 0.8)')

            Blank()

            Text(`${Math.round(this.healthData.steps.progress)}%`)
              .fontSize(10)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
          }
          .width('100%')

          // 进度条
          Stack({ alignContent: Alignment.Start }) {
            // 背景
            Row()
              .width('100%')
              .height(8)
              .borderRadius(4)
              .backgroundColor('rgba(255, 255, 255, 0.2)')

            // 进度
            Row()
              .width(`${this.healthData.steps.progress}%`)
              .height(8)
              .borderRadius(4)
              .backgroundColor(Color.White)
          }
          .width('100%')
          .margin({ top: 8 })

          // 状态和趋势
          Row() {
            Text(`还差${this.healthData.steps.remaining.toLocaleString()}步`)
              .fontSize(11)
              .fontColor(Color.White)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .backgroundColor('rgba(255, 255, 255, 0.2)')
              .borderRadius(Constants.RADIUS_FULL)

            Blank()

            Text(`+${(this.healthData.steps.trend / 1000).toFixed(1)}k`)
              .fontSize(11)
              .fontColor('rgba(255, 255, 255, 0.7)')
          }
          .width('100%')
          .margin({ top: 8 })
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)

      // 背景装饰图标
      Text('👟')
        .fontSize(60)
        .opacity(0.2)
        .margin({ top: 12, right: 12 })
    }
    .layoutWeight(1)
    .height('100%')
    .borderRadius(Constants.RADIUS_MD)
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: [['#34D399', 0], ['#14B8A6', 1]]
    })
  }
}
