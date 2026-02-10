/**
 * 活动环组件 — 重新设计
 *
 * 使用系统 Progress({ type: ProgressType.Ring }) 替代 Canvas：
 *   - 原生支持 @Prop 值变化时自动过渡动画
 *   - 不依赖 setInterval / @State private / @Builder 转发
 *   - 文字直接内联绑定 @Prop，保证环/数字始终同步
 */
import { Constants } from '../constants/Constants'

@Component
export struct ActivityRings {
  // ===== 父组件传入的实际数值 =====
  @Prop exerciseValue: number = 0      // 运动分钟
  @Prop exerciseMax: number = 60
  @Prop standingValue: number = 0      // 站立小时
  @Prop standingMax: number = 10
  @Prop stepsValue: number = 0         // 步数
  @Prop stepsMax: number = 10000
  @Prop ringSize: number = 128

  // 环宽度
  private sw: number = 10
  // 各环间距
  private gap: number = 6

  build() {
    Column() {
      // ===== 三层嵌套环 =====
      Stack({ alignContent: Alignment.Center }) {
        // 外圈 — 运动（红色）
        Progress({
          value: Math.min(this.exerciseValue, this.exerciseMax),
          total: this.exerciseMax,
          type: ProgressType.Ring
        })
          .width(this.ringSize)
          .height(this.ringSize)
          .style({ strokeWidth: this.sw, shadow: false, enableSmoothEffect: true })
          .color('#F87171')
          .backgroundColor('#FEE2E2')

        // 中圈 — 站立（绿色）
        Progress({
          value: Math.min(this.standingValue, this.standingMax),
          total: this.standingMax,
          type: ProgressType.Ring
        })
          .width(this.ringSize - (this.sw + this.gap) * 2)
          .height(this.ringSize - (this.sw + this.gap) * 2)
          .style({ strokeWidth: this.sw, shadow: false, enableSmoothEffect: true })
          .color('#4ADE80')
          .backgroundColor('#DCFCE7')

        // 内圈 — 步数（蓝色）
        Progress({
          value: Math.min(this.stepsValue, this.stepsMax),
          total: this.stepsMax,
          type: ProgressType.Ring
        })
          .width(this.ringSize - (this.sw + this.gap) * 4)
          .height(this.ringSize - (this.sw + this.gap) * 4)
          .style({ strokeWidth: this.sw, shadow: false, enableSmoothEffect: true })
          .color('#60A5FA')
          .backgroundColor('#DBEAFE')

        // 中心图标
        Text('🔥')
          .fontSize(this.ringSize / 6)
      }
      .width(this.ringSize)
      .height(this.ringSize)

      // ===== 数据列表（直接引用 @Prop，不经 @Builder 转发） =====
      Column() {
        // 运动
        Row() {
          Circle().width(12).height(12).fill('#F87171')
          Text('运动').fontSize(14).fontColor('#374151').margin({ left: 12 })
          Blank()
          Row() {
            Text(`${Math.round(this.exerciseValue)}`)
              .fontSize(14).fontWeight(FontWeight.Bold).fontColor('#1F2937')
            Text(`/${this.exerciseMax}分钟`)
              .fontSize(12).fontColor('#9CA3AF').margin({ left: 2 })
          }
        }
        .width('100%').padding(12).backgroundColor('#FEF2F2')
        .borderRadius(Constants.RADIUS_MD).margin({ bottom: 8 })

        // 站立
        Row() {
          Circle().width(12).height(12).fill('#4ADE80')
          Text('站立').fontSize(14).fontColor('#374151').margin({ left: 12 })
          Blank()
          Row() {
            Text(`${Math.round(this.standingValue)}`)
              .fontSize(14).fontWeight(FontWeight.Bold).fontColor('#1F2937')
            Text(`/${this.standingMax}小时`)
              .fontSize(12).fontColor('#9CA3AF').margin({ left: 2 })
          }
        }
        .width('100%').padding(12).backgroundColor('#F0FDF4')
        .borderRadius(Constants.RADIUS_MD).margin({ bottom: 8 })

        // 步数
        Row() {
          Circle().width(12).height(12).fill('#60A5FA')
          Text('步数').fontSize(14).fontColor('#374151').margin({ left: 12 })
          Blank()
          Row() {
            Text(this.fmtSteps(Math.round(this.stepsValue)))
              .fontSize(14).fontWeight(FontWeight.Bold).fontColor('#1F2937')
            Text(`/${this.fmtSteps(this.stepsMax)}`)
              .fontSize(12).fontColor('#9CA3AF').margin({ left: 2 })
          }
        }
        .width('100%').padding(12).backgroundColor('#EFF6FF')
        .borderRadius(Constants.RADIUS_MD).margin({ bottom: 8 })
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 格式化步数（加千分位逗号）
   */
  private fmtSteps(n: number): string {
    if (n >= 1000) {
      return Math.floor(n / 1000).toString() + ',' + (n % 1000).toString().padStart(3, '0')
    }
    return n.toString()
  }
}

/**
 * 简化版单环进度（使用 Progress.Ring 系统组件）
 */
@Component
export struct SingleRingProgress {
  @Prop progress: number = 0
  @Prop color: string = '#14B8A6'
  @Prop bgColor: string = '#E5E7EB'
  @Prop singleSize: number = 80
  @Prop strokeWidth: number = 8
  @Prop centerText: string = ''
  @Prop centerIcon: string = ''

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Progress({
        value: Math.min(this.progress, 100),
        total: 100,
        type: ProgressType.Ring
      })
        .width(this.singleSize)
        .height(this.singleSize)
        .style({ strokeWidth: this.strokeWidth, shadow: false, enableSmoothEffect: true })
        .color(this.color)
        .backgroundColor(this.bgColor)

      if (this.centerIcon !== '') {
        Text(this.centerIcon)
          .fontSize(this.singleSize / 3)
      } else if (this.centerText !== '') {
        Text(this.centerText)
          .fontSize(this.singleSize / 4)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
      }
    }
    .width(this.singleSize)
    .height(this.singleSize)
  }
}
