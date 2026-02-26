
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
      // 纯黑背景适配圆形屏幕
      Circle({ width: '100%', height: '100%' })
        .fill(Color.Black)

      // 背景渐变 (适配圆形)
      Circle({ width: '100%', height: '100%' })
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [['#34D399', 0], ['#14B8A6', 0.5], ['#06B6D4', 1]]
        })
        .opacity(0.3) // 降低不透明度以适应黑色底色，保持 Watch 风格

      // 装饰圆 - 左上角
      Circle()
        .width('120%')
        .height('120%')
        .fill('rgba(255, 255, 255, 0.05)')
        .position({ x: '-30%', y: '-50%' })

      // 装饰圆 - 右下角
      Circle()
        .width('120%')
        .height('120%')
        .fill('rgba(255, 255, 255, 0.05)')
        .position({ x: '10%', y: '30%' })

      // 主内容
      Column() {
        // Logo容器
        Stack({ alignContent: Alignment.Center }) {
          // 外圈半透明背景
          Stack({ alignContent: Alignment.Center }) {
            // 内圈白色背景 + Logo
            Stack({ alignContent: Alignment.Center }) {
              Text('❤️')
                .fontSize(36) // 缩小以适配手表
            }
            .width(64)
            .height(64)
            .borderRadius(16)
            .backgroundColor(Color.White)
            .shadow({
              radius: 10,
              color: 'rgba(0, 0, 0, 0.15)',
              offsetY: 4
            })
          }
          .width(80)
          .height(80)
          .borderRadius(24)
          .backgroundColor('rgba(255, 255, 255, 0.2)')
        }

        // 品牌名称
        Text(Constants.APP_NAME)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .margin({ top: 16 })

        Text(Constants.APP_NAME_EN)
          .fontSize(12)
          .fontColor('rgba(255, 255, 255, 0.8)')
          .margin({ top: 4 })
          .letterSpacing(1)
      }
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .opacity(this.fadeOut ? 0 : 1)
    .animation({ duration: 500 })
  }
}
