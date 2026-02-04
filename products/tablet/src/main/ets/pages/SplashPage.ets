/**
 * 平板端启动页组件 - 增强版
 * 完全还原React原型效果 + 平板特性增强
 */
import { Constants } from '@ohos/common'

@Component
export struct SplashPage {
  @State fadeOut: boolean = false
  @State progress: number = 0
  @State showFeatures: boolean = false

  private onFinish?: () => void
  private progressTimer: number = -1
  private finishTimer: number = -1

  private features: LocalFeatureItem[] = [
    new LocalFeatureItem('🏃', '智能运动追踪'),
    new LocalFeatureItem('❤️', '全面健康监测'),
    new LocalFeatureItem('🤖', 'AI智能助手'),
    new LocalFeatureItem('📊', '数据分析报告')
  ]

  aboutToAppear(): void {
    // 显示功能特性动画
    setTimeout(() => {
      this.showFeatures = true
    }, 300)

    // 进度条动画
    this.progressTimer = setInterval(() => {
      if (this.progress < 100) {
        this.progress += 4
      }
    }, 60)

    // 淡出动画
    setTimeout(() => {
      this.fadeOut = true
    }, 1800)

    // 完成回调
    this.finishTimer = setTimeout(() => {
      this.onFinish?.()
    }, 2300)
  }

  aboutToDisappear(): void {
    clearInterval(this.progressTimer)
    clearTimeout(this.finishTimer)
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      // 背景渐变
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [['#34D399', 0], ['#14B8A6', 0.5], ['#06B6D4', 1]]
        })

      // 装饰圆
      Circle()
        .width(800)
        .height(800)
        .fill('rgba(255, 255, 255, 0.05)')
        .position({ x: -200, y: -300 })

      Circle()
        .width(600)
        .height(600)
        .fill('rgba(255, 255, 255, 0.05)')
        .position({ x: '60%', y: '50%' })

      // 主内容 - 双栏布局
      Row() {
        // 左侧 - Logo和标题
        Column() {
          // Logo容器
          Stack({ alignContent: Alignment.Center }) {
            Stack({ alignContent: Alignment.Center }) {
              Text('❤️')
                .fontSize(72)
            }
            .width(140)
            .height(140)
            .borderRadius(36)
            .backgroundColor(Color.White)
            .shadow({
              radius: 24,
              color: 'rgba(0, 0, 0, 0.15)',
              offsetY: 8
            })
          }
          .width(168)
          .height(168)
          .borderRadius(44)
          .backgroundColor('rgba(255, 255, 255, 0.2)')

          // 标题
          Text(Constants.APP_NAME)
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ top: 40 })

          Text(Constants.APP_NAME_EN)
            .fontSize(24)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 12 })

          // 进度条
          Column() {
            Stack({ alignContent: Alignment.Start }) {
              Row()
                .width(280)
                .height(6)
                .borderRadius(3)
                .backgroundColor('rgba(255, 255, 255, 0.2)')

              Row()
                .width(`${this.progress}%`)
                .height(6)
                .borderRadius(3)
                .backgroundColor(Color.White)
                .animation({
                  duration: 100,
                  curve: Curve.EaseOut
                })
            }
            .width(280)

            Text('正在加载...')
              .fontSize(14)
              .fontColor('rgba(255, 255, 255, 0.6)')
              .margin({ top: 16 })
          }
          .margin({ top: 60 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)

        // 右侧 - 功能特性
        Column() {
          Text('功能亮点')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ bottom: 32 })

          ForEach(this.features, (feature: LocalFeatureItem, index: number) => {
            Row() {
              Stack({ alignContent: Alignment.Center }) {
                Text(feature.iconText)
                  .fontSize(28)
              }
              .width(56)
              .height(56)
              .borderRadius(16)
              .backgroundColor('rgba(255, 255, 255, 0.2)')

              Text(feature.titleText)
                .fontSize(18)
                .fontColor(Color.White)
                .margin({ left: 16 })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('rgba(255, 255, 255, 0.1)')
            .borderRadius(16)
            .margin({ bottom: 12 })
            .opacity(this.showFeatures ? 1 : 0)
            .translate({ x: this.showFeatures ? 0 : 50 })
            .animation({
              duration: 400,
              delay: index * 100,
              curve: Curve.EaseOut
            })
          })
        }
        .width(320)
        .padding(40)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .padding(60)

      // 版权信息
      Text(`© 2024 ${Constants.APP_NAME_EN} v${Constants.VERSION}`)
        .fontSize(14)
        .fontColor('rgba(255, 255, 255, 0.6)')
        .position({ x: '50%', y: '95%' })
        .translate({ x: '-50%' })
    }
    .width('100%')
    .height('100%')
    .opacity(this.fadeOut ? 0 : 1)
    .animation({
      duration: 500,
      curve: Curve.EaseOut
    })
  }
}

// 本地功能项类
class LocalFeatureItem {
  iconText: string = ''
  titleText: string = ''

  constructor(iconText: string, titleText: string) {
    this.iconText = iconText
    this.titleText = titleText
  }
}
