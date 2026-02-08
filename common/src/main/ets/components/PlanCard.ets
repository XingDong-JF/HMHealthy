
/**
 * 运动计划卡片组件
 * 完全还原React原型效果
 */
import { Constants } from '../constants/Constants'
import { PlanItem, PlanStatus, PlanData } from '../model/PlanData'
import { BreakpointType } from '../utils/BreakpointSystem'

/**
 * 今日计划项卡片
 */
@Component
export struct PlanItemCard {
  @ObjectLink planItem: PlanItem
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM

  private getBackgroundGradient(): [string, string] {
    switch (this.planItem.status) {
      case PlanStatus.COMPLETED:
        return ['#D1FAE5', '#A7F3D0']
      case PlanStatus.IN_PROGRESS:
        return ['#FEF3C7', '#FDE68A']
      default:
        return ['#EFF6FF', '#DBEAFE']
    }
  }

  private getIconBackgroundColor(): string {
    switch (this.planItem.status) {
      case PlanStatus.COMPLETED:
        return '#14B8A6'
      case PlanStatus.IN_PROGRESS:
        return '#F59E0B'
      default:
        return '#3B82F6'
    }
  }

  build() {
    if (this.currentBreakpoint === BreakpointType.LG) {
      // 平板端：纵向卡片
      Column() {
        Stack({ alignContent: Alignment.Center }) {
          Text(this.planItem.icon)
            .fontSize(24)
        }
        .width(56)
        .height(56)
        .borderRadius(16)
        .backgroundColor(this.getIconBackgroundColor())

        Text(this.planItem.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .margin({ top: 12 })
          .textAlign(TextAlign.Center)

        Text(this.planItem.time)
          .fontSize(13)
          .fontColor('#6B7280')
          .margin({ top: 4 })

        Text(this.planItem.statusText)
          .fontSize(11)
          .fontColor(this.planItem.statusColor)
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
          .backgroundColor(this.planItem.status === PlanStatus.COMPLETED ? '#D1FAE5' :
            this.planItem.status === PlanStatus.IN_PROGRESS ? '#FEF3C7' : '#F3F4F6')
          .borderRadius(Constants.RADIUS_FULL)
          .margin({ top: 12 })
      }
      .width('100%')
      .padding(16)
      .borderRadius(Constants.RADIUS_LG)
      .linearGradient({
        direction: GradientDirection.RightBottom,
        colors: [[this.getBackgroundGradient()[0], 0], [this.getBackgroundGradient()[1], 1]]
      })
    } else {
      // 手机端：横向卡片
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Text(this.planItem.icon)
            .fontSize(20)
        }
        .width(48)
        .height(48)
        .borderRadius(12)
        .backgroundColor(this.getIconBackgroundColor())

        Column() {
          Text(this.planItem.title)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')

          Text(this.planItem.time)
            .fontSize(13)
            .fontColor('#6B7280')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        Text(this.planItem.statusText)
          .fontSize(11)
          .fontColor(Color.White)
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
          .backgroundColor(this.planItem.statusColor)
          .borderRadius(Constants.RADIUS_FULL)
      }
      .width('100%')
      .padding(12)
      .borderRadius(Constants.RADIUS_LG)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [[this.getBackgroundGradient()[0], 0], [this.getBackgroundGradient()[1], 1]]
      })
    }
  }
}

/**
 * 运动计划卡片（用于当前计划列表）
 */
@Component
export struct PlanCard {
  @ObjectLink plan: PlanData
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM

  private onStartTraining?: () => void
  private onViewDetail?: () => void
  private onDelete?: () => void

  build() {
    Column() {
      // 标题和周数
      Row() {
        Column() {
          Text(this.plan.title)
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 18 : 16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')

          Text(`周期: ${this.plan.duration}`)
            .fontSize(13)
            .fontColor('#6B7280')
            .margin({ top: 4 })

          if (this.currentBreakpoint === BreakpointType.LG && this.plan.description !== '') {
            Text(this.plan.description)
              .fontSize(12)
              .fontColor('#9CA3AF')
              .width("70%")
              .margin({ top: 4 })
          }
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Row() {
          Text(`第${this.plan.currentWeek}周`)
            .fontSize(12)
            .fontColor(Color.White)
            .padding({ left: 12, right: 12, top: 4, bottom: 4 })
            .borderRadius(Constants.RADIUS_FULL)
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [[this.plan.gradientColors[0], 0], [this.plan.gradientColors[1], 1]]
            })

          // 删除按钮
          if (this.onDelete) {
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Text('×')
                .fontSize(20)
                .fontColor('#9CA3AF')
                .fontWeight(FontWeight.Bold)
            }
            .width(32)
            .height(32)
            .backgroundColor('#F3F4F6')
            .margin({ left: 8 })
            .onClick(() => {
              this.onDelete?.()
            })
          }
        }
      }
      .width('100%')

      // 进度条
      Column() {
        Row() {
          Text('完成进度')
            .fontSize(13)
            .fontColor('#6B7280')

          Blank()

          Text(`${this.plan.progress}%`)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#14B8A6')
        }
        .width('100%')

        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(this.currentBreakpoint === BreakpointType.LG ? 10 : 8)
            .borderRadius(5)
            .backgroundColor('#F3F4F6')

          Row()
            .width(`${this.plan.progress}%`)
            .height(this.currentBreakpoint === BreakpointType.LG ? 10 : 8)
            .borderRadius(5)
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [[this.plan.gradientColors[0], 0], [this.plan.gradientColors[1], 1]]
            })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .margin({ top: 16 })

      // 下一个训练
      Column() {
        Text(this.plan.nextWorkout === '今日训练已完成' ? '今日状态' : '下一个训练')
        .fontSize(12)
        .fontColor('#9CA3AF')

        Text(this.plan.nextWorkout)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.plan.nextWorkout === '今日训练已完成' ? '#10B981' : '#374151')
          .margin({ top: 4 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(12)
      .backgroundColor(this.plan.nextWorkout === '今日训练已完成' ? '#ECFDF5' : '#F9FAFB')
      .borderRadius(Constants.RADIUS_MD)
      .margin({ top: 16 })

      // 按钮
      Row() {
        Button('开始训练')
          .layoutWeight(1)
          .height(44)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .backgroundColor('#14B8A6')
          .borderRadius(Constants.RADIUS_MD)
          .onClick(() => this.onStartTraining?.())

        Button('详情')
          .width(80)
          .height(44)
          .fontSize(14)
          .fontColor('#4B5563')
          .backgroundColor('#F3F4F6')
          .borderRadius(Constants.RADIUS_MD)
          .margin({ left: 8 })
          .onClick(() => this.onViewDetail?.())
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width('100%')
    .padding(this.currentBreakpoint === BreakpointType.LG ? 20 : 16)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetY: 2
    })
  }
}

/**
 * 推荐计划卡片
 */
@Component
export struct RecommendPlanCard {
  @ObjectLink plan: PlanData
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Text(this.plan.icon)
            .fontSize(24)
        }
        .width(56)
        .height(56)
        .borderRadius(16)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [[this.plan.gradientColors[0], 0], [this.plan.gradientColors[1], 1]]
        })

        Column() {
          Text(this.plan.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')

          Text(this.plan.description)
            .fontSize(13)
            .fontColor('#6B7280')
            .margin({ top: 4 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })
      }
      .width('100%')

      // 标签
      Row() {
        ForEach(this.plan.features, (feature: string) => {
          Text(feature)
            .fontSize(11)
            .fontColor('#4B5563')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor('#F3F4F6')
            .borderRadius(4)
            .margin({ right: 8 })
        })
      }
      .width('100%')
      .margin({ top: 12 })

      // 底部信息
      Row() {
        Text(`${this.plan.participants} 参与`)
          .fontSize(12)
          .fontColor('#9CA3AF')

        Blank()

        Button('加入计划')
          .height(32)
          .fontSize(13)
          .fontColor(Color.White)
          .backgroundColor('#14B8A6')
          .borderRadius(16)
      }
      .width('100%')
      .margin({ top: 12 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetY: 2
    })
  }
}
