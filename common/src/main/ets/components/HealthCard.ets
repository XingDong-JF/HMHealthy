/**
 * 健康指数卡片组件
 * 增强：顶部综合评分 + 维度详情 + 预警 + 原有心率/睡眠/步数 2x2 网格
 * 手机端与平板端自适应布局
 */
import { Constants } from '../constants/Constants'
import { HealthData } from '../model/HealthData'
import { BreakpointType } from '../utils/BreakpointSystem'
import { DimensionScore, HealthAlert } from '../utils/HealthScoreUtil'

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

        if (this.healthData.isRealData) {
          Row() {
            Text(this.healthData.scoreTrendText)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.healthData.scoreTrendColor)
            Text(' · ')
              .fontSize(12)
              .fontColor('#D1D5DB')
            Text('实时检测')
              .fontSize(12)
              .fontColor('#9CA3AF')
          }
        } else {
          Text('今日更新')
            .fontSize(12)
            .fontColor('#9CA3AF')
        }
      }
      .width('100%')
      .margin({ bottom: 12 })

      // ===== 综合健康评分区域 =====
      if (this.healthData.isRealData) {
        this.HealthScoreSection()
      }

      // 2x2 网格布局（原有心率/睡眠/步数卡片）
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

      // ===== 预警区域 =====
      if (this.healthData.isRealData && this.healthData.alerts.length > 0) {
        this.AlertsSection()
      }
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

  /**
   * 综合评分区域
   */
  @Builder
  HealthScoreSection() {
    Column() {
      if (this.currentBreakpoint === BreakpointType.LG) {
        // 平板端：评分圆环 + 维度横排
        Row() {
          // 评分圆环
          this.ScoreRing()

          Column() {
            Text(this.healthData.healthSuggestion)
              .fontSize(13)
              .fontColor('#6B7280')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ bottom: 12 })

            // 维度列表
            this.DimensionsList()
          }
          .layoutWeight(1)
          .margin({ left: 20 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
      } else {
        // 手机端：评分居中 + 维度纵排
        Row() {
          this.ScoreRing()

          Column() {
            Text(this.healthData.healthLevel)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.healthData.healthLevelColor)

            Text(this.healthData.healthSuggestion)
              .fontSize(12)
              .fontColor('#6B7280')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 16 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 维度列表 (统一使用详细列表)
        Column() {
          this.DimensionsList()
        }
        .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding({ bottom: 16 })
    .margin({ bottom: 12 })
    .border({
      width: { bottom: 1 },
      color: '#F3F4F6'
    })
  }

  /**
   * 评分圆环
   */
  @Builder
  ScoreRing() {
    Stack({ alignContent: Alignment.Center }) {
      // 背景圆环
      Circle()
        .width(this.currentBreakpoint === BreakpointType.LG ? 88 : 72)
        .height(this.currentBreakpoint === BreakpointType.LG ? 88 : 72)
        .fill(Color.Transparent)
        .stroke('#F3F4F6')
        .strokeWidth(6)

      // 进度圆环（通过背景色模拟）
      Circle()
        .width(this.currentBreakpoint === BreakpointType.LG ? 88 : 72)
        .height(this.currentBreakpoint === BreakpointType.LG ? 88 : 72)
        .fill(Color.Transparent)
        .stroke(this.healthData.healthLevelColor)
        .strokeWidth(6)
        .strokeDashArray([
          (this.healthData.healthScore / 100) * (this.currentBreakpoint === BreakpointType.LG ? 276 : 207),
          this.currentBreakpoint === BreakpointType.LG ? 276 : 207
        ])
        .rotate({ angle: -90 })
        .animation({ duration: 800, curve: Curve.EaseOut })

      // 分数文字
      Column() {
        Text(this.healthData.healthScore.toString())
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 28 : 22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.healthData.healthLevelColor)

        Text('分')
          .fontSize(10)
          .fontColor('#9CA3AF')
          .margin({ top: -2 })
      }
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 88 : 72)
    .height(this.currentBreakpoint === BreakpointType.LG ? 88 : 72)
  }

  /**
   * 维度评分列表（平板端用）
   */
  @Builder
  DimensionsList() {
    Column() {
      ForEach(this.healthData.dimensions, (dim: DimensionScore) => {
        Row() {
          Text(dim.icon)
            .fontSize(14)
          Text(dim.label)
            .fontSize(12)
            .fontColor('#6B7280')
            .margin({ left: 6 })
          Blank()
          // 进度条
          Stack({ alignContent: Alignment.Start }) {
            Row()
              .width(80)
              .height(6)
              .borderRadius(3)
              .backgroundColor('#F3F4F6')
            Row()
              .width(dim.score * 0.8)
              .height(6)
              .borderRadius(3)
              .backgroundColor(dim.score >= 80 ? '#22C55E' : dim.score >= 50 ? '#F59E0B' : '#EF4444')
              .animation({ duration: 500, curve: Curve.EaseOut })
          }
          .margin({ left: 8 })
          Text(`${dim.score}`)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#374151')
            .width(30)
            .textAlign(TextAlign.End)
            .margin({ left: 8 })
        }
        .width('100%')
        .margin({ bottom: 6 })
      }, (dim: DimensionScore) => dim.name)
    }
    .width('100%')
  }

  /**
   * 维度标签（手机端用，紧凑布局）
   */
  @Builder
  DimensionTags() {
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
      ForEach(this.healthData.dimensions, (dim: DimensionScore) => {
        Row() {
          Text(dim.icon)
            .fontSize(12)
          Text(`${dim.label} ${dim.score}`)
            .fontSize(11)
            .fontColor(dim.score >= 80 ? '#059669' : dim.score >= 50 ? '#D97706' : '#DC2626')
            .margin({ left: 4 })
        }
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .backgroundColor(dim.score >= 80 ? '#ECFDF5' : dim.score >= 50 ? '#FFFBEB' : '#FEF2F2')
        .borderRadius(Constants.RADIUS_FULL)
        .margin({ right: 6, bottom: 6 })
      }, (dim: DimensionScore) => dim.name)
    }
    .width('100%')
    .margin({ top: 12 })
  }

  /**
   * 预警区域
   */
  @Builder
  AlertsSection() {
    Column() {
      ForEach(this.healthData.alerts, (alert: HealthAlert) => {
        Row() {
          Text(alert.icon)
            .fontSize(16)
          Text(alert.message)
            .fontSize(12)
            .fontColor(alert.type === 'danger' ? '#DC2626' : alert.type === 'warning' ? '#D97706' : '#6B7280')
            .margin({ left: 8 })
            .layoutWeight(1)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding(10)
        .backgroundColor(
          alert.type === 'danger' ? '#FEF2F2' : alert.type === 'warning' ? '#FFFBEB' : '#F0F9FF'
        )
        .borderRadius(Constants.RADIUS_SM)
        .margin({ top: 8 })
      }, (alert: HealthAlert) => alert.message)
    }
    .width('100%')
    .margin({ top: 12 })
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

          Text(this.healthData.heartRate.trend >= 0 ? `+${this.healthData.heartRate.trend}` : `${this.healthData.heartRate.trend}`)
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
          Text(this.healthData.sleep.hours.toFixed(1))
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

          Text(this.healthData.sleep.trend >= 0 ? `+${this.healthData.sleep.trend.toFixed(1)}h` : `${this.healthData.sleep.trend.toFixed(1)}h`)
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

            Text(this.healthData.steps.trend >= 0 ? `+${(this.healthData.steps.trend / 1000).toFixed(1)}k` : `${(this.healthData.steps.trend / 1000).toFixed(1)}k`)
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
