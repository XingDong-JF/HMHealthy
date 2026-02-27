# Plan 模块说明文档

## 模块概述

Plan 模块是运动计划管理模块，提供计划浏览、加入、创建、打卡等功能。支持当前计划、历史计划、推荐计划三个标签页，以及新增计划功能。

## 目录结构

```
features/plan/
├── src/main/ets/
│   └── pages/
│       └── PlanPage.ets    # 计划页面主组件
├── Index.ets               # 模块入口
├── build-profile.json5     # 构建配置
├── BuildProfile.ets        # 构建配置脚本
├── .gitignore
├── hvigorfile.ts           # Hvigor 构建脚本
└── oh-package.json5        # 依赖配置
```

## 主要功能

### 1. 标签页切换

#### 标签页列表
- **当前计划**: 显示用户正在进行中的计划
- **历史计划**: 显示用户已完成的计划
- **推荐计划**: 显示推荐的计划列表（静态 Mock 数据）
- **新增计划**: 创建自定义计划

#### 标签页样式
```arkts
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
```

---

### 2. 当前计划

#### 今日目标统计
显示今日运动数据概览：
- **运动分钟**: 今日运动总时长
- **消耗卡路里**: 今日消耗的卡路里
- **完成项目**: 已完成项目数 / 总项目数
- **公里数**: 今日运动距离（仅平板端显示）
- **平均心率**: 今日平均心率（仅平板端显示）
- **完成率**: 今日完成百分比（仅平板端显示）

#### 统计数据加载
```arkts
async refreshData() {
  this.currentPlans = await PlanRepository.getUserPlans(PlanStatus.IN_PROGRESS)
  this.historyPlans = await PlanRepository.getUserPlans(PlanStatus.COMPLETED)
  this.todayGoal = await PlanRepository.getTodayStats()
  this.isDataLoaded = true
  
  // 推荐计划保持静态 Mock 数据
  this.recommendPlans = this.initRecommendPlans()
}
```

#### 计划列表展示
- **手机端**: 横向滚动列表，每个计划卡片显示图标、标题、状态
- **平板端**: 网格布局，每个计划卡片显示图标、标题、时间、状态、操作按钮

#### 计划卡片样式（手机端）
```arkts
@Builder
PlanItemCardPhone(item: PlanItem) {
  Row() {
    Stack({ alignContent: Alignment.Center }) {
      Text(item.icon).fontSize(20)
    }.width(48).height(48).borderRadius(12)
    .backgroundColor(item.status === PlanStatus.COMPLETED ? '#14B8A6' :
      item.status === PlanStatus.IN_PROGRESS ? '#F59E0B' : '#3B82F6')

    Column() {
      Text(item.title).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#1F2937')
      Text(item.time).fontSize(13).fontColor('#6B7280').margin({ top: 4 })
    }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })

    Text(item.statusText).fontSize(11).fontColor(Color.White)
      .padding({ left: 12, right: 12, top: 4, bottom: 4 })
      .backgroundColor(item.statusColor).borderRadius(Constants.RADIUS_FULL)
  }.width('100%').padding(12).borderRadius(Constants.RADIUS_LG)
  .linearGradient({
    direction: GradientDirection.Right,
    colors: item.status === PlanStatus.COMPLETED ? [['#D1FAE5', 0], ['#A7F3D0', 1]] :
      item.status === PlanStatus.IN_PROGRESS ? [['#FEF3C7', 0], ['#FDE68A', 1]] :
        [['#EFF6FF', 0], ['#DBEAFE', 1]]
  }).margin({ bottom: 12 })
}
```

#### 计划卡片样式（平板端）
```arkts
@Builder
PlanItemCardTablet(item: PlanItem) {
  Column() {
    Stack({ alignContent: Alignment.Center }) {
      Text(item.icon).fontSize(24)
    }.width(56).height(56).borderRadius(16)
    .backgroundColor(item.status === PlanStatus.COMPLETED ? '#14B8A6' :
      item.status === PlanStatus.IN_PROGRESS ? '#F59E0B' : '#3B82F6')

    Text(item.title).fontSize(14).fontWeight(FontWeight.Medium).fontColor('#1F2937')
      .margin({ top: 12 }).textAlign(TextAlign.Center)

    Text(item.time).fontSize(12).fontColor('#6B7280').margin({ top: 4 })

    Text(item.statusText).fontSize(11).fontColor(item.statusColor)
      .padding({ left: 12, right: 12, top: 4, bottom: 4 })
      .backgroundColor(item.status === PlanStatus.COMPLETED ? '#D1FAE5' :
        item.status === PlanStatus.IN_PROGRESS ? '#FEF3C7' : '#F3F4F6')
      .borderRadius(Constants.RADIUS_FULL).margin({ top: 12 })
  }.width('31%').padding(16).borderRadius(Constants.RADIUS_LG)
  .linearGradient({
    direction: GradientDirection.RightBottom,
    colors: item.status === PlanStatus.COMPLETED ? [['#D1FAE5', 0], ['#A7F3D0', 1]] :
      item.status === PlanStatus.IN_PROGRESS ? [['#FEF3C7', 0], ['#FDE68A', 1]] :
        [['#EFF6FF', 0], ['#DBEAFE', 1]]
  })
}
```

---

### 3. 打卡功能

#### 打卡对话框
```arkts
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
        // 打开沉浸式训练页面
        this.trainingDialogController = new CustomDialogController({
          builder: TrainingPage({
            trainingType: plan.title,
            onComplete: async (duration, calories) => {
              // 沉浸式训练完成后自动打卡
              await PlanRepository.clockIn(plan.id, duration, calories, 5)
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
```

#### 打卡数据流
1. 用户输入运动时长、卡路里、心情
2. 调用 `PlanRepository.clockIn()` 写入 `plan_records` 表
3. 计算运动产生的步数（每分钟≈100步）
4. 调用 `HealthRepository.addExerciseSteps()` 追加到今日累计
5. 刷新健康快照（`HealthRepository.refreshAndSaveSnapshot()`）
6. 刷新 UI 数据

---

### 4. 推荐计划

#### 推荐计划列表（静态 Mock 数据）
```arkts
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
```

#### 推荐计划卡片
```arkts
PlanCard({
  plan: plan,
  currentBreakpoint: this.currentBreakpoint,
  type: 'recommend',
  onDetail: () => {
    this.showDetailDialog(plan)
  },
  onJoin: () => {
    this.showDetailDialog(plan)
  }
})
```

---

### 5. 加入计划

#### 详情对话框
```arkts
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
```

#### 加入计划流程
1. 检查是否已有进行中计划（可选提示）
2. 调用 `PlanRepository.joinPlan()` 写入 `plans` 表
3. 刷新 UI 数据
4. 切换到"当前计划"标签页

---

### 6. 新增计划

#### 创建计划对话框
```arkts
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
```

#### 创建计划流程
1. 用户输入计划标题、描述、周期、颜色
2. 调用 `PlanRepository.joinPlan()` 写入 `plans` 表
3. 刷新 UI 数据
4. 切换到"当前计划"标签页

---

### 7. AI 推荐

#### AI 推荐对话框
```arkts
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
```

#### AI 推荐流程
1. 打开 AI 聊天对话框
2. 发送推荐请求（包含用户运动数据上下文）
3. AI 生成计划（JSON 格式）
4. 解析计划数据并显示计划卡片
5. 用户可查看详情或直接加入

---

## 依赖关系

### 模块依赖
- **@ohos/common**: 依赖 Common 模块的所有公共组件、工具类和数据仓库

### 使用的主要组件
- **PlanCard**: 计划卡片（当前计划/推荐计划）
- **RecommendPlanCard**: 推荐计划卡片
- **PlanExecuteDialog**: 打卡执行对话框
- **PlanDetailDialog**: 计划详情对话框
- **PlanCreateDialog**: 创建计划对话框
- **AiChatDialog**: AI 聊天对话框
- **TrainingPage**: 沉浸式训练页面

### 使用的主要仓库
- **PlanRepository**: 计划数据仓库
- **HealthRepository**: 健康数据仓库

### 使用的主要模型
- **PlanData**: 计划数据模型
- **PlanStatus**: 计划状态枚举
- **TodayGoalData**: 今日目标数据模型

---

## 状态管理

### 组件状态
```arkts
@State activeTab: number = 0  // 0: 当前计划, 1: 历史计划, 2: 推荐计划, 3: 新增计划
@State currentPlans: PlanData[] = []
@State historyPlans: PlanData[] = []
@State recommendPlans: PlanData[] = []
@State todayGoal: TodayGoalData = new TodayGoalData()
@State isDataLoaded: boolean = false
```

### 全局状态
```arkts
@StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
```

---

## 响应式适配

### 断点判断
```arkts
if (this.currentBreakpoint === BreakpointType.LG) {
  // 平板端布局
  Grid() {
    ForEach(this.plans, (plan: PlanData): void => {
      GridItem() {
        PlanCard({ plan, currentBreakpoint: this.currentBreakpoint, type: 'current', ... })
      }
    })
  }.columnsTemplate('1fr 1fr 1fr').rowsGap(16).columnsGap(16).width('100%')
} else {
  // 手机端布局
  List({ space: 12 }) {
    ForEach(this.plans, (plan: PlanData): void => {
      ListItem() {
        PlanCard({ plan, currentBreakpoint: this.currentBreakpoint, type: 'current', ... })
      }
    })
  }.listDirection(Axis.Horizontal).width('100%').height(130).scrollBar(BarState.Off)
}
```

### 适配差异
| 特性 | 手机端 | 平板端 |
|------|--------|--------|
| 计划列表 | 横向滚动列表 | 3 列网格布局 |
| 今日目标 | 显示 3 项统计 | 显示 6 项统计 |
| 对话框位置 | 底部弹出 | 居中弹出 |
| 计划卡片 | 简化样式（图标+标题+状态） | 完整样式（图标+标题+时间+状态+操作） |

---

## 数据监听

```arkts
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
  this.recommendPlans = this.initRecommendPlans()
}
```

---

## 交互流程

### 1. 打卡流程
```
用户点击"打卡" 
→ 打开打卡对话框 
→ 用户输入运动时长、卡路里、心情 
→ 点击"确认" 
→ 写入 plan_records 表 
→ 计算运动步数并追加到今日累计 
→ 刷新健康快照 
→ 刷新 UI 
→ 显示成功提示
```

### 2. 加入计划流程
```
用户点击推荐计划 
→ 打开详情对话框 
→ 查看计划详情 
→ 点击"加入计划" 
→ 检查是否已有进行中计划（可选提示） 
→ 写入 plans 表 
→ 刷新 UI 
→ 切换到"当前计划"标签页 
→ 显示成功提示
```

### 3. 创建计划流程
```
用户点击"新增计划"标签 
→ 打开创建计划对话框 
→ 用户输入计划标题、描述、周期、颜色 
→ 点击"确认" 
→ 写入 plans 表 
→ 刷新 UI 
→ 切换到"当前计划"标签页 
→ 显示成功提示
```

### 4. AI 推荐流程
```
用户点击"AI 推荐"按钮 
→ 打开 AI 聊天对话框 
→ 发送推荐请求（包含用户运动数据上下文） 
→ AI 生成计划（JSON 格式） 
→ 解析计划数据并显示计划卡片 
→ 用户可查看详情或直接加入
```
