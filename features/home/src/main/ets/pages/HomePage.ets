/**
 * 首页
 * 完全还原React原型效果
 * 包含：天气模块、健康指数智能检测模块、AI助手模块、运动计划模块、社交论坛模块
 */
import {
  Constants,
  BreakpointType,
  WeatherData,
  HealthData,
  PlanItem,
  PlanStatus,
  WeatherCard,
  HealthCard,
  AIAssistantCard,
  PostData,
  SocialRepository,
  AiChatDialog,
  TrainingPage,
  PlanRepository,
  HealthRepository,
  UserRepository,
  UserData,
  NotificationDialog,
  EditProfileDialog,
  DistributedFileUtil,
  RdbManager
} from '@ohos/common'
import relationalStore from '@ohos.data.relationalStore';

import { DeepSeekUtil } from '@ohos/common/src/main/ets/utils/DeepSeekUtil'

@Component
export struct HomePage {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  // 健康数据（现在从 HealthRepository 加载真实数据）
  @State weatherData: WeatherData = new WeatherData()
  @State healthData: HealthData = new HealthData()
  @StorageProp('aiSuggestion') aiSuggestion: string = 'AI正在思考中...'
  @StorageProp('lastSuggestionTime') lastSuggestionTime: number = 0
  
  @State todayPlans: PlanItem[] = []
  @State homePosts: PostData[] = []
  @State todayProgress: number = 0
  @State userData: UserData = new UserData()
  @StorageProp('userDataUpdateTrigger') @Watch('onLocalUserDataChange') localUpdateTrigger: number = 0

  @Link currentTab: string
  @StorageProp('isDBReady') @Watch('onDBReadyChange') isDBReady: boolean = false
  
  chatDialogController: CustomDialogController | null = null
  trainingDialogController: CustomDialogController | null = null

  // Controllers
  private notificationDialogController: CustomDialogController = new CustomDialogController({
    builder: NotificationDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private editProfileDialogController: CustomDialogController = new CustomDialogController({
    builder: EditProfileDialog({ userData: $userData }),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  onDBReadyChange() {
    if (this.isDBReady) {
      this.loadData();
    }
  }

  onLocalUserDataChange() {
    this.refreshUserData()
  }

  async refreshUserData() {
    this.userData = await UserRepository.getUser()
  }

  async aboutToAppear() {
    // 1. Load data immediately if ready
    if (this.isDBReady) {
      this.loadData();
    }
    
    // 2. Check AI suggestion separately
    this.checkAndGenerateSuggestion()
    
    // 3. Listen for data changes
    PlanRepository.onDataChange(() => {
      this.refreshTodayPlans()
    })
    
    // 4. Listen for User data changes
    this.listenForUserDataChanges()
  }

  listenForUserDataChanges() {
    const store = RdbManager.getInstance().getStore()
    if (store) {
      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, async (devices) => {
        // 重新加载用户信息
        this.userData = await UserRepository.getUser()
      })
    }
  }

  async loadData() {
     try {
       // Parallel loading for better performance
       const postsPromise = SocialRepository.getPosts();
       const plansPromise = this.refreshTodayPlans();
       const healthPromise = this.refreshHealthData();
       const userPromise = UserRepository.getUser();
       
       const posts = await postsPromise;
       await plansPromise;
       await healthPromise;
       this.userData = await userPromise;
       
       this.homePosts = posts.slice(0, 2);
     } catch (e) {
       console.error('HomePage data loading failed:', e);
     }
  }

  /**
   * 从 HealthRepository 加载真实健康数据并计算健康评分
   */
  async refreshHealthData() {
    try {
      // 获取天气环境数据（从已加载的 weatherData 中取）
      const temp = this.weatherData.temperature || 25
      const aqi = this.weatherData.airQuality || '良'
      const humidity = this.weatherData.humidity || 60

      // 获取完整健康数据包
      const pkg = await HealthRepository.getHealthDataPackage(temp, aqi, humidity)

      // 获取昨日评分和生命体征用于趋势对比
      const yesterdayScore = await HealthRepository.getYesterdayScore()
      const yesterdayVitals = await HealthRepository.getYesterdayVitals()

      // 更新 HealthData 模型
      this.healthData.updateFromScoreResult(pkg.scoreResult, yesterdayScore)
      this.healthData.updateVitals(
        pkg.vitals.heartRateBpm,
        pkg.vitals.sleepHours,
        pkg.vitals.steps,
        yesterdayVitals[0] > 0 ? yesterdayVitals[0] : undefined,
        yesterdayVitals[1] > 0 ? yesterdayVitals[1] : undefined,
        yesterdayVitals[2] > 0 ? yesterdayVitals[2] : undefined
      )
      this.healthData.updateExercise(
        pkg.exercise.todayDuration,
        pkg.exercise.todayCalories
      )

      // 保存今日快照
      await HealthRepository.saveDailySnapshot(
        pkg.scoreResult,
        pkg.exercise,
        pkg.vitals
      )

      console.info(`Health score calculated: ${pkg.scoreResult.totalScore} (${pkg.scoreResult.level})`)
    } catch (e) {
      console.error('Failed to refresh health data:', e)
    }
  }

  async refreshTodayPlans() {
    this.todayPlans = await PlanRepository.getTodayPlans();
    this.calculateProgress();
  }

  calculateProgress() {
    if (this.todayPlans.length === 0) {
      this.todayProgress = 0;
    } else {
      const completed = this.todayPlans.filter(p => p.status === PlanStatus.COMPLETED).length;
      this.todayProgress = Math.round((completed / this.todayPlans.length) * 100);
    }
  }

  async checkAndGenerateSuggestion() {
    const now = Date.now()
    const cached = AppStorage.get<number>('lastSuggestionTime') || 0
    const cachedSuggestion = AppStorage.get<string>('aiSuggestion') || ''
    // 缓存策略：30分钟内不重复请求
    if (now - cached < 1800000 && cachedSuggestion !== '' && cachedSuggestion !== 'AI正在思考中...') {
      return
    }

    // 获取当前天气信息（优先用已加载的真实数据）
    const weather = this.weatherData.conditionText || '多云'
    const temp = this.weatherData.temperature || 26
    const aqi = this.weatherData.airQuality || '良'

    // 获取健康数据上下文供 AI 生成更精准的建议
    let healthContext = ''
    try {
      healthContext = await HealthRepository.getHealthContextForAI()
    } catch (e) {
      // 健康数据获取失败不影响 AI 建议生成
    }

    try {
      AppStorage.setOrCreate('aiSuggestion', 'AI正在为您生成健康建议...')
      const suggestion = await DeepSeekUtil.generateSuggestion(weather, temp, aqi, healthContext)
      AppStorage.setOrCreate('aiSuggestion', suggestion)
      AppStorage.setOrCreate('lastSuggestionTime', now)
    } catch (e) {
      AppStorage.setOrCreate('aiSuggestion', '暂时无法获取建议，请保持心情愉快哦！')
    }
  }

  openChatDialog(initialPrompt: string = '', autoPlan: boolean = false) {
    this.chatDialogController = new CustomDialogController({
      builder: AiChatDialog({
        initialPrompt: initialPrompt,
        autoGeneratePlan: autoPlan
      }),
      alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
      customStyle: true,
      offset: { dx: 0, dy: this.currentBreakpoint === BreakpointType.LG ? 0 : 0 }
    })
    this.chatDialogController.open()
  }

  openTrainingPage(type: string) {
    this.trainingDialogController = new CustomDialogController({
      builder: TrainingPage({
        trainingType: type
      }),
      alignment: DialogAlignment.Center,
      customStyle: true,
      autoCancel: false,
      isModal: true
    })
    this.trainingDialogController.open()
  }

  build() {
    Scroll() {
      Column() {
        if (this.currentBreakpoint === BreakpointType.LG) {
          this.TabletLayout()
        } else {
          this.PhoneLayout()
        }
      }
      .width('100%')
      .padding({
        left: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
        right: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
        top: this.currentBreakpoint === BreakpointType.LG ? 24 : 16,
        bottom: this.currentBreakpoint === BreakpointType.LG ? 24 : 80
      })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .backgroundColor('#F9FAFB')
  }

  @Builder
  PhoneLayout() {
    Column() {
      // 天气模块
      WeatherCard({
        weatherData: this.weatherData,
        currentBreakpoint: this.currentBreakpoint
      })

      // 健康指数模块
      HealthCard({
        healthData: this.healthData,
        currentBreakpoint: this.currentBreakpoint
      })
        .margin({ top: 16 })

      // AI助手模块
      AIAssistantCard({
        currentBreakpoint: this.currentBreakpoint,
        suggestion: this.aiSuggestion,
        onViewDetail: () => {
          this.openChatDialog(this.aiSuggestion, true)
        },
        onStartChat: () => {
          this.openChatDialog()
        }
      })
        .margin({ top: 16 })

      // 运动计划模块
      Column() {
        this.ExercisePlanSection()
      }
      .margin({ top: 16 })

      // 社交论坛模块
      Column() {
        this.SocialSection()
      }
      .margin({ top: 16 })
    }
  }

  @Builder
  TabletLayout() {
    Column() {
      // 顶部欢迎语
      Row() {
        Column() {
          Text('欢迎回来 👋')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')

          Text('今天是锻炼的好日子！')
            .fontSize(14)
            .fontColor('#6B7280')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Row() {
          // 通知按钮
          Stack({ alignContent: Alignment.Center }) {
            Text('🔔')
              .fontSize(20)
          }
          .width(44)
          .height(44)
          .borderRadius(12)
          .backgroundColor(Color.White)
          .shadow({
            radius: 4,
            color: 'rgba(0, 0, 0, 0.05)',
            offsetY: 2
          })
          .onClick(() => {
            this.notificationDialogController.open()
          })

          // 头像
          Stack({ alignContent: Alignment.Center }) {
            if (this.userData.avatar.length > 2 && (this.userData.avatar.startsWith('http') || this.userData.avatar.startsWith('file') || this.userData.avatar.startsWith('datashare'))) {
               Image(this.userData.avatar)
                .width(44)
                .height(44)
                .borderRadius(22)
                .objectFit(ImageFit.Cover)
            } else if (this.userData.avatar && !this.userData.avatar.includes('/') && this.userData.avatar.includes('.')) {
               // 分布式文件
               Image(DistributedFileUtil.resolveImagePath(this.userData.avatar))
                .width(44)
                .height(44)
                .borderRadius(22)
                .objectFit(ImageFit.Cover)
            } else {
               Text(this.userData.avatar)
                .fontSize(24)
            }
          }
          .width(44)
          .height(44)
          .borderRadius(22)
          .linearGradient({
            direction: GradientDirection.RightBottom,
            colors: [['#FB923C', 0], ['#EC4899', 1]]
          })
          .margin({ left: 12 })
          .onClick(() => {
            this.editProfileDialogController.open()
          })
        }
      }
      .width('100%')
      .margin({ bottom: 24 })

      // 双栏布局
      Row() {
        // 左侧主内容区 (2/3)
        Column() {
          WeatherCard({
            weatherData: this.weatherData,
            currentBreakpoint: this.currentBreakpoint
          })

          HealthCard({
            healthData: this.healthData,
            currentBreakpoint: this.currentBreakpoint
          })
            .margin({ top: 20 })

          this.ExercisePlanSection()
        }
        .layoutWeight(2)

        // 右侧边栏 (1/3)
        Column() {
          AIAssistantCard({
            currentBreakpoint: this.currentBreakpoint,
            suggestion: this.aiSuggestion,
            onViewDetail: () => {
              this.openChatDialog(this.aiSuggestion, true)
            },
            onStartChat: () => {
              this.openChatDialog()
            }
          })

          Column() {
            this.QuickActionsSection()
          }
          .margin({ top: 20 })

          Column() {
            this.SocialSection()
          }
          .margin({ top: 20 })
        }
        .layoutWeight(1)
        .margin({ left: 20 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
    }
  }

  @Builder
  ExercisePlanSection() {
    Column() {
      // 标题
      Row() {
        Text('今日运动计划')
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 20 : 18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')

        Blank()

        Text('查看全部 >')
          .fontSize(14)
          .fontColor('#14B8A6')
          .onClick(() => {
            this.currentTab = Constants.NAV_PLAN
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 计划列表
      if (this.todayPlans.length === 0) {
        Column() {
           Text('今日暂无待办计划，快去添加吧！💪')
             .fontSize(14)
             .fontColor('#9CA3AF')
             .margin({ top: 20, bottom: 20 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      } else {
        // 横向滚动列表
        List({ space: 12 }) {
          ForEach(this.todayPlans, (item: PlanItem) => {
            ListItem() {
              this.PlanItemCardQuickStyle(item)
            }
          })
        }
        .listDirection(Axis.Horizontal)
        .width('100%')
        .height(130)
        .scrollBar(BarState.Off)
      }

      // 进度条
      Column() {
        Row() {
          Text('今日完成进度')
            .fontSize(13)
            .fontColor('#6B7280')

          Blank()

          Text(`${this.todayProgress}%`)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#14B8A6')
        }
        .width('100%')

        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(8)
            .borderRadius(4)
            .backgroundColor('#F3F4F6')

          Row()
            .width(`${this.todayProgress}%`)
            .height(8)
            .borderRadius(4)
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [['#14B8A6', 0], ['#10B981', 1]]
            })
            .animation({ duration: 500, curve: Curve.EaseInOut })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .margin({ top: 16 })
      .padding({ top: 12 })
      .border({
        width: { top: 1 },
        color: '#F3F4F6'
      })
    }
    .width('100%')
    .margin({ top: 20 })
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
  PlanItemCardQuickStyle(item: PlanItem) {
    Column() {
      Text(item.icon)
        .fontSize(28)

      Text(item.title)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937')
        .margin({ top: 8 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      
      Text(item.status === PlanStatus.COMPLETED ? '已完成' : '待完成')
        .fontSize(11)
        .fontColor(item.status === PlanStatus.COMPLETED ? '#059669' : '#6B7280')
        .margin({ top: 4 })
    }
    .width(110)
    .height(110)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(item.status === PlanStatus.COMPLETED ? '#D1FAE5' : '#F3F4F6')
    .borderRadius(Constants.RADIUS_MD)
  }

  @Builder
  PlanItemCardPhone(item: PlanItem) {
    Row() {
      Stack({ alignContent: Alignment.Center }) {
        Text(item.icon)
          .fontSize(20)
      }
      .width(48)
      .height(48)
      .borderRadius(12)
      .backgroundColor(item.status === PlanStatus.COMPLETED ? '#14B8A6' :
        item.status === PlanStatus.IN_PROGRESS ? '#F59E0B' : '#3B82F6')

      Column() {
        Text(item.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')

        Text(item.time)
          .fontSize(13)
          .fontColor('#6B7280')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })

      Text(item.statusText)
        .fontSize(11)
        .fontColor(Color.White)
        .padding({ left: 12, right: 12, top: 4, bottom: 4 })
        .backgroundColor(item.statusColor)
        .borderRadius(Constants.RADIUS_FULL)
    }
    .width('100%')
    .padding(12)
    .borderRadius(Constants.RADIUS_LG)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: item.status === PlanStatus.COMPLETED ? [['#D1FAE5', 0], ['#A7F3D0', 1]] :
        item.status === PlanStatus.IN_PROGRESS ? [['#FEF3C7', 0], ['#FDE68A', 1]] :
          [['#EFF6FF', 0], ['#DBEAFE', 1]]
    })
    .margin({ bottom: 12 })
  }

  @Builder
  PlanItemCardTablet(item: PlanItem) {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Text(item.icon)
          .fontSize(24)
      }
      .width(56)
      .height(56)
      .borderRadius(16)
      .backgroundColor(item.status === PlanStatus.COMPLETED ? '#14B8A6' :
        item.status === PlanStatus.IN_PROGRESS ? '#F59E0B' : '#3B82F6')

      Text(item.title)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937')
        .margin({ top: 12 })
        .textAlign(TextAlign.Center)

      Text(item.time)
        .fontSize(12)
        .fontColor('#6B7280')
        .margin({ top: 4 })

      Text(item.statusText)
        .fontSize(11)
        .fontColor(item.statusColor)
        .padding({ left: 12, right: 12, top: 4, bottom: 4 })
        .backgroundColor(item.status === PlanStatus.COMPLETED ? '#D1FAE5' :
          item.status === PlanStatus.IN_PROGRESS ? '#FEF3C7' : '#F3F4F6')
        .borderRadius(Constants.RADIUS_FULL)
        .margin({ top: 12 })
    }
    .width('31%')
    .padding(16)
    .borderRadius(Constants.RADIUS_LG)
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: item.status === PlanStatus.COMPLETED ? [['#D1FAE5', 0], ['#A7F3D0', 1]] :
        item.status === PlanStatus.IN_PROGRESS ? [['#FEF3C7', 0], ['#FDE68A', 1]] :
          [['#EFF6FF', 0], ['#DBEAFE', 1]]
    })
  }

  @Builder
  QuickActionsSection() {
    Column() {
      Text('快速开始')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .margin({ bottom: 16 })

      Grid() {
        GridItem() {
          this.QuickActionItem('🏃', '开始跑步', '#FFF7ED', '#EA580C')
        }
        .onClick(() => this.openTrainingPage('户外跑步'))

        GridItem() {
          this.QuickActionItem('🚴', '骑行记录', '#EFF6FF', '#2563EB')
        }
        .onClick(() => this.openTrainingPage('户外骑行'))

        GridItem() {
          this.QuickActionItem('🏊', '游泳打卡', '#ECFEFF', '#0891B2')
        }
        .onClick(() => this.openTrainingPage('游泳训练'))

        GridItem() {
          this.QuickActionItem('🧘', '冥想放松', '#FAF5FF', '#9333EA')
        }
        .onClick(() => this.openTrainingPage('冥想放松'))
      }
      .columnsTemplate('1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')
      .height(180)
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetY: 2
    })
  }

  @Builder
  QuickActionItem(iconText: string, labelText: string, bgColorVal: string, textColorVal: string) {
    Column() {
      Text(iconText)
        .fontSize(28)

      Text(labelText)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(textColorVal)
        .margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(bgColorVal)
    .borderRadius(Constants.RADIUS_MD)
  }

  @Builder
  SocialSection() {
    Column() {
      Row() {
        Text('社交动态')
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 18 : 16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')

        Blank()

        Text('更多 >')
          .fontSize(14)
          .fontColor('#14B8A6')
          .onClick(() => {
            this.currentTab = Constants.NAV_SOCIAL // Jump to Social Tab
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 帖子列表
      Column() {
        if (this.homePosts.length > 0) {
          ForEach(this.homePosts, (post: PostData, index: number) => {
            this.SocialPostItem(post, index === 0)
          })
        } else {
          Text('加载中...')
            .fontSize(14)
            .fontColor('#9CA3AF')
            .padding(20)
        }
      }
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

  @Builder
  SocialPostItem(post: PostData, showImage: boolean) {
    Column() {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Text(post.avatar)
            .fontSize(20)
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .backgroundColor('#F3F4F6')

        Column() {
          Text(post.name)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')

          Text(post.time)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')

      Text(post.content)
        .fontSize(14)
        .fontColor('#4B5563')
        .lineHeight(22)
        .margin({ top: 8 })
        .maxLines(4)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      // 图片（仅手机端首条显示）
      if (showImage && post.images.length > 0 && !(this.currentBreakpoint === BreakpointType.LG)) {
        Stack({ alignContent: Alignment.Center }) {
          Image(post.images[0])
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .borderRadius(Constants.RADIUS_MD)
        }
        .width('100%')
        .height(180)
        .borderRadius(Constants.RADIUS_MD)
        .backgroundColor('#F3F4F6')
        .margin({ top: 8 })
      }

      Row() {
        Row() {
          Text('❤️')
            .fontSize(14)
          Text(post.formattedLikes)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ left: 4 })
        }

        Row() {
          Text('💬')
            .fontSize(14)
          Text(post.formattedComments)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ left: 4 })
        }
        .margin({ left: 24 })
      }
      .margin({ top: 12 })
    }
    .width('100%')
    .padding({ bottom: 16 })
    .border({
      width: { bottom: 1 },
      color: '#F9FAFB'
    })
    .margin({ bottom: 16 })
    .onClick(() => {
      this.currentTab = Constants.NAV_SOCIAL
      // 这里简单跳转，实际应传参 openDetail。
      // 由于 Home 模块无法直接引用 Social 模块的类型（循环依赖），
      // 且当前架构为简单的 Tab 切换，暂只实现跳转。
      // 若需传参，需借助 AppStorage 或路由参数。
      AppStorage.setOrCreate('jumpToPostId', post.id) // 真实 ID
    })
  }
}
