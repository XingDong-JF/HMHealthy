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
  RecommendPlanCard,
  PlanExecuteDialog,
  PlanDetailDialog,
  PlanCreateDialog,
  AiChatDialog,
  TrainingPage,
  PlanStatus,
  PlanRepository,
  HealthRepository,
  TodayGoalData
} from '@ohos/common'
import { promptAction } from '@kit.ArkUI'

@Component
export struct PlanPage {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State activeTab: number = 0  // 0: 当前计划, 1: 历史计划, 2: 推荐计划

  // 当前计划数据
  @State currentPlans: PlanData[] = []
  @State historyPlans: PlanData[] = []
  @State recommendPlans: PlanData[] = []
  @State todayGoal: TodayGoalData = new TodayGoalData()
  @State isDataLoaded: boolean = false

  // 弹窗控制器
  executeDialogController: CustomDialogController | null = null
  detailDialogController: CustomDialogController | null = null
  createDialogController: CustomDialogController | null = null
  aiDialogController: CustomDialogController | null = null
  trainingDialogController: CustomDialogController | null = null

  async aboutToAppear() {
    await this.refreshData()
    
    // 监听数据变化 (多端协同)
    PlanRepository.onDataChange(() => {
      this.refreshData()
    })
  }

  async refreshData() {
    this.currentPlans = await PlanRepository.getUserPlans(PlanStatus.IN_PROGRESS)
    this.historyPlans = await PlanRepository.getUserPlans(PlanStatus.COMPLETED)
    this.todayGoal = await PlanRepository.getTodayStats()
    this.isDataLoaded = true
    
    // 推荐计划保持静态 Mock 数据，实际可从 API 获取
    this.recommendPlans = this.initRecommendPlans()
  }

  private initRecommendPlans(): PlanData[] {
    return [
      PlanData.createRecommendPlan(
        'rec_1', 'HIIT燃脂计划', '高强度间歇训练，快速燃烧脂肪',
        '8周', '高级', '12.5万人参与', '🔥',
        ['#F97316', '#EF4444'], ['快速燃脂', '提升心肺', '增强耐力']
      ),
      PlanData.createRecommendPlan(
        'rec_2', '办公室拉伸计划', '缓解久坐疲劳，改善体态',
        '4周', '入门', '8.2万人参与', '🧘‍♀️',
        ['#A855F7', '#EC4899'], ['缓解疲劳', '改善体态', '放松身心']
      ),
      PlanData.createRecommendPlan(
        'rec_3', '增肌塑形计划', '科学增肌，打造完美身材',
        '12周', '中级', '15.8万人参与', '💪',
        ['#3B82F6', '#6366F1'], ['科学增肌', '力量提升', '形体塑造']
      ),
      PlanData.createRecommendPlan(
        'rec_4', '5公里跑步入门', '从零开始，轻松完成5公里',
        '6周', '入门', '20.3万人参与', '🏃‍♂️',
        ['#14B8A6', '#10B981'], ['跑步入门', '心肺提升', '减脂塑形']
      )
    ]
  }

  // 显示打卡弹窗 (Immersive Training Page)
  showExecuteDialog(plan: PlanData): void {
    this.executeDialogController = new CustomDialogController({
      builder: PlanExecuteDialog({
        planTitle: plan.title,
        nextWorkout: plan.nextWorkout,
        onConfirm: async (duration, calories, mood) => {
          await PlanRepository.clockIn(plan.id, duration, calories, mood)
          // 运动产生的步数追加到今日累计（每分钟运动≈100步）→ 写入DB分布式同步
          const exerciseSteps = duration * 100
          await HealthRepository.addExerciseSteps(exerciseSteps)
          await this.refreshData()
          promptAction.showToast({ message: '打卡成功！离目标又近了一步 🎉' })
        },
        onStartImmersive: () => {
          // Open Immersive Training Page
          this.trainingDialogController = new CustomDialogController({
            builder: TrainingPage({
              trainingType: plan.title,
              onComplete: async (duration, calories) => {
                // Auto clock-in after immersive training
                await PlanRepository.clockIn(plan.id, duration, calories, 5) // Default mood 5 for immersive
                // 运动产生的步数追加到今日累计（每分钟运动≈100步）→ 写入DB分布式同步
                const exerciseSteps = duration * 100
                await HealthRepository.addExerciseSteps(exerciseSteps)
                await this.refreshData()
                promptAction.showToast({ message: '沉浸式训练完成！已自动打卡 🎉' })
              }
            }),
            alignment: DialogAlignment.Center,
            customStyle: true,
            autoCancel: false,
            isModal: true
          })
          this.trainingDialogController.open()
        }
      }),
      alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
      customStyle: true
    })
    this.executeDialogController.open()
  }

  // 显示详情/加入弹窗
  showDetailDialog(plan: PlanData): void {
    this.detailDialogController = new CustomDialogController({
      builder: PlanDetailDialog({
        plan: plan,
        onJoin: async () => {
          // 检查是否已有进行中计划
          if (this.currentPlans.length > 0) {
             const result = await promptAction.showDialog({
               title: '提示',
               message: '您已有正在进行的计划，是否继续加入？建议专注于一个计划哦。',
               buttons: [
                 { text: '再想想', color: '#6B7280' },
                 { text: '坚持加入', color: '#14B8A6' }
               ]
             })
             if (result.index === 0) return
          }
          
          await PlanRepository.joinPlan(plan)
          await this.refreshData()
          this.activeTab = 0 // 切换到当前计划 Tab
          promptAction.showToast({ message: '成功加入计划！开始你的蜕变之旅吧 💪' })
        }
      }),
      alignment: DialogAlignment.Center,
      customStyle: true
    })
    this.detailDialogController.open()
  }

  // 显示创建计划弹窗
  showCreateDialog(): void {
    this.createDialogController = new CustomDialogController({
      builder: PlanCreateDialog({
        onConfirm: async (title, description, weeks, colors) => {
          const newPlan = new PlanData();
          newPlan.title = title;
          newPlan.description = description;
          newPlan.totalWeeks = weeks;
          newPlan.gradientColors = [colors[0], colors[1]];
          
          await PlanRepository.joinPlan(newPlan);
          await this.refreshData()
          this.activeTab = 0 // 创建成功后跳转到当前计划
          promptAction.showToast({ message: '计划创建成功！🎉' })
        }
      }),
      alignment: DialogAlignment.Center,
      customStyle: true
    })
    this.createDialogController.open()
  }

  // 显示AI推荐弹窗
  showAiDialog(): void {
    this.aiDialogController = new CustomDialogController({
      builder: AiChatDialog({
        initialPrompt: '请根据我的运动情况推荐一个适合的运动计划',
        autoGeneratePlan: true,
        promptType: 'recommendation'
      }),
      alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
      customStyle: true
    })
    this.aiDialogController.open()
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
          this.TabButton(this.currentBreakpoint === BreakpointType.LG ? '当前计划' : '当前', 0)
          this.TabButton(this.currentBreakpoint === BreakpointType.LG ? '历史计划' : '历史', 1)
          this.TabButton(this.currentBreakpoint === BreakpointType.LG ? '推荐计划' : '推荐', 2)
          this.TabButton(this.currentBreakpoint === BreakpointType.LG ? '新增计划' : '新增', 3)
        }
        .width('100%')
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
        .justifyContent(FlexAlign.SpaceEvenly)
        .margin(this.currentBreakpoint === BreakpointType.LG ? { left: 24, right: 24 } : 0)
        .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_MD : 0)

        // 内容区域
        Scroll() {
          Column() {
            if (this.activeTab === 0) {
              this.CurrentPlanContent()
            } else if (this.activeTab === 1) {
              this.HistoryPlanContent()
            } else if (this.activeTab === 2) {
              this.RecommendPlanContent()
            } else {
              this.CreatePlanContent()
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
  TabButton(label: string, index: number): void {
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
  CurrentPlanContent(): void {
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
        if (!this.isDataLoaded) {
          Row() {
            LoadingProgress().width(24).height(24).color(Color.White)
            Text('加载中...').fontSize(14).fontColor('rgba(255,255,255,0.8)').margin({ left: 8 })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .padding({ top: 12, bottom: 12 })
        } else if (this.currentBreakpoint === BreakpointType.LG) {
          Row() {
            this.StatItem(this.todayGoal.exerciseMinutes.toString(), '运动分钟')
            this.StatItem(Math.round(this.todayGoal.caloriesBurned).toString(), '消耗卡路里')
            this.StatItem(`${this.todayGoal.completedItems}/${this.todayGoal.totalItems}`, '完成项目')
            this.StatItem(this.todayGoal.kilometers.toFixed(1), '公里数')
            this.StatItem(Math.round(this.todayGoal.avgHeartRate).toString(), '平均心率')
            this.StatItem(`${this.todayGoal.completionRate}%`, '完成率')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        } else {
          Row() {
            this.StatItem(this.todayGoal.exerciseMinutes.toString(), '运动分钟')
            this.StatItem(Math.round(this.todayGoal.caloriesBurned).toString(), '消耗卡路里')
            this.StatItem(`${this.todayGoal.completedItems}/${this.todayGoal.totalItems}`, '完成项目')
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
      if (this.currentPlans.length === 0) {
        Column() {
          Text('暂无进行中的计划')
            .fontSize(14)
            .fontColor('#9CA3AF')
            .margin({ top: 40, bottom: 12 })
          
          Button('去添加计划')
            .fontSize(14)
            .fontColor('#14B8A6')
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.activeTab = 2 // 跳转到推荐
            })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      } else {
        if (this.currentBreakpoint === BreakpointType.LG) {
          Grid() {
            ForEach(this.currentPlans, (plan: PlanData): void => {
              GridItem() {
                PlanCard({
                  plan: plan,
                  currentBreakpoint: this.currentBreakpoint,
                  onStartTraining: (): void => {
                    this.showExecuteDialog(plan)
                  },
                  onViewDetail: (): void => {
                    this.showDetailDialog(plan)
                  },
                  onDelete: async (): Promise<void> => {
                    const result = await promptAction.showDialog({
                      title: '删除计划',
                      message: '确定要删除该计划及其打卡记录吗？',
                      buttons: [
                        { text: '取消', color: '#6B7280' },
                        { text: '删除', color: '#EF4444' }
                      ]
                    })
                    if (result.index === 1) {
                      await PlanRepository.deletePlan(plan.id)
                      await this.refreshData()
                      promptAction.showToast({ message: '计划已删除' })
                    }
                  }
                })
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
            ForEach(this.currentPlans, (plan: PlanData): void => {
              PlanCard({
                plan: plan,
                currentBreakpoint: this.currentBreakpoint,
                onStartTraining: (): void => {
                  this.showExecuteDialog(plan)
                },
                onViewDetail: (): void => {
                  this.showDetailDialog(plan)
                },
                onDelete: async (): Promise<void> => {
                  const result = await promptAction.showDialog({
                    title: '删除计划',
                    message: '确定要删除该计划及其打卡记录吗？',
                    buttons: [
                      { text: '取消', color: '#6B7280' },
                      { text: '删除', color: '#EF4444' }
                    ]
                  })
                  if (result.index === 1) {
                    await PlanRepository.deletePlan(plan.id)
                    await this.refreshData()
                    promptAction.showToast({ message: '计划已删除' })
                  }
                }
              })
                .margin({ top: 16 })
            })
          }
        }
      }
    }
  }

  @Builder
  StatItem(value: string, label: string): void {
    Column() {
      Text(value)
        .fontSize(this.currentBreakpoint === BreakpointType.LG ? 28 : 24)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .animation({ duration: 500, curve: Curve.EaseOut }) // 简单的数字变化动画

      Text(label)
        .fontSize(12)
        .fontColor('rgba(255, 255, 255, 0.8)')
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  HistoryPlanContent(): void {
    Column() {
      Row() {
        Text(`共完成 ${this.historyPlans.length} 个计划`)
          .fontSize(14)
          .fontColor('#6B7280')

        Blank()

        Text('筛选')
          .fontSize(14)
          .fontColor('#14B8A6')
      }
      .width('100%')
      .margin({ bottom: 16 })

      if (this.historyPlans.length === 0) {
         Column() {
            Text('暂无历史记录')
              .fontSize(14)
              .fontColor('#9CA3AF')
              .margin({ top: 40 })
         }
         .width('100%')
         .alignItems(HorizontalAlign.Center)
      } else {
        if (this.currentBreakpoint === BreakpointType.LG) {
          Grid() {
            ForEach(this.historyPlans, (plan: PlanData) => {
              GridItem() {
                this.HistoryPlanCard(plan)
              }
            })
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(16)
          .rowsGap(16)
          .width('100%')
        } else {
          Column() {
            ForEach(this.historyPlans, (plan: PlanData) => {
              this.HistoryPlanCard(plan)
            })
          }
        }
      }
    }
  }

  @Builder
  HistoryPlanCard(plan: PlanData): void {
    Column() {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Text('🏆') // 历史计划固定图标或从数据库读取
            .fontSize(24)
        }
        .width(52)
        .height(52)
        .borderRadius(16)
        .backgroundColor('#F3F4F6')

        Column() {
          Text(plan.title)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')

          Text(`${plan.totalWeeks}周`)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        Text('已完成')
          .fontSize(12)
          .fontColor('#22C55E')
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor('#DCFCE7')
          .borderRadius(Constants.RADIUS_FULL)
      }
      .width('100%')

      Row() {
        Column() {
          Text(`成果: 坚持打卡${plan.progress}%`)
            .fontSize(13)
            .fontColor('#4B5563')

          Row() {
            ForEach([1, 2, 3, 4, 5], (i: number) => {
              Text('★')
                .fontSize(12)
                .fontColor(i <= 5 ? '#FBBF24' : '#E5E7EB') // 默认为5星
            })
          }
          .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Text('查看详情')
          .fontSize(13)
          .fontColor('#14B8A6')
          .onClick(() => {
             this.showDetailDialog(plan)
          })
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
  RecommendPlanContent(): void {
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
      .onClick(() => {
        this.showAiDialog()
      })

      // 推荐计划列表
      if (this.currentBreakpoint === BreakpointType.LG) {
        Grid() {
          ForEach(this.recommendPlans, (plan: PlanData) => {
            GridItem() {
              Column() {
                RecommendPlanCard({ plan: plan })
                // 覆盖透明点击层
                .onClick(() => {
                  this.showDetailDialog(plan)
                })
              }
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
            Column() {
              RecommendPlanCard({ plan: plan })
            }
            .margin({ top: 16 })
            .onClick(() => {
              this.showDetailDialog(plan)
            })
          })
        }
      }
    }
  }

  @Builder
  CreatePlanContent(): void {
    Column() {
      // 头部Banner
      Row() {
        Text('✏️')
          .fontSize(28)

        Column() {
          Text('自定义计划')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text('打造专属你的运动节奏')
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
        colors: [['#F59E0B', 0], ['#FBBF24', 1]]
      })

      // 创建按钮区域
      Column() {
        Image($r('app.media.ic_dressing')) // 使用已有图标或默认图标占位
          .width(120)
          .height(120)
          .opacity(0.5)
          .margin({ bottom: 24 })

        Text('还没有找到合适的计划？')
          .fontSize(16)
          .fontColor('#4B5563')
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 8 })

        Text('你可以创建一个完全符合自己需求的运动计划')
          .fontSize(14)
          .fontColor('#9CA3AF')
          .textAlign(TextAlign.Center)
          .margin({ bottom: 32 })

        Button('开始创建')
          .width(200)
          .height(50)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor('#14B8A6')
          .borderRadius(25)
          .shadow({
            radius: 10,
            color: 'rgba(20, 184, 166, 0.4)',
            offsetY: 4
          })
          .onClick(() => {
            this.showCreateDialog()
          })
      }
      .width('100%')
      .padding({ top: 60, bottom: 60 })
      .alignItems(HorizontalAlign.Center)
    }
  }
}
