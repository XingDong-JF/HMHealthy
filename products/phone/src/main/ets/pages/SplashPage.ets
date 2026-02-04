/**
 * 手机端启动页组件
 * 完全还原React原型效果
 */
import { Constants } from '@ohos/common'

@Component
export struct SplashPage {
  @State fadeOut: boolean = false
  @State progress: number = 0

  private onFinish?: () => void
  private progressTimer: number = -1
  private finishTimer: number = -1

  aboutToAppear(): void {
    // 进度条动画
    this.progressTimer = setInterval(() => {
      if (this.progress < 100) {
        this.progress += 5
      }
    }, 70)

    // 淡出动画
    setTimeout(() => {
      this.fadeOut = true
    }, 1500)

    // 完成回调
    this.finishTimer = setTimeout(() => {
      this.onFinish?.()
    }, Constants.SPLASH_DURATION)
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

      // 装饰圆 - 左上角
      Circle()
        .width('150%')
        .height('150%')
        .fill('rgba(255, 255, 255, 0.05)')
        .position({ x: '-50%', y: '-75%' })

      // 装饰圆 - 右下角
      Circle()
        .width('150%')
        .height('150%')
        .fill('rgba(255, 255, 255, 0.05)')
        .position({ x: '0%', y: '50%' })

      // 主内容
      Column() {
        // Logo容器
        Stack({ alignContent: Alignment.Center }) {
          // 外圈半透明背景
          Stack({ alignContent: Alignment.Center }) {
            // 内圈白色背景 + Logo
            Stack({ alignContent: Alignment.Center }) {
              Text('❤️')
                .fontSize(56)
            }
            .width(96)
            .height(96)
            .borderRadius(24)
            .backgroundColor(Color.White)
            .shadow({
              radius: 20,
              color: 'rgba(0, 0, 0, 0.15)',
              offsetY: 8
            })
          }
          .width(120)
          .height(120)
          .borderRadius(32)
          .backgroundColor('rgba(255, 255, 255, 0.2)')
        }

        // 品牌名称
        Text(Constants.APP_NAME)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .margin({ top: 32 })

        Text(Constants.APP_NAME_EN)
          .fontSize(18)
          .fontColor('rgba(255, 255, 255, 0.8)')
          .margin({ top: 8 })

        // 进度条
        Column() {
          Stack({ alignContent: Alignment.Start }) {
            Row()
              .width(200)
              .height(4)
              .borderRadius(2)
              .backgroundColor('rgba(255, 255, 255, 0.2)')

            Row()
              .width(`${this.progress}%`)
              .height(4)
              .borderRadius(2)
              .backgroundColor(Color.White)
              .animation({
                duration: 100,
                curve: Curve.EaseOut
              })
          }
          .width(200)

          Text('正在加载...')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .margin({ top: 12 })
        }
        .margin({ top: 48 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 100, bottom: 100 })

      // 底部版权
      Text(`© 2024 ${Constants.APP_NAME_EN}`)
        .fontSize(12)
        .fontColor('rgba(255, 255, 255, 0.6)')
        .position({ x: '50%', y: '92%' })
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
