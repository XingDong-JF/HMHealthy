# Home 模块说明文档

## 模块概述

Home 模块是应用的主页模块，展示用户的健康数据、天气信息、AI 建议、运动计划和社交动态。该模块采用响应式设计，支持手机和平板两种布局方式。

## 目录结构

```
features/home/
├── src/main/ets/
│   └── pages/
│       └── HomePage.ets    # 首页主组件
├── Index.ets               # 模块入口
├── build-profile.json5     # 构建配置
├── BuildProfile.ets        # 构建配置脚本
├── .gitignore
├── hvigorfile.ts           # Hvigor 构建脚本
└── oh-package.json5        # 依赖配置
```

## 主要功能

### 1. 数据加载

#### 初始化流程
1. **数据库就绪检查**: 监听 `isDBReady` 状态，数据库初始化完成后加载数据
2. **并行加载**: 使用 `Promise.all` 并行加载帖子、计划、健康数据和用户信息，提升性能
3. **AI 建议缓存**: 检查 AI 建议缓存（30分钟内不重复请求）
4. **数据监听**: 监听计划和用户数据的变更，自动刷新 UI

#### 数据源
- **天气数据**: 从 `WeatherCard` 组件获取（通过定位服务）
- **健康数据**: 从 `HealthRepository` 加载真实健康数据并计算评分
- **运动计划**: 从 `PlanRepository` 获取今日计划
- **社交动态**: 从 `SocialRepository` 获取帖子列表（显示前2条）
- **用户信息**: 从 `UserRepository` 获取用户资料

---

### 2. 健康指数模块

#### 功能说明
展示综合健康评分，包含以下维度：
- **运动充足度**: 基于今日运动时长和卡路里消耗
- **运动规律**: 基于本周运动天数和累计数据
- **身心状态**: 基于打卡心情均值
- **环境适宜**: 基于天气温度、空气质量、湿度
- **生命体征**: 基于心率、睡眠、步数

#### 数据更新流程
```arkts
async refreshHealthData() {
  // 1. 获取天气环境数据
  const temp = this.weatherData.temperature || 25
  const aqi = this.weatherData.airQuality || '良'
  const humidity = this.weatherData.humidity || 60

  // 2. 获取完整健康数据包
  const pkg = await HealthRepository.getHealthDataPackage(temp, aqi, humidity)

  // 3. 获取昨日评分和生命体征用于趋势对比
  const yesterdayScore = await HealthRepository.getYesterdayScore()
  const yesterdayVitals = await HealthRepository.getYesterdayVitals()

  // 4. 更新 HealthData 模型
  this.healthData.updateFromScoreResult(pkg.scoreResult, yesterdayScore)
  this.healthData.updateVitals(pkg.vitals.heartRateBpm, pkg.vitals.sleepHours, pkg.vitals.steps, ...)
  this.healthData.updateExercise(pkg.exercise.todayDuration, pkg.exercise.todayCalories)

  // 5. 保存今日快照
  await HealthRepository.saveDailySnapshot(pkg.scoreResult, pkg.exercise, pkg.vitals)
}
```

#### 展示内容
- **综合评分**: 0-100 分，带等级颜色（优秀/良好/一般/较差/需改善）
- **评分趋势**: 相比昨天的变化（上升/下降/持平）
- **各维度评分**: 5 个维度的详细评分和描述
- **健康预警**: 自动生成的健康建议和预警信息
- **生命体征**: 心率、睡眠、步数的实时数据和趋势

---

### 3. AI 助手模块

#### 功能说明
- **智能建议**: 基于当前天气和用户健康状况生成的个性化运动建议
- **缓存策略**: 30 分钟内不重复请求，减少网络消耗
- **上下文感知**: 结合用户健康评分、运动数据、生命体征生成更精准的建议

#### AI 建议生成流程
```arkts
async checkAndGenerateSuggestion() {
  const now = Date.now()
  const cached = AppStorage.get<number>('lastSuggestionTime') || 0

  // 缓存策略：30分钟内不重复请求
  if (now - cached < 1800000 && cachedSuggestion !== '') {
    return
  }

  // 获取当前天气信息
  const weather = this.weatherData.conditionText || '多云'
  const temp = this.weatherData.temperature || 26
  const aqi = this.weatherData.airQuality || '良'

  // 获取健康数据上下文供 AI 生成更精准的建议
  const healthContext = await HealthRepository.getHealthContextForAI()

  // 调用 DeepSeek API 生成建议
  const suggestion = await DeepSeekUtil.generateSuggestion(weather, temp, aqi, healthContext)

  // 缓存结果
  AppStorage.setOrCreate('aiSuggestion', suggestion)
  AppStorage.setOrCreate('lastSuggestionTime', now)
}
```

#### 交互功能
- **查看详情**: 打开 AI 聊天对话框，显示完整建议并支持继续对话
- **开始对话**: 直接打开 AI 聊天对话框，进行自由对话

---

### 4. 运动计划模块

#### 功能说明
展示今日运动计划列表，支持快速查看和打卡。

#### 展示内容
- **计划列表**: 横向滚动展示今日待办计划
- **计划卡片**: 显示计划图标、标题、状态（已完成/待完成）
- **进度条**: 显示今日完成进度百分比
- **快速操作**: 点击"查看全部"跳转到计划模块

#### 计划卡片样式
```arkts
@Builder
PlanItemCardQuickStyle(item: PlanItem) {
  Column() {
    Text(item.icon).fontSize(28)
    Text(item.title).fontSize(13).fontWeight(FontWeight.Medium).fontColor('#1F2937')
    Text(item.status === PlanStatus.COMPLETED ? '已完成' : '待完成')
      .fontSize(11).fontColor(item.status === PlanStatus.COMPLETED ? '#059669' : '#6B7280')
  }
  .width(110).height(110).justifyContent(FlexAlign.Center)
  .backgroundColor(item.status === PlanStatus.COMPLETED ? '#D1FAE5' : '#F3F4F6')
  .borderRadius(Constants.RADIUS_MD)
}
```

---

### 5. 社交动态模块

#### 功能说明
展示社交论坛的最新动态，支持快速浏览和跳转。

#### 展示内容
- **帖子列表**: 显示前 2 条最新帖子
- **帖子卡片**: 包含用户头像、昵称、时间、内容、图片、点赞数、评论数
- **图片展示**: 手机端首条帖子显示图片缩略图
- **交互操作**: 显示点赞、评论数量
- **快速跳转**: 点击"更多"或帖子卡片跳转到社交模块

#### 帖子卡片样式
```arkts
@Builder
SocialPostItem(post: PostData, showImage: boolean) {
  Column() {
    Row() {
      Stack({ alignContent: Alignment.Center }) {
        Text(post.avatar).fontSize(20)
      }.width(40).height(40).borderRadius(20).backgroundColor('#F3F4F6')

      Column() {
        Text(post.name).fontSize(14).fontWeight(FontWeight.Medium).fontColor('#1F2937')
        Text(post.time).fontSize(12).fontColor('#9CA3AF').margin({ top: 2 })
      }.alignItems(HorizontalAlign.Start).margin({ left: 12 })
    }.width('100%')

    Text(post.content).fontSize(14).fontColor('#4B5563').lineHeight(22)
      .margin({ top: 8 }).maxLines(4).textOverflow({ overflow: TextOverflow.Ellipsis })

    if (showImage && post.images.length > 0) {
      Stack({ alignContent: Alignment.Center }) {
        Image(post.images[0]).width('100%').height('100%').objectFit(ImageFit.Cover)
          .borderRadius(Constants.RADIUS_MD)
      }.width('100%').height(180).borderRadius(Constants.RADIUS_MD).margin({ top: 8 })
    }

    Row() {
      Row() { Text('❤️').fontSize(14); Text(post.formattedLikes).fontSize(12) }
      Row() { Text('💬').fontSize(14); Text(post.formattedComments).fontSize(12) }.margin({ left: 24 })
    }.margin({ top: 12 })
  }.width('100%').padding({ bottom: 16 }).border({ width: { bottom: 1 }, color: '#F9FAFB' })
  .margin({ bottom: 16 }).onClick(() => { this.currentTab = Constants.NAV_SOCIAL })
}
```

---

### 6. 布局适配

#### 手机端布局
```arkts
@Builder
PhoneLayout() {
  Column() {
    WeatherCard({ weatherData: this.weatherData, currentBreakpoint: this.currentBreakpoint })
    HealthCard({ healthData: this.healthData, currentBreakpoint: this.currentBreakpoint }).margin({ top: 16 })
    AIAssistantCard({ currentBreakpoint: this.currentBreakpoint, suggestion: this.aiSuggestion, ... }).margin({ top: 16 })
    Column() { this.ExercisePlanSection() }.margin({ top: 16 })
    Column() { this.SocialSection() }.margin({ top: 16 })
  }
}
```

#### 平板端布局
```arkts
@Builder
TabletLayout() {
  Column() {
    // 顶部欢迎语
    Row() {
      Column() {
        Text('欢迎回来 👋').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#1F2937')
        Text('今天是锻炼的好日子！').fontSize(14).fontColor('#6B7280').margin({ top: 4 })
      }.alignItems(HorizontalAlign.Start)
      Blank()
      Row() {
        // 通知按钮
        // 头像
      }
    }.width('100%').margin({ bottom: 24 })

    // 双栏布局
    Row() {
      // 左侧主内容区 (2/3)
      Column() {
        WeatherCard({ weatherData: this.weatherData, currentBreakpoint: this.currentBreakpoint })
        HealthCard({ healthData: this.healthData, currentBreakpoint: this.currentBreakpoint }).margin({ top: 20 })
        this.ExercisePlanSection()
      }.layoutWeight(2)

      // 右侧边栏 (1/3)
      Column() {
        AIAssistantCard({ currentBreakpoint: this.currentBreakpoint, suggestion: this.aiSuggestion, ... })
        Column() { this.QuickActionsSection() }.margin({ top: 20 })
        Column() { this.SocialSection() }.margin({ top: 20 })
      }.layoutWeight(1).margin({ left: 20 })
    }.width('100%').alignItems(VerticalAlign.Top)
  }
}
```

---

### 7. 快速操作（平板端专属）

#### 功能说明
平板端右侧边栏提供快速运动入口，支持一键开始训练。

#### 快速操作项
- **开始跑步**: 打开沉浸式训练页面（户外跑步）
- **骑行记录**: 打开沉浸式训练页面（户外骑行）
- **游泳打卡**: 打开沉浸式训练页面（游泳训练）
- **冥想放松**: 打开沉浸式训练页面（冥想放松）

#### 快速操作卡片样式
```arkts
@Builder
QuickActionItem(iconText: string, labelText: string, bgColorVal: string, textColorVal: string) {
  Column() {
    Text(iconText).fontSize(28)
    Text(labelText).fontSize(13).fontWeight(FontWeight.Medium).fontColor(textColorVal).margin({ top: 8 })
  }.width('100%').height('100%').justifyContent(FlexAlign.Center)
  .backgroundColor(bgColorVal).borderRadius(Constants.RADIUS_MD)
}
```

---

## 依赖关系

### 模块依赖
- **@ohos/common**: 依赖 Common 模块的所有公共组件、工具类和数据仓库

### 使用的主要组件
- **WeatherCard**: 天气卡片
- **HealthCard**: 健康卡片
- **AIAssistantCard**: AI 助手卡片
- **PostCard**: 帖子卡片（用于社交动态）
- **AiChatDialog**: AI 聊天对话框
- **TrainingPage**: 沉浸式训练页面
- **NotificationDialog**: 通知对话框
- **EditProfileDialog**: 编辑个人资料对话框

### 使用的主要仓库
- **WeatherApi**: 天气数据 API
- **HealthRepository**: 健康数据仓库
- **PlanRepository**: 计划数据仓库
- **SocialRepository**: 社交数据仓库
- **UserRepository**: 用户数据仓库

### 使用的主要工具
- **DeepSeekUtil**: AI 对话和建议生成
- **DistributedFileUtil**: 分布式文件工具（头像显示）
- **HealthScoreUtil**: 健康评分工具

---

## 状态管理

### 组件状态
```arkts
@State weatherData: WeatherData = new WeatherData()
@State healthData: HealthData = new HealthData()
@State todayPlans: PlanItem[] = []
@State homePosts: PostData[] = []
@State todayProgress: number = 0
@State userData: UserData = new UserData()
```

### 全局状态
```arkts
@StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
@StorageProp('aiSuggestion') aiSuggestion: string = 'AI正在思考中...'
@StorageProp('lastSuggestionTime') lastSuggestionTime: number = 0
@StorageProp('isDBReady') isDBReady: boolean = false
@StorageProp('userDataUpdateTrigger') localUpdateTrigger: number = 0
```

---

## 交互流程

### 1. 打开 AI 聊天
```arkts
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
```

### 2. 打开训练页面
```arkts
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
```

---

## 响应式适配

### 断点判断
```arkts
if (this.currentBreakpoint === BreakpointType.LG) {
  this.TabletLayout()
} else {
  this.PhoneLayout()
}
```

### 适配差异
| 特性 | 手机端 | 平板端 |
|------|--------|--------|
| 布局方式 | 单列纵向滚动 | 双列（左侧主内容 + 右侧边栏） |
| 导航栏 | 底部导航栏 | 侧边导航栏 |
| 社交动态 | 显示图片缩略图 | 不显示图片 |
| 快速操作 | 无 | 右侧边栏提供 4 个快速入口 |
| 对话框位置 | 底部弹出 | 居中弹出 |

---

## 性能优化

1. **并行加载**: 使用 `Promise.all` 并行加载多个数据源
2. **数据监听**: 仅监听必要的数据变更，避免过度刷新
3. **AI 缓存**: 30 分钟内不重复请求 AI 建议
4. **懒加载**: 社交动态仅显示前 2 条，点击"更多"加载更多
5. **动画优化**: 使用 `TransitionEffect.OPACITY` 实现平滑切换
