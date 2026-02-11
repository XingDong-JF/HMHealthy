/**
 * 个人中心页面
 * 完全还原React原型效果
 */
import {
  Constants,
  BreakpointType,
  UserData,
  ActivityRings,
  WeeklyReportDialog,
  MyDataDialog,
  MyGoalsDialog,
  ExerciseRecordsDialog,
  DeviceDialog,
  NotificationDialog,
  AchievementDialog,
  ThemeDialog,
  RecentAchievementDialog,
  MyFollowingDialog,
  MyFavoritesDialog,
  PrivacySettingsDialog,
  HelpFeedbackDialog,
  AboutUsDialog,
  EditProfileDialog,
  SettingsDialog,
  PlanRepository,
  SocialRepository,
  HealthRepository,
  UserRepository,
  HealthScoreUtil,
  DistributedFileUtil,
  RdbManager
} from '@ohos/common'
import relationalStore from '@ohos.data.relationalStore';

@Component
export struct ProfilePage {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State userData: UserData = new UserData()
  @State activePlanCount: number = 0
  @State followingCount: number = 0
  // 今日活动数据 — 数值型，直接传给 ActivityRings
  @State exerciseMinutes: number = 0   // 运动分钟
  @State standingHours: number = 0     // 站立小时
  @State stepsCurrent: number = 0      // 步数
  private scroller: Scroller = new Scroller()
  @StorageProp('triggerProfileScrollToBottom') @Watch('onScrollTrigger') scrollTrigger: number = 0

  onScrollTrigger() {
    // Slight delay to ensure UI is ready after tab switch
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom)
    }, 100)
  }

  async aboutToAppear() {
    this.activePlanCount = await PlanRepository.getActivePlanCount()
    this.followingCount = await SocialRepository.getFollowingCount()
    
    // 加载用户信息
    this.userData = await UserRepository.getUser()

    // 监听数据库变化 (跨端同步)
    this.listenForDataChanges()

    // 加载今日活动数据
    try {
      const exerciseInput = await HealthRepository.getTodayExerciseInput()
      const vitals = HealthScoreUtil.generateSimulatedVitals(
        exerciseInput.todayDuration,
        exerciseInput.todayCalories,
        exerciseInput.avgMood
      )
      // 运动分钟 = 打卡记录 + 日常活动估算
      const hour = new Date().getHours()
      const dailyActiveMinutes = Math.max(0, hour - 6) * 3 // 每醒一小时≈3分钟散步
      this.exerciseMinutes = Math.round(exerciseInput.todayDuration) + dailyActiveMinutes
      // 步数 = 模拟行走 + 运动
      this.stepsCurrent = vitals.steps
      // 站立小时 = 基于时间 + 运动加成
      const baseActiveHours = Math.max(0, Math.min(hour - 6, 10))
      const exerciseBonus = Math.min(3, Math.round(exerciseInput.todayDuration / 20))
      this.standingHours = Math.min(10, baseActiveHours + exerciseBonus)
    } catch (e) {
      console.error('ProfilePage: Failed to load activity data:', JSON.stringify(e))
      // 回退：基于时间的基线日常数据
      const fallbackVitals = HealthScoreUtil.generateSimulatedVitals(0, 0, 3)
      const hour = new Date().getHours()
      this.exerciseMinutes = Math.max(0, hour - 6) * 3
      this.stepsCurrent = fallbackVitals.steps
      this.standingHours = Math.max(0, Math.min(hour - 6, 10))
    }
    
    // Update menu badges
    const goalItem = this.menuItems1[1];
    this.menuItems1[1] = new LocalMenuItemData(
      goalItem.iconText,
      goalItem.labelText,
      `${this.activePlanCount}个进行中`,
      goalItem.action
    );
    
    // Update following count (Trigger UI update by replacing object)
    const followingItem = this.menuItems2[2];
    this.menuItems2[2] = new LocalMenuItemData(
      followingItem.iconText,
      followingItem.labelText,
      `${this.followingCount}人`,
      followingItem.action
    );
  }

  listenForDataChanges() {
    const store = RdbManager.getInstance().getStore()
    if (store) {
      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, async (devices) => {
        console.info(`Remote data changed from devices: ${devices}`)
        // 重新加载用户信息
        this.userData = await UserRepository.getUser()
      })
    }
  }

  // Controllers
  private weeklyReportDialogController: CustomDialogController = new CustomDialogController({
    builder: WeeklyReportDialog(),
    customStyle: true,
    alignment: DialogAlignment.Center,
    autoCancel: true
  })

  private myDataDialogController: CustomDialogController = new CustomDialogController({
    builder: MyDataDialog({ userData: $userData }),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private myGoalsDialogController: CustomDialogController = new CustomDialogController({
    builder: MyGoalsDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private exerciseRecordsDialogController: CustomDialogController = new CustomDialogController({
    builder: ExerciseRecordsDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private deviceDialogController: CustomDialogController = new CustomDialogController({
    builder: DeviceDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private notificationDialogController: CustomDialogController = new CustomDialogController({
    builder: NotificationDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private achievementDialogController: CustomDialogController = new CustomDialogController({
    builder: AchievementDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private themeDialogController: CustomDialogController = new CustomDialogController({
    builder: ThemeDialog(),
    customStyle: true,
    alignment: DialogAlignment.Center,
    autoCancel: true
  })

  private editProfileDialogController: CustomDialogController = new CustomDialogController({
    builder: EditProfileDialog({ userData: $userData }),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private settingsDialogController: CustomDialogController = new CustomDialogController({
    builder: SettingsDialog(),
    customStyle: true,
    alignment: DialogAlignment.Center,
    autoCancel: true
  })

  private recentAchievementDialogController: CustomDialogController = new CustomDialogController({
    builder: RecentAchievementDialog(),
    customStyle: true,
    alignment: DialogAlignment.Center,
    autoCancel: true
  })

  private myFollowingDialogController: CustomDialogController = new CustomDialogController({
    builder: MyFollowingDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private myFavoritesDialogController: CustomDialogController = new CustomDialogController({
    builder: MyFavoritesDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private privacySettingsDialogController: CustomDialogController = new CustomDialogController({
    builder: PrivacySettingsDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private helpFeedbackDialogController: CustomDialogController = new CustomDialogController({
    builder: HelpFeedbackDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  private aboutUsDialogController: CustomDialogController = new CustomDialogController({
    builder: AboutUsDialog(),
    customStyle: true,
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    autoCancel: true
  })

  @State menuItems1: LocalMenuItemData[] = [
    new LocalMenuItemData('📊', '我的数据', '', (): void => this.myDataDialogController.open()),
    new LocalMenuItemData('🎯', '我的目标', '2个进行中', (): void => this.myGoalsDialogController.open()),
    new LocalMenuItemData('🏆', '成就勋章', '新获得3枚', (): void => this.achievementDialogController.open()),
    new LocalMenuItemData('📝', '运动记录', '', (): void => this.exerciseRecordsDialogController.open())
  ]

  @State menuItems2: LocalMenuItemData[] = [
    new LocalMenuItemData('⌚', '设备管理', '已连接2台', (): void => this.deviceDialogController.open()),
    new LocalMenuItemData('🔔', '消息通知', '12条未读', (): void => this.notificationDialogController.open()),
    new LocalMenuItemData('👥', '我的关注', '0人', (): void => this.myFollowingDialogController.open()),
    new LocalMenuItemData('⭐', '收藏内容', '', (): void => this.myFavoritesDialogController.open())
  ]

  private settingsItems: LocalMenuItemData[] = [
    new LocalMenuItemData('🎨', '主题外观', '', (): void => this.themeDialogController.open()),
    new LocalMenuItemData('🔒', '隐私设置', '', (): void => this.privacySettingsDialogController.open()),
    new LocalMenuItemData('❓', '帮助与反馈', '', (): void => this.helpFeedbackDialogController.open()),
    new LocalMenuItemData('ℹ️', '关于我们', 'v2.0.1', (): void => this.aboutUsDialogController.open())
  ]

  private achievements: LocalAchievementData[] = [
    new LocalAchievementData('🏃', '连续运动7天', '2天前'),
    new LocalAchievementData('🎯', '完成首个5K', '5天前'),
    new LocalAchievementData('💪', '力量等级提升', '1周前')
  ]

  build() {
    Scroll(this.scroller) {
      Column() {
        // 顶部背景
        Stack({ alignContent: Alignment.TopStart }) {
          // 背景渐变
          Column()
            .width('100%')
            .height(this.currentBreakpoint === BreakpointType.LG ? 200 : 160)
            .linearGradient({
              direction: GradientDirection.RightBottom,
              colors: [['#14B8A6', 0], ['#10B981', 0.5], ['#06B6D4', 1]]
            })
            .borderRadius(this.currentBreakpoint === BreakpointType.LG ? {
              topLeft: 0,
              topRight: 0,
              bottomLeft: 24,
              bottomRight: 24
            } : 0)
            .margin(this.currentBreakpoint === BreakpointType.LG ? { left: 24, right: 24, top: 24 } : 0)

          // 标题和按钮
          Row() {
            Text('个人中心')
              .fontSize(this.currentBreakpoint === BreakpointType.LG ? 24 : 18)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)

            Blank()

            Row() {
              Text('🔔')
                .fontSize(20)
                .padding(8)
                .onClick((): void => this.notificationDialogController.open())

              Text('⚙️')
                .fontSize(20)
                .padding(8)
                .margin({ left: 8 })
                .onClick(() => {
                  this.settingsDialogController.open()
                })
            }
          }
          .width('100%')
          .padding({
            left: this.currentBreakpoint === BreakpointType.LG ? 48 : 16,
            right: this.currentBreakpoint === BreakpointType.LG ? 48 : 16,
            top: this.currentBreakpoint === BreakpointType.LG ? 48 : 16
          })
        }
        .width('100%')

        // 主内容区
        if (this.currentBreakpoint === BreakpointType.LG) {
          Row() {
            // 左侧主内容
            Column() {
              this.UserInfoCard()
              this.MembershipCard()
              this.MenuGridSection()
            }
            .layoutWeight(2)

            // 右侧边栏
            Column() {
              this.ActivitySection()
              this.AchievementsSection()
              this.HealthReportCard()
              this.SettingsSection()
            }
            .layoutWeight(1)
            .margin({ left: 20 })
          }
          .width('100%')
          .padding({ left: 24, right: 24 })
          .margin({ top: -80 })
          .alignItems(VerticalAlign.Top)
        } else {
          Column() {
            this.UserInfoCard()
            this.MembershipCard()
            this.MenuSection(this.menuItems1)
            this.MenuSection(this.menuItems2)
            this.ActivitySection()
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
          .margin({ top: -60 })
        }

        // 底部间距
        Row()
          .height(this.currentBreakpoint === BreakpointType.LG ? 24 : 80)
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .backgroundColor('#F9FAFB')
  }

  @Builder
  UserInfoCard() {
    Column() {
      Row() {
        // 头像
        Stack({ alignContent: Alignment.Center }) {
          if (this.userData.avatar.length > 2 && (this.userData.avatar.startsWith('http') || this.userData.avatar.startsWith('file') || this.userData.avatar.startsWith('datashare'))) {
             Image(this.userData.avatar)
              .width(this.currentBreakpoint === BreakpointType.LG ? 88 : 76)
              .height(this.currentBreakpoint === BreakpointType.LG ? 88 : 76)
              .borderRadius(this.currentBreakpoint === BreakpointType.LG ? 44 : 38)
              .objectFit(ImageFit.Cover)
          } else if (this.userData.avatar && !this.userData.avatar.includes('/') && this.userData.avatar.includes('.')) {
             // 分布式文件 (文件名)
             Image(DistributedFileUtil.resolveImagePath(this.userData.avatar))
              .width(this.currentBreakpoint === BreakpointType.LG ? 88 : 76)
              .height(this.currentBreakpoint === BreakpointType.LG ? 88 : 76)
              .borderRadius(this.currentBreakpoint === BreakpointType.LG ? 44 : 38)
              .objectFit(ImageFit.Cover)
          } else {
             Text(this.userData.avatar)
              .fontSize(this.currentBreakpoint === BreakpointType.LG ? 40 : 36)
          }
        }
        .width(this.currentBreakpoint === BreakpointType.LG ? 88 : 76)
        .height(this.currentBreakpoint === BreakpointType.LG ? 88 : 76)
        .borderRadius(this.currentBreakpoint === BreakpointType.LG ? 44 : 38)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [['#FB923C', 0], ['#EC4899', 1]]
        })
        .border({
          width: 4,
          color: Color.White
        })
        .shadow({
          radius: 12,
          color: 'rgba(0, 0, 0, 0.1)',
          offsetY: 4
        })

        // 用户信息
        Column() {
          Row() {
            Text(this.userData.nickname)
              .fontSize(this.currentBreakpoint === BreakpointType.LG ? 22 : 20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')

            Text('VIP')
              .fontSize(10)
              .fontColor(Color.White)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4)
              .linearGradient({
                direction: GradientDirection.Right,
                colors: [['#FBBF24', 0], ['#F97316', 1]]
              })
              .margin({ left: 8 })
          }

          Text(`ID: ${this.userData.id}`)
            .fontSize(13)
            .fontColor('#6B7280')
            .margin({ top: 4 })

          Text(this.userData.bio)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ top: 4 })

          // 爱好标签展示
          if (this.userData.hobbies && this.userData.hobbies.length > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.userData.hobbies, (hobby: string) => {
                Text(hobby)
                  .fontSize(10)
                  .fontColor('#14B8A6')
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor('#E0F2F1')
                  .borderRadius(4)
                  .margin({ right: 4, bottom: 4 })
              })
            }
            .margin({ top: 8 })
          }

          if (this.currentBreakpoint === BreakpointType.LG) {
            Row() {
              Text('编辑资料')
                .fontSize(13)
                .fontColor('#14B8A6')
                .onClick(() => {
                  this.editProfileDialogController.open()
                })

              Text('分享主页')
                .fontSize(13)
                .fontColor('#9CA3AF')
                .margin({ left: 20 })
            }
            .margin({ top: 12 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 16 })

        if (this.currentBreakpoint === BreakpointType.LG) {
          Button('编辑资料')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .backgroundColor('#14B8A6')
            .borderRadius(Constants.RADIUS_FULL)
            .padding({ left: 20, right: 20 })
            .height(40)
            .onClick(() => {
              this.editProfileDialogController.open()
            })
        } else {
           // 移动端编辑按钮
           Column() {
             Image($r('sys.media.ohos_ic_public_edit')) // Fallback if resource missing? Use Text icon for safety
               .width(20)
               .height(20)
               .fillColor('#9CA3AF')
           }
           .justifyContent(FlexAlign.Center)
           .height('10%')
           .onClick(() => {
              this.editProfileDialogController.open()
           })
           .margin({ left: 8 })
        }
      }
      .width('100%')

      // 数据统计
      Row() {
        this.StatItem(this.userData.stats.exerciseDays.toString(), '运动天数')
        this.StatItem(this.userData.stats.totalKilometers.toString(), '公里数')
        this.StatItem(this.userData.stats.formattedCalories, '消耗卡路里')
        this.StatItem(this.userData.stats.totalMedals.toString(), '获得勋章')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
      .margin({ top: 24 })
      .padding({ top: 20 })
      .border({
        width: { top: 1 },
        color: '#F3F4F6'
      })
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 12,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetY: 4
    })
  }

  @Builder
  StatItem(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(this.currentBreakpoint === BreakpointType.LG ? 24 : 20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')

      Text(label)
        .fontSize(12)
        .fontColor('#9CA3AF')
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  MembershipCard() {
    Row() {
      Column() {
        Row() {
          Text('健康会员')
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 18 : 16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text('年度VIP')
            .fontSize(11)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .borderRadius(Constants.RADIUS_FULL)
            .margin({ left: 8 })
        }

        Text(`剩余${this.userData.membership.remainingDays}天 · 专属健康服务`)
          .fontSize(13)
          .fontColor('rgba(255, 255, 255, 0.8)')
          .margin({ top: 6 })

        if (this.currentBreakpoint === BreakpointType.LG) {
          Row() {
            ForEach(this.userData.membership.features, (feature: string) => {
              Text(`✓ ${feature}`)
                .fontSize(12)
                .fontColor('rgba(255, 255, 255, 0.8)')
                .margin({ right: 16 })
            })
          }
          .margin({ top: 12 })
        }
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Button('续费')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F97316')
        .backgroundColor(Color.White)
        .borderRadius(Constants.RADIUS_FULL)
        .padding({ left: 16, right: 16 })
        .height(36)
    }
    .width('100%')
    .padding(20)
    .borderRadius(Constants.RADIUS_LG)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [['#FBBF24', 0], ['#F97316', 0.5], ['#EC4899', 1]]
    })
    .margin({ top: 16 })
  }

  @Builder
  MenuSection(items: LocalMenuItemData[]) {
    Column() {
      ForEach(items, (item: LocalMenuItemData, index: number) => {
        this.MenuItem(item, index === items.length - 1)
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .margin({ top: 16 })
    .shadow({
      radius: 4,
      color: 'rgba(0, 0, 0, 0.03)',
      offsetY: 2
    })
  }

  @Builder
  MenuGridSection() {
    Row() {
      // 运动菜单组
      Column() {
        Text('我的运动')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .padding(16)
          .width('100%')
          .border({
            width: { bottom: 1 },
            color: '#F9FAFB'
          })

        ForEach(this.menuItems1, (item: LocalMenuItemData, index: number) => {
          this.MenuItem(item, index === this.menuItems1.length - 1)
        })
      }
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius(Constants.RADIUS_LG)
      .shadow({
        radius: 4,
        color: 'rgba(0, 0, 0, 0.03)',
        offsetY: 2
      })

      // 设备与社交菜单组
      Column() {
        Text('设备与社交')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .padding(16)
          .width('100%')
          .border({
            width: { bottom: 1 },
            color: '#F9FAFB'
          })

        ForEach(this.menuItems2, (item: LocalMenuItemData, index: number) => {
          this.MenuItem(item, index === this.menuItems2.length - 1)
        })
      }
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius(Constants.RADIUS_LG)
      .shadow({
        radius: 4,
        color: 'rgba(0, 0, 0, 0.03)',
        offsetY: 2
      })
      .margin({ left: 16 })
    }
    .width('100%')
    .margin({ top: 16 })
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  MenuItem(item: LocalMenuItemData, isLast: boolean) {
    Row() {
      Text(item.iconText)
        .fontSize(20)

      Text(item.labelText)
        .fontSize(15)
        .fontColor('#374151')
        .margin({ left: 12 })

      Blank()

      if (item.badgeText !== '') {
        Text(item.badgeText)
          .fontSize(12)
          .fontColor('#9CA3AF')
          .margin({ right: 8 })
      }

      Text('>')
        .fontSize(16)
        .fontColor('#D1D5DB')
    }
    .width('100%')
    .padding(16)
    .border({
      width: { bottom: isLast ? 0 : 1 },
      color: '#F9FAFB'
    })
    .onClick(() => {
      if (item.action) {
        item.action()
      }
    })
  }

  @Builder
  ActivitySection() {
    Column() {
      Row() {
        Text('今日活动')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')

        Blank()

        Text('实时更新')
          .fontSize(12)
          .fontColor('#9CA3AF')
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 活动环（传入数值，组件内部自动计算百分比 + 同步动画）
      ActivityRings({
        exerciseValue: this.exerciseMinutes,
        exerciseMax: 60,
        standingValue: this.standingHours,
        standingMax: 10,
        stepsValue: this.stepsCurrent,
        stepsMax: 10000,
        ringSize: this.currentBreakpoint === BreakpointType.LG ? 140 : 128
      })
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .margin({ top: 16 })
    .shadow({
      radius: 4,
      color: 'rgba(0, 0, 0, 0.03)',
      offsetY: 2
    })
  }

  @Builder
  AchievementsSection() {
    Column() {
      Row() {
        Text('最近成就')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')

        Blank()

        Text('全部')
          .fontSize(13)
          .fontColor('#14B8A6')
          .onClick(() => {
            this.achievementDialogController.open()
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      ForEach(this.achievements, (achievement: LocalAchievementData) => {
        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Text(achievement.iconText)
              .fontSize(20)
          }
          .width(44)
          .height(44)
          .borderRadius(22)
          .linearGradient({
            direction: GradientDirection.RightBottom,
            colors: [['#FEF3C7', 0], ['#FDE68A', 1]]
          })

          Column() {
            Text(achievement.titleText)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')

            Text(achievement.timeText)
              .fontSize(12)
              .fontColor('#9CA3AF')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 12 })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#F9FAFB')
        .borderRadius(Constants.RADIUS_MD)
        .margin({ bottom: 8 })
        .onClick(() => {
          this.recentAchievementDialogController.open()
        })
      })
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .margin({ top: 16 })
    .shadow({
      radius: 4,
      color: 'rgba(0, 0, 0, 0.03)',
      offsetY: 2
    })
  }

  @Builder
  HealthReportCard() {
    Column() {
      Row() {
        Text('📋')
          .fontSize(28)

        Column() {
          Text('周度健康报告')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)

          Text('本周运动表现优秀')
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')

      Button('查看报告')
        .width('100%')
        .height(40)
        .fontSize(14)
        .fontColor(Color.White)
        .backgroundColor('rgba(255, 255, 255, 0.2)')
        .borderRadius(Constants.RADIUS_MD)
        .margin({ top: 16 })
        .onClick(() => {
          this.weeklyReportDialogController.open()
        })
    }
    .width('100%')
    .padding(20)
    .borderRadius(Constants.RADIUS_LG)
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: [['#8B5CF6', 0], ['#A855F7', 1]]
    })
    .margin({ top: 16 })
  }

  @Builder
  SettingsSection() {
    Column() {
      ForEach(this.settingsItems, (item: LocalMenuItemData, index: number) => {
        this.MenuItem(item, index === this.settingsItems.length - 1)
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .margin({ top: 16 })
    .shadow({
      radius: 4,
      color: 'rgba(0, 0, 0, 0.03)',
      offsetY: 2
    })
  }
}

// 本地菜单项类
class LocalMenuItemData {
  iconText: string = ''
  labelText: string = ''
  badgeText: string = ''
  action?: () => void

  constructor(iconText: string, labelText: string, badgeText?: string, action?: () => void) {
    this.iconText = iconText
    this.labelText = labelText
    if (badgeText !== undefined) this.badgeText = badgeText
    this.action = action
  }
}

// 本地成就类
class LocalAchievementData {
  iconText: string = ''
  titleText: string = ''
  timeText: string = ''

  constructor(iconText: string, titleText: string, timeText: string) {
    this.iconText = iconText
    this.titleText = titleText
    this.timeText = timeText
  }
}
