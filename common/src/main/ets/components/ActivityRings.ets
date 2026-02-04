/**
 * 活动环组件 - 嵌套环形进度图
 * 完全还原React原型效果
 * 用于展示运动、站立、步数等活动数据
 */
import { Constants } from '../constants/Constants'

@Component
export struct ActivityRings {
  @Prop exerciseProgress: number = 75    // 运动进度
  @Prop standingProgress: number = 90    // 站立进度
  @Prop stepsProgress: number = 60       // 步数进度

  @Prop exerciseCurrent: string = '45'
  @Prop exerciseTarget: string = '60分钟'
  @Prop standingCurrent: string = '9'
  @Prop standingTarget: string = '10小时'
  @Prop stepsCurrent: string = '6,000'
  @Prop stepsTarget: string = '10,000'

  @Prop ringSize: number = 128           // 环形图尺寸

  build() {
    Column() {
      // 嵌套环形图
      Stack({ alignContent: Alignment.Center }) {
        // 使用Canvas绘制嵌套环
        Canvas(this.canvasContext)
          .width(this.ringSize)
          .height(this.ringSize)
          .onReady(() => {
            this.drawRings()
          })

        // 中心图标
        Text('🔥')
          .fontSize(this.ringSize / 5)
      }
      .width(this.ringSize)
      .height(this.ringSize)

      // 数据列表
      Column() {
        // 运动
        this.ActivityItem('#F87171', '#FEF2F2', '运动', this.exerciseCurrent, this.exerciseTarget)

        // 站立
        this.ActivityItem('#4ADE80', '#F0FDF4', '站立', this.standingCurrent, this.standingTarget)

        // 步数
        this.ActivityItem('#60A5FA', '#EFF6FF', '步数', this.stepsCurrent, this.stepsTarget)
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  // Canvas上下文
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true))

  // 绘制嵌套环形
  private drawRings(): void {
    const ctx = this.canvasContext
    const centerX = this.ringSize / 2
    const centerY = this.ringSize / 2
    const strokeWidth = 10

    // 外圈 - 运动（红色）
    const radius1 = this.ringSize / 2 - strokeWidth / 2 - 2
    this.drawRing(ctx, centerX, centerY, radius1, strokeWidth, '#FEE2E2', '#F87171', this.exerciseProgress)

    // 中圈 - 站立（绿色）
    const radius2 = radius1 - strokeWidth - 4
    this.drawRing(ctx, centerX, centerY, radius2, strokeWidth, '#DCFCE7', '#4ADE80', this.standingProgress)

    // 内圈 - 步数（蓝色）
    const radius3 = radius2 - strokeWidth - 4
    this.drawRing(ctx, centerX, centerY, radius3, strokeWidth, '#DBEAFE', '#60A5FA', this.stepsProgress)
  }

  // 绘制单个环
  private drawRing(
    ctx: CanvasRenderingContext2D,
    cx: number,
    cy: number,
    radius: number,
    strokeWidth: number,
    bgColor: string,
    fgColor: string,
    progress: number
  ): void {
    // 背景环
    ctx.beginPath()
    ctx.arc(cx, cy, radius, 0, 2 * Math.PI)
    ctx.strokeStyle = bgColor
    ctx.lineWidth = strokeWidth
    ctx.stroke()

    // 进度环
    const startAngle = -Math.PI / 2  // 从12点钟方向开始
    const endAngle = startAngle + (progress / 100) * 2 * Math.PI

    ctx.beginPath()
    ctx.arc(cx, cy, radius, startAngle, endAngle)
    ctx.strokeStyle = fgColor
    ctx.lineWidth = strokeWidth
    ctx.lineCap = 'round'
    ctx.stroke()
  }

  @Builder
  ActivityItem(itemColor: string, bgColor: string, labelText: string, currentVal: string, targetVal: string) {
    Row() {
      // 颜色指示器
      Circle()
        .width(12)
        .height(12)
        .fill(itemColor)

      // 标签
      Text(labelText)
        .fontSize(14)
        .fontColor('#374151')
        .margin({ left: 12 })

      Blank()

      // 数值
      Row() {
        Text(currentVal)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')

        Text(`/${targetVal}`)
          .fontSize(12)
          .fontColor('#9CA3AF')
          .margin({ left: 2 })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(bgColor)
    .borderRadius(Constants.RADIUS_MD)
    .margin({ bottom: 8 })
  }
}

/**
 * 简化版环形进度 - 单个环
 */
@Component
export struct SingleRingProgress {
  @Prop progress: number = 75
  @Prop color: string = '#14B8A6'
  @Prop bgColor: string = '#E5E7EB'
  @Prop singleSize: number = 80
  @Prop strokeWidth: number = 8
  @Prop centerText: string = ''
  @Prop centerIcon: string = ''

  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true))

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Canvas(this.canvasContext)
        .width(this.singleSize)
        .height(this.singleSize)
        .onReady(() => {
          this.drawProgress()
        })

      // 中心内容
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

  private drawProgress(): void {
    const ctx = this.canvasContext
    const centerX = this.singleSize / 2
    const centerY = this.singleSize / 2
    const radius = this.singleSize / 2 - this.strokeWidth / 2

    // 背景环
    ctx.beginPath()
    ctx.arc(centerX, centerY, radius, 0, 2 * Math.PI)
    ctx.strokeStyle = this.bgColor
    ctx.lineWidth = this.strokeWidth
    ctx.stroke()

    // 进度环
    const startAngle = -Math.PI / 2
    const endAngle = startAngle + (this.progress / 100) * 2 * Math.PI

    ctx.beginPath()
    ctx.arc(centerX, centerY, radius, startAngle, endAngle)
    ctx.strokeStyle = this.color
    ctx.lineWidth = this.strokeWidth
    ctx.lineCap = 'round'
    ctx.stroke()
  }
}
