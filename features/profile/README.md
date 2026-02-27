# Profile 模块说明文档

## 模块概述

Profile 模块是个人中心模块，展示用户信息、活动圆环、统计数据、成就、设置等内容。支持查看详细数据、编辑个人资料、管理设备、通知、隐私等功能。

## 目录结构

```
features/profile/
├── src/main/ets/
│   └── pages/
│       └── ProfilePage.ets  # 个人中心页面主组件
├── Index.ets                # 模块入口
├── build-profile.json5      # 构建配置
├── BuildProfile.ets         # 构建配置脚本
├── .gitignore
├── hvigorfile.ts            # Hvigor 构建脚本
└── oh-package.json5         # 依赖配置
```

## 主要功能

### 1. 数据初始化

#### 初始化流程
```arkts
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
  
  // 更新菜单徽章
  const goalItem = this.menuItems1[1];
  this.menuItems1[1] = new LocalMenuItemData(
    goalItem.iconText,
    goalItem.labelText,
    `${this.activePlanCount}个进行中`,
    goalItem.action
  );
  
  const followingItem = this.menuItems2[2];
  this.menuItems2[2] = new LocalMenuItemData(
    followingItem.iconText,
    followingItem.labelText,
    `${this.followingCount}人`,
    followingItem.action
  );
}
```

#### 数据监听
```arkts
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
```

---

### 2. 活动圆环

#### 活动圆环组件
```arkts
ActivityRings({
  exerciseMinutes: this.exerciseMinutes,
  standingHours: this.standingHours,
  stepsCurrent: this.stepsCurrent,
  currentBreakpoint: this.currentBreakpoint
})
```

#### 活动圆环数据
- **运动分钟**: 今日运动总时长（打卡记录 + 日常活动估算）
- **站立小时**: 今日站立小时数（基于时间 + 运动加成）
- **步数**: 今日步数（从 `health_metrics` 表读取，支持跨端同步）

#### 活动圆环样式
```arkts
Stack({ alignContent: Alignment.Center }) {
  // 运动圆环
  Progress({ value: exerciseProgress, total: 100, type: ProgressType.Ring })
    .width(140).height(140).color('#FB923C')
    .style({ strokeWidth: 10, scaleCount: 20 })

  // 站立圆环
  Progress({ value: standingProgress, total: 100, type: ProgressType.Ring })
    .width(140).height(140).color('#F97316')
    .style({ strokeWidth: 10, scaleCount: 10 })

  // 步数圆环
  Progress({ value: stepsProgress, total: 100, type: ProgressType.Ring })
    .width(140).height(140).color('#14B8A6')
    .style({ strokeWidth: 10, scaleCount: 20 })

  // 中心内容
  Column() {
    Text('今日活动').fontSize(14).fontColor('#1F2937').fontWeight(FontWeight.Medium)
    Text(`${exerciseMinutes} 分钟`).fontSize(32).fontColor('#1F2937').fontWeight(FontWeight.Bold)
  }
}
```

---

### 3. 用户信息

#### 用户信息卡片
```arkts
Column() {
  Stack({ alignContent: Alignment.Center }) {
    if (this.userData.avatar.length > 2 && (this.userData.avatar.startsWith('http') || this.userData.avatar.startsWith('file') || this.userData.avatar.startsWith('datashare'))) {
       Image(this.userData.avatar).width(80).height(80).borderRadius(40).objectFit(ImageFit.Cover)
    } else if (this.userData.avatar && !this.userData.avatar.includes('/') && this.userData.avatar.includes('.')) {
       Image(DistributedFileUtil.resolveImagePath(this.userData.avatar)).width(80).height(80).borderRadius(40).objectFit(ImageFit.Cover)
    } else {
       Text(this.userData.avatar).fontSize(40)
    }
  }.width(80).height(80).borderRadius(40)
  .linearGradient({ direction: GradientDirection.RightBottom, colors: [['#FB923C', 0], ['#EC4899', 1]] })

  Text(this.userData.nickname).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1F2937').margin({ top: 12 })
  Text(this.userData.bio).fontSize(14).fontColor('#6B7280').margin({ top: 4 })

  Row() {
    Button('编辑资料').fontSize(14).fontColor('#14B8A6').backgroundColor(Color.Transparent).onClick(() => {
      this.editProfileDialogController.open()
    })
  }.margin({ top: 12 })
}
.width('100%').padding(24).alignItems(HorizontalAlign.Center)
.backgroundColor(Color.White).borderRadius(Constants.RADIUS_LG)
```

#### 用户数据
- **头像**: 支持 Emoji、网络图片、分布式文件
- **昵称**: 用户昵称
- **签名**: 用户签名
- **编辑资料**: 打开编辑个人资料对话框

---

### 4. 菜单列表

#### 菜单数据
```arkts
@State menuItems1: MenuItemData[] = [
  new LocalMenuItemData('📊', '我的数据', '', () => {
    this.myDataDialogController.open()
  }),
  new LocalMenuItemData('🎯', '我的目标', '', () => {
    this.myGoalsDialogController.open()
  }),
  new LocalMenuItemData('📝', '运动记录', '', () => {
    this.exerciseRecordsDialogController.open()
  }),
  new LocalMenuItemData('📱', '我的设备', '', () => {
    this.deviceDialogController.open()
  })
]

@State menuItems2: MenuItemData[] = [
  new LocalMenuItemData('🔔', '通知', '', () => {
    this.notificationDialogController.open()
  }),
  new LocalMenuItemData('🏆', '成就', '', () => {
    this.achievementDialogController.open()
  }),
  new LocalMenuItemData('❤️', '我的关注', '', () => {
    this.myFollowingDialogController.open()
  }),
  new LocalMenuItemData('⭐', '我的收藏', '', () => {
    this.myFavoritesDialogController.open()
  })
]

@State menuItems3: MenuItemData[] = [
  new LocalMenuItemData('🎨', '主题', '', () => {
    if (this.currentBreakpoint === BreakpointType.LG) {
      this.themeDialogController.open()
    }
  }),
  new LocalMenuItemData('🔒', '隐私', '', () => {
    this.privacySettingsDialogController.open()
  }),
  new LocalMenuItemData('❓', '帮助与反馈', '', () => {
    this.helpFeedbackDialogController.open()
  }),
  new LocalMenuItemData('ℹ️', '关于我们', '', () => {
    this.aboutUsDialogController.open()
  })
]

@State menuItems4: MenuItemData[] = [
  new LocalMenuItemData('⚙️', '设置', '', () => {
    this.settingsDialogController.open()
  })
]
```

#### 菜单项样式
```arkts
Row() {
  Row() {
    Text(item.iconText).fontSize(20)
    Text(item.labelText).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#1F2937').margin({ left: 12 })
  }
  Blank()
  Row() {
    if (item.badgeText) {
      Text(item.badgeText).fontSize(12).fontColor('#EF4444').margin({ right: 8 })
    }
    Text('›').fontSize(20).fontColor('#D1D5DB')
  }
}
.width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })
.backgroundColor(Color.White).borderRadius(Constants.RADIUS_LG)
.onClick(() => {
  item.action()
})
```

---

### 5. 对话框

#### 我的数据对话框
```arkts
private myDataDialogController: CustomDialogController = new CustomDialogController({
  builder: MyDataDialog({ userData: $userData }),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 我的目标对话框
```arkts
private myGoalsDialogController: CustomDialogController = new CustomDialogController({
  builder: MyGoalsDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 运动记录对话框
```arkts
private exerciseRecordsDialogController: CustomDialogController = new CustomDialogController({
  builder: ExerciseRecordsDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 设备对话框
```arkts
private deviceDialogController: CustomDialogController = new CustomDialogController({
  builder: DeviceDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 通知对话框
```arkts
private notificationDialogController: CustomDialogController = new CustomDialogController({
  builder: NotificationDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 成就对话框
```arkts
private achievementDialogController: CustomDialogController = new CustomDialogController({
  builder: AchievementDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 主题对话框
```arkts
private themeDialogController: CustomDialogController = new CustomDialogController({
  builder: ThemeDialog(),
  customStyle: true,
  alignment: DialogAlignment.Center,
  autoCancel: true
})
```

#### 编辑个人资料对话框
```arkts
private editProfileDialogController: CustomDialogController = new CustomDialogController({
  builder: EditProfileDialog({ userData: $userData }),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 设置对话框
```arkts
private settingsDialogController: CustomDialogController = new CustomDialogController({
  builder: SettingsDialog(),
  customStyle: true,
  alignment: DialogAlignment.Center,
  autoCancel: true
})
```

#### 我的关注对话框
```arkts
private myFollowingDialogController: CustomDialogController = new CustomDialogController({
  builder: MyFollowingDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 我的收藏对话框
```arkts
private myFavoritesDialogController: CustomDialogController = new CustomDialogController({
  builder: MyFavoritesDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 隐私设置对话框
```arkts
private privacySettingsDialogController: CustomDialogController = new CustomDialogController({
  builder: PrivacySettingsDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 帮助与反馈对话框
```arkts
private helpFeedbackDialogController: CustomDialogController = new CustomDialogController({
  builder: HelpFeedbackDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 关于我们对话框
```arkts
private aboutUsDialogController: CustomDialogController = new CustomDialogController({
  builder: AboutUsDialog(),
  customStyle: true,
  alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
  autoCancel: true
})
```

#### 最近成就对话框
```arkts
private recentAchievementDialogController: CustomDialogController = new CustomDialogController({
  builder: RecentAchievementDialog(),
  customStyle: true,
  alignment: DialogAlignment.Center,
  autoCancel: true
})
```

---

## 依赖关系

### 模块依赖
- **@ohos/common**: 依赖 Common 模块的所有公共组件、工具类和数据仓库

### 使用的主要组件
- **ActivityRings**: 活动圆环组件
- **WeeklyReportDialog**: 周报对话框
- **MyDataDialog**: 我的数据对话框
- **MyGoalsDialog**: 我的目标对话框
- **ExerciseRecordsDialog**: 运动记录对话框
- **DeviceDialog**: 设备对话框
- **NotificationDialog**: 通知对话框
- **AchievementDialog**: 成就对话框
- **ThemeDialog**: 主题对话框
- **RecentAchievementDialog**: 最近成就对话框
- **MyFollowingDialog**: 我的关注对话框
- **MyFavoritesDialog**: 我的收藏对话框
- **PrivacySettingsDialog**: 隐私设置对话框
- **HelpFeedbackDialog**: 帮助与反馈对话框
- **AboutUsDialog**: 关于我们对话框
- **EditProfileDialog**: 编辑个人资料对话框
- **SettingsDialog**: 设置对话框

### 使用的主要仓库
- **PlanRepository**: 计划数据仓库
- **SocialRepository**: 社交数据仓库
- **HealthRepository**: 健康数据仓库
- **UserRepository**: 用户数据仓库

### 使用的主要工具
- **HealthScoreUtil**: 健康评分工具
- **DistributedFileUtil**: 分布式文件工具（头像显示）
- **RdbManager**: 数据库管理器

---

## 状态管理

### 组件状态
```arkts
@State userData: UserData = new UserData()
@State activePlanCount: number = 0
@State followingCount: number = 0
@State exerciseMinutes: number = 0
@State standingHours: number = 0
@State stepsCurrent: number = 0
@State menuItems1: MenuItemData[] = []
@State menuItems2: MenuItemData[] = []
@State menuItems3: MenuItemData[] = []
@State menuItems4: MenuItemData[] = []
```

### 全局状态
```arkts
@StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
@StorageProp('triggerProfileScrollToBottom') scrollTrigger: number = 0
```

---

## 响应式适配

### 断点判断
```arkts
if (this.currentBreakpoint === BreakpointType.LG) {
  // 平板端布局
  this.TabletLayout()
} else {
  // 手机端布局
  this.PhoneLayout()
}
```

### 适配差异
| 特性 | 手机端 | 平板端 |
|------|--------|--------|
| 布局方式 | 单列纵向滚动 | 双列（左侧活动圆环 + 右侧菜单） |
| 活动圆环 | 显示在顶部 | 显示在左侧 |
| 菜单列表 | 单列显示 | 双列显示 |
| 最近成就 | 不显示 | 显示在右侧 |
| 周报入口 | 显示在菜单中 | 显示在右侧 |
| 对话框位置 | 底部弹出 | 居中弹出 |

---

## 滚动触发

```arkts
@StorageProp('triggerProfileScrollToBottom') @Watch('onScrollTrigger') scrollTrigger: number = 0

onScrollTrigger() {
  setTimeout(() => {
    this.scroller.scrollEdge(Edge.Bottom)
  }, 100)
}
```

---

## 交互流程

### 1. 编辑资料流程
```
用户点击"编辑资料"按钮 
→ 打开编辑个人资料对话框 
→ 用户输入昵称、签名、头像 
→ 点击"保存" 
→ 写入 user_profile 表 
→ 刷新用户信息 
→ 显示成功提示
```

### 2. 查看数据流程
```
用户点击"我的数据"菜单 
→ 打开我的数据对话框 
→ 显示用户统计数据（运动天数、总时长、总公里数、总卡路里、总勋章数、关注数、粉丝数、帖子数）
```

### 3. 查看目标流程
```
用户点击"我的目标"菜单 
→ 打开我的目标对话框 
→ 显示目标设置（每日运动目标、每周运动天数、卡路里目标等）
```

### 4. 查看记录流程
```
用户点击"运动记录"菜单 
→ 打开运动记录对话框 
→ 显示运动记录列表（日期、运动类型、时长、卡路里、心情）
```

### 5. 设备管理流程
```
用户点击"我的设备"菜单 
→ 打开设备对话框 
→ 显示已连接设备列表（手机、平板、手表）
→ 支持设备配对、解绑
```

### 6. 通知管理流程
```
用户点击"通知"菜单 
→ 打开通知对话框 
→ 显示通知设置（运动进行中、社交互动、日报/营销）
→ 支持开启/关闭通知
```

### 7. 成就查看流程
```
用户点击"成就"菜单 
→ 打开成就对话框 
→ 显示成就列表（图标、标题、描述、获得时间）
```

### 8. 主题切换流程
```
用户点击"主题"菜单（仅平板端） 
→ 打开主题对话框 
→ 显示主题列表（默认主题、深色主题、浅色主题）
→ 选择主题后切换
```

### 9. 设置流程
```
用户点击"设置"菜单 
→ 打开设置对话框 
→ 显示设置选项（账号、通用、隐私、关于）
```
