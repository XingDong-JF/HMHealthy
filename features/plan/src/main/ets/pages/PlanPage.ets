/**
 * 运动计划页面
 * 完全还原React原型效果
 * 包含：当前计划、历史计划、推荐计划
 */
import {
  Constants,
  BreakpointType,
  PlanData,
  PlanCard,
  RecommendPlanCard
} from '@ohos/common'

@Component
export struct PlanPage {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State activeTab: number = 0  // 0: 当前计划, 1: 历史计划, 2: 推荐计划

  // 当前计划数据
  @State currentPlans: PlanData[] = this.initCurrentPlans()
  @State historyPlans: LocalHistoryPlanItem[] = this.initHistoryPlans()
  @State recommendPlans: PlanData[] = this.initRecommendPlans()

  private initCurrentPlans(): PlanData[] {
    return [
      PlanData.createCurrentPlan(
        '1', '减脂塑形计划', '高效燃脂，塑造完美身材',
        '12周', 12, 8, 65, '今日 18:00 - 力量训练',
        ['#F97316', '#EF4444']
      ),
      PlanData.createCurrentPlan(
        '2', '马拉松备战计划', '科学训练，挑战全马',
        '16周', 16, 6, 40, '明日 06:30 - 长距离跑',
        ['#3B82F6', '#6366F1']
      )
    ]
  }

  private initHistoryPlans(): LocalHistoryPlanItem[] {
    return [
      new LocalHistoryPlanItem('1', '入门健身计划', '2024.01 - 2024.02', '已完成', '减重3.5kg', '🏋️', 5),
      new LocalHistoryPlanItem('2', '核心力量强化', '2024.02 - 2024.03', '已完成', '核心力量提升40%', '💪', 5),
      new LocalHistoryPlanItem('3', '10公里跑步计划', '2024.03 - 2024.04', '已完成', '配速提升至5:30', '🏃', 4),
      new LocalHistoryPlanItem('4', '柔韧性提升计划', '2024.04 - 2024.05', '中途放弃', '完成60%', '🧘', 3)
    ]
  }

  private initRecommendPlans(): PlanData[] {
    return [
      PlanData.createRecommendPlan(
        '1', 'HIIT燃脂计划', '高强度间歇训练，快速燃烧脂肪',
        '8周', '高级', '12.5万人参与', '🔥',
        ['#F97316', '#EF4444'], ['快速燃脂', '提升心肺', '增强耐力']
      ),
      PlanData.createRecommendPlan(
        '2', '办公室拉伸计划', '缓解久坐疲劳，改善体态',
        '4周', '入门', '8.2万人参与', '🧘‍♀️',
        ['#A855F7', '#EC4899'], ['缓解疲劳', '改善体态', '放松身心']
      ),
      PlanData.createRecommendPlan(
        '3', '增肌塑形计划', '科学增肌，打造完美身材',
        '12周', '中级', '15.8万人参与', '💪',
        ['#3B82F6', '#6366F1'], ['科学增肌', '力量提升', '形体塑造']
      ),
      PlanData.createRecommendPlan(
        '4', '5公里跑步入门', '从零开始，轻松完成5公里',
        '6周', '入门', '20.3万人参与', '🏃‍♂️',
        ['#14B8A6', '#10B981'], ['跑步入门', '心肺提升', '减脂塑形']
      )
    ]
  }

  build() {
    Scroll() {
      Column() {
        // 顶部标题
        Column() {
          Text('运动计划')
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 24 : 20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textAlign(this.currentBreakpoint === BreakpointType.LG ? TextAlign.Start : TextAlign.Center)
            .width('100%')

          if (this.currentBreakpoint === BreakpointType.LG) {
            Text('管理你的运动计划，保持健康生活')
              .fontSize(14)
              .fontColor('rgba(255, 255, 255, 0.8)')
              .margin({ top: 4 })
          }
        }
        .width('94%')
        .padding({
          left: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
          right: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
          top: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
          bottom: this.currentBreakpoint === BreakpointType.LG ? 32 : 24
        })
        .linearGradient({
          direction: GradientDirection.Right,
          colors: [['#14B8A6', 0], ['#10B981', 1]]
        })
        .borderRadius(this.currentBreakpoint === BreakpointType.LG ? {
          topLeft: 0,
          topRight: 0,
          bottomLeft: 16,
          bottomRight: 16
        } : 0)
        .margin(this.currentBreakpoint === BreakpointType.LG ? { left: 24, right: 24, top: 24 } : 0)

        // 标签切换
        Row() {
          this.TabButton('当前计划', 0)
          this.TabButton('历史计划', 1)
          this.TabButton('推荐计划', 2)
        }
        .width('80%')
        .padding({
          left: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
          right: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
          top: 12,
          bottom: 12
        })
        .backgroundColor(Color.White)
        .border({
          width: { bottom: 1 },
          color: '#F3F4F6'
        })
        .justifyContent(FlexAlign.SpaceBetween)
        .margin(this.currentBreakpoint === BreakpointType.LG ? { left: 24, right: 24 } : 0)
        .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_MD : 0)

        // 内容区域
        Scroll() {
          Column() {
            if (this.activeTab === 0) {
              this.CurrentPlanContent()
            } else if (this.activeTab === 1) {
              this.HistoryPlanContent()
            } else {
              this.RecommendPlanContent()
            }
          }
          .width('100%')
          .padding({
            left: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
            right: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
            top: 16,
            bottom: this.currentBreakpoint === BreakpointType.LG ? 24 : 80
          })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F9FAFB')
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  TabButton(label: string, index: number) {
    Text(label)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.activeTab === index ? Color.White : '#6B7280')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .backgroundColor(this.activeTab === index ? '#14B8A6' : '#F3F4F6')
      .borderRadius(Constants.RADIUS_FULL)
      .margin({ right: 8 })
      .shadow(this.activeTab === index ? {
        radius: 8,
        color: 'rgba(20, 184, 166, 0.3)',
        offsetY: 2
      } : {
        radius: 0,
        color: Color.Transparent
      })
      .onClick(() => {
        this.activeTab = index
      })
  }

  @Builder
  CurrentPlanContent() {
    Column() {
      // 今日概览
      Column() {
        Row() {
          Text('今日目标')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')

          Blank()

          Text('进行中')
            .fontSize(12)
            .fontColor(Color.White)
            .padding({ left: 12, right: 12, top: 4, bottom: 4 })
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .borderRadius(Constants.RADIUS_FULL)
        }
        .width('100%')
        .margin({ bottom: 16 })

        // 统计数据
        if (this.currentBreakpoint === BreakpointType.LG) {
          Row() {
            this.StatItem('45', '运动分钟')
            this.StatItem('320', '消耗卡路里')
            this.StatItem('2/3', '完成项目')
            this.StatItem('5.2', '公里数')
            this.StatItem('128', '平均心率')
            this.StatItem('85%', '完成率')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        } else {
          Row() {
            this.StatItem('45', '运动分钟')
            this.StatItem('320', '消耗卡路里')
            this.StatItem('2/3', '完成项目')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
      }
      .width('100%')
      .padding(20)
      .borderRadius(Constants.RADIUS_LG)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [['#14B8A6', 0], ['#10B981', 1]]
      })

      // 计划列表
      if (this.currentBreakpoint === BreakpointType.LG) {
        Row() {
          ForEach(this.currentPlans, (plan: PlanData) => {
            Column() {
              PlanCard({
                plan: plan,
                currentBreakpoint: this.currentBreakpoint
              })
            }
            .layoutWeight(1)
            .margin({ right: 16 })
          })
        }
        .width('100%')
        .margin({ top: 20 })
        .alignItems(VerticalAlign.Top)
      } else {
        Column() {
          ForEach(this.currentPlans, (plan: PlanData) => {
            PlanCard({
              plan: plan,
              currentBreakpoint: this.currentBreakpoint
            })
              .margin({ top: 16 })
          })
        }
      }
    }
  }

  @Builder
  StatItem(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(this.currentBreakpoint === BreakpointType.LG ? 28 : 24)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)

      Text(label)
        .fontSize(12)
        .fontColor('rgba(255, 255, 255, 0.8)')
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  HistoryPlanContent() {
    Column() {
      Row() {
        Text('共完成 3 个计划')
          .fontSize(14)
          .fontColor('#6B7280')

        Blank()

        Text('筛选')
          .fontSize(14)
          .fontColor('#14B8A6')
      }
      .width('100%')
      .margin({ bottom: 16 })

      if (this.currentBreakpoint === BreakpointType.LG) {
        Grid() {
          ForEach(this.historyPlans, (item: LocalHistoryPlanItem) => {
            GridItem() {
              this.HistoryPlanCard(item)
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(16)
        .rowsGap(16)
        .width('100%')
      } else {
        Column() {
          ForEach(this.historyPlans, (item: LocalHistoryPlanItem) => {
            this.HistoryPlanCard(item)
          })
        }
      }
    }
  }

  @Builder
  HistoryPlanCard(item: LocalHistoryPlanItem) {
    Column() {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Text(item.iconText)
            .fontSize(24)
        }
        .width(52)
        .height(52)
        .borderRadius(16)
        .backgroundColor('#F3F4F6')

        Column() {
          Text(item.titleText)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')

          Text(item.durationText)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        Text(item.statusText)
          .fontSize(12)
          .fontColor(item.statusText === '已完成' ? '#22C55E' : '#6B7280')
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor(item.statusText === '已完成' ? '#DCFCE7' : '#F3F4F6')
          .borderRadius(Constants.RADIUS_FULL)
      }
      .width('100%')

      Row() {
        Column() {
          Text(`成果: ${item.resultText}`)
            .fontSize(13)
            .fontColor('#4B5563')

          Row() {
            ForEach([1, 2, 3, 4, 5], (i: number) => {
              Text('★')
                .fontSize(12)
                .fontColor(i <= item.ratingValue ? '#FBBF24' : '#E5E7EB')
            })
          }
          .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Text('再次挑战')
          .fontSize(13)
          .fontColor('#14B8A6')
      }
      .width('100%')
      .margin({ top: 16 })
      .padding({ top: 12 })
      .border({
        width: { top: 1 },
        color: '#F9FAFB'
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 4,
      color: 'rgba(0, 0, 0, 0.03)',
      offsetY: 2
    })
    .margin({ bottom: this.currentBreakpoint === BreakpointType.LG ? 0 : 12 })
  }

  @Builder
  RecommendPlanContent() {
    Column() {
      // AI推荐提示
      Row() {
        Text('🎯')
          .fontSize(28)

        Column() {
          Text('AI 智能推荐')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text('根据您的身体数据和运动习惯')
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')
      .padding(20)
      .borderRadius(Constants.RADIUS_LG)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [['#8B5CF6', 0], ['#A855F7', 1]]
      })

      // 推荐计划列表
      if (this.currentBreakpoint === BreakpointType.LG) {
        Grid() {
          ForEach(this.recommendPlans, (plan: PlanData) => {
            GridItem() {
              RecommendPlanCard({ plan: plan })
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(16)
        .rowsGap(16)
        .width('100%')
        .margin({ top: 20 })
      } else {
        Column() {
          ForEach(this.recommendPlans, (plan: PlanData) => {
            RecommendPlanCard({ plan: plan })
              .margin({ top: 16 })
          })
        }
      }
    }
  }
}

// 本地历史计划类
class LocalHistoryPlanItem {
  itemId: string = ''
  titleText: string = ''
  durationText: string = ''
  statusText: string = ''
  resultText: string = ''
  iconText: string = ''
  ratingValue: number = 5

  constructor(
    itemId: string,
    titleText: string,
    durationText: string,
    statusText: string,
    resultText: string,
    iconText: string,
    ratingValue: number
  ) {
    this.itemId = itemId
    this.titleText = titleText
    this.durationText = durationText
    this.statusText = statusText
    this.resultText = resultText
    this.iconText = iconText
    this.ratingValue = ratingValue
  }
}
