# Wearable 模块说明文档

## 模块概述

Wearable 模块是手表端产品模块，提供手表专用的应用入口、页面布局和交互方式。该模块专注于健康数据展示和运动打卡，支持步数、心率、睡眠等生命体征的实时显示，以及运动计时和打卡功能。

## 目录结构

```
products/wearable/
├── src/main/ets/
│   ├── pages/
│   │   ├── Index.ets           # 主页面（手表表盘）
│   │   ├── PlanList.ets         # 计划列表页面
│   │   ├── Training.ets         # 沉浸式训练页面
│   │   └── SplashPage.ets       # 启动页
│   ├── wearableability/
│   │   └── WearableAbility.ets  # 手表端入口 Ability
│   └── wearablebackupability/
│       └── WearableBackupAbility.ets  # 手表端备份恢复 Ability
├── Index.ets                   # 模块入口
├── build-profile.json5         # 构建配置
├── hvigorfile.ts              # Hvigor 构建脚本
├── .gitignore
└── oh-package.json5           # 依赖配置
```

## 主要功能

### 1. 入口 Ability

#### WearableAbility.ets
手表端入口 Ability，负责应用初始化和生命周期管理。

#### onCreate
```arkts
onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
  hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate')
  
  // 初始化数据库和数据
  AppStorage.setOrCreate('isDBReady', false)
  this.initData()
}
```

#### initData
```arkts
async initData() {
  try {
    await RdbManager.getInstance().init(this.context)
    await PlanRepository.initData()
    AppStorage.setOrCreate('isDBReady', true)
    hilog.info(DOMAIN, TAG, 'Data initialized successfully')
  } catch (err) {
    hilog.error(DOMAIN, TAG, 'Failed to initialize data: %{public}s', JSON.stringify(err) ?? '')
  }
}
```

#### onWindowStageCreate
```arkts
onWindowStageCreate(windowStage: window.WindowStage): void {
  hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageCreate')

  windowStage.getMainWindow().then((windowClass: window.Window) => {
    // 设置沉浸式状态栏
    windowClass.setWindowLayoutFullScreen(true)
  })

  // 加载首页
  windowStage.loadContent('pages/Index', (err) => {
    if (err.code) {
      hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '')
      return
    }
    hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.')
  })
}
```

---

### 2. 主页面

#### Index.ets
主页面，显示手表表盘，展示步数、心率、睡眠等生命体征。

#### 页面结构
```arkts
Stack() {
  if (!this.showSplash) {
    Stack() {
      // 纯黑背景 (OLED省电)
      Rect().width('100%').height('100%').fill(Color.Black)

      Column() {
        // 步数环形指示器 (表盘核心)
        Stack({ alignContent: Alignment.Center }) {
          // 背景环
          Progress({ value: 0, total: 100, type: ProgressType.Ring })
            .width(120).height(120).color('rgba(255,255,255,0.08)').style({ strokeWidth: 6 })
          // 进度环 (目标 10000 步)
          Progress({ value: Math.min(this.steps / 100, 100), total: 100, type: ProgressType.Ring })
            .width(120).height(120).color('#14B8A6').style({ strokeWidth: 6 })

          // 中心内容
          Column() {
            Text('👟').fontSize(18)
            Text(`${this.steps}`).fontSize(30).fontWeight(FontWeight.Bold).fontColor(Color.White).margin({ top: 2 })
            Text('/ 10000 步').fontSize(9).fontColor('rgba(255,255,255,0.4)')
          }
          .justifyContent(FlexAlign.Center)
        }
        .margin({ top: 4 })

        // 心率 & 睡眠 (紧凑单行)
        Row() {
          Row() {
            Text('❤️').fontSize(11).margin({ right: 3 })
            Text(`${this.heartRate}`).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FB7185')
            Text(' bpm').fontSize(9).fontColor('rgba(255,255,255,0.35)').margin({ bottom: -1 })
          }
          .alignItems(VerticalAlign.Bottom)

          Circle({ width: 3, height: 3 }).fill('rgba(255,255,255,0.2)').margin({ left: 12, right: 12 })

          Row() {
            Text('😴').fontSize(11).margin({ right: 3 })
            Text(`${this.sleepHours.toFixed(1)}`).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#A78BFA')
            Text(' h').fontSize(9).fontColor('rgba(255,255,255,0.35)').margin({ bottom: -1 })
          }
          .alignItems(VerticalAlign.Bottom)
        }
        .margin({ top: 10 }).justifyContent(FlexAlign.Center)

        // 开始运动按钮
        Button('开始运动', { type: ButtonType.Capsule, stateEffect: true })
          .fontSize(12).fontWeight(FontWeight.Medium).fontColor(Color.White)
          .backgroundColor('#3B82F6').width(88).height(32).margin({ top: 12 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/PlanList' });
          })
      }
      .width('100%').height('100%').justifyContent(FlexAlign.Center)
    }
    .transition(TransitionEffect.OPACITY.animation({ duration: 500 }))
  }

  if (this.showSplash) {
    SplashPage({ onFinish: () => { this.showSplash = false; } })
  }
}
.width('100%').height('100%').backgroundColor(Color.Black)
```

---

### 3. 数据加载与模拟

#### 数据初始化
```arkts
async aboutToAppear() {
  console.info('[Wearable] aboutToAppear: initializing DB...');
  await RdbManager.getInstance().init(getContext(this));
  console.info('[Wearable] DB initialized, loading data...');

  // 首次加载数据
  await this.refreshData();

  // 首次初始化健康快照（写入DB一次，后续不在refreshData中重复写）
  try {
    await HealthRepository.refreshAndSaveSnapshot();
    console.info('[Wearable] Initial health snapshot saved');
  } catch (e) {
    console.error('[Wearable] Initial snapshot failed:', e);
  }

  // 监听运动打卡数据变更（只做只读刷新）
  PlanRepository.onDataChange(() => {
    console.info('[Wearable] PlanRepository data changed, refreshing UI...');
    this.refreshData();
  });

  // 监听 health_metrics 分布式远端同步（只做只读刷新）
  HealthRepository.onDataChange(() => {
    console.info('[Wearable] HealthRepository data changed, refreshing UI...');
    this.refreshData();
  });

  // 启动波浪动画
  setInterval(() => {
    animateTo({ duration: 2000, curve: Curve.Linear }, () => {
      this.waveOffset = this.waveOffset === 0 ? 20 : 0;
    })
  }, 2000);

  // 每30秒模拟步数向上随机递增 + 心率上下波动，写入DB分布式同步
  this.vitalTimer = setInterval(() => {
    this.simulateVitalUpdate();
  }, 30000);
  console.info('[Wearable] 30s vital timer started');
}
```

#### 模拟生命体征更新
```arkts
async simulateVitalUpdate() {
  try {
    // 步数: 在当前值基础上随机增加 15~40 步
    const stepIncrement = 15 + Math.floor(Math.random() * 26);
    const newSteps = Math.min(this.steps + stepIncrement, 30000);

    // 心率: 在当前值基础上随机波动 -3 ~ +3，限定在 60~90 正常区间
    const hrDelta = Math.floor(Math.random() * 7) - 3;
    const newHR = Math.max(60, Math.min(90, this.heartRate + hrDelta));

    console.info(`[Wearable] vitalUpdate: steps ${this.steps}→${newSteps}(+${stepIncrement}), HR ${this.heartRate}→${newHR}(${hrDelta >= 0 ? '+' : ''}${hrDelta})`);

    // 写入DB（触发分布式同步到Phone/Tablet端）
    await HealthRepository.updateTodayStepsAndHeartRate(newSteps, newHR);

    // 直接更新UI（不走refreshData，避免触发notifyDataChange循环）
    this.steps = newSteps;
    this.heartRate = newHR;
  } catch (e) {
    console.error('[Wearable] simulateVitalUpdate failed:', e);
  }
}
```

#### 只读刷新数据
```arkts
async refreshData() {
  if (this.isRefreshing) {
    console.info('[Wearable] refreshData skipped: already refreshing');
    return;
  }
  this.isRefreshing = true;

  try {
    // 从DB读取今日步数和心率（分布式同步的唯一数据源）
    this.steps = await HealthRepository.getTodaySteps();
    this.heartRate = await HealthRepository.getTodayHeartRate();

    // 从 plan_records 聚合今日运动数据
    const exercise = await HealthRepository.getTodayExerciseInput();
    // 生成睡眠数据（依赖运动和心情）
    const vitals = HealthScoreUtil.generateSimulatedVitals(
      exercise.todayDuration, exercise.todayCalories, exercise.avgMood
    );
    this.sleepHours = vitals.sleepHours;
    this.calories = exercise.todayCalories;

    console.info(`[Wearable] refreshData OK: steps=${this.steps}, HR=${this.heartRate}, sleep=${this.sleepHours}h, cal=${this.calories}`);
  } catch (e) {
    console.error('[Wearable] refreshData failed:', e);
  } finally {
    this.isRefreshing = false;
  }
}
```

---

### 4. 计划列表页面

#### PlanList.ets
计划列表页面，显示今日计划，支持点击进入训练。

#### 页面结构
```arkts
Column() {
  // 顶部：计划列表标题
  Row() {
    Text('今日计划').fontSize(14).fontWeight(FontWeight.Bold).fontColor(Color.White)
    Blank()
    Text(`${this.completed}/${this.plans.length}`).fontSize(12).fontColor('rgba(255,255,255,0.4)')
  }
  .width('100%').padding({ left: 12, right: 12, top: 8, bottom: 8 })

  // 计划列表
  List({ space: 8 }) {
    ForEach(this.plans, (plan: PlanItem) => {
      ListItem() {
        Row() {
          Text(plan.icon).fontSize(16).margin({ right: 8 })
          Text(plan.title).fontSize(13).fontWeight(FontWeight.Medium).fontColor(Color.White)
          Blank()
          if (plan.status === PlanStatus.COMPLETED) {
            Text('✓').fontSize(14).fontColor('#10B981')
          } else {
            Button('开始', { type: ButtonType.Capsule, stateEffect: true })
              .fontSize(11).fontColor(Color.White).backgroundColor(plan.theme)
              .height(24).onClick(() => {
                router.pushUrl({ url: 'pages/Training', params: { planId: plan.id, planTitle: plan.title, themeColor: plan.theme } as ESObject });
              })
          }
        }
        .width('100%').padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor('rgba(255,255,255,0.08)').borderRadius(8)
      }
    })
  }
  .width('100%').layoutWeight(1).scrollBar(BarState.Off).edgeEffect(EdgeEffect.Spring)
}
.width('100%').height('100%').backgroundColor(Color.Black)
```

---

### 5. 沉浸式训练页面

#### Training.ets
沉浸式训练页面，支持计时、卡路里、动态指标追踪和长按结束。

#### 页面结构
```arkts
Stack() {
  // 全黑背景 (更省电，更专业)
  Rect().width('100%').height('100%').fill(Color.Black)

  // 结束进度圆环 (长按时显示在结束按钮周围)
  if (this.holdProgress > 0) {
    Rect().width('100%').height('100%').fill('rgba(0,0,0,0.7)')
  }

  Column() {
    // 顶部：计划标题 & 状态
    Text(this.planTitle).fontSize(14).fontColor('#9CA3AF').margin({ top: 10, bottom: 2 })
    
    // 巨型计时器
    Text(this.formatTime(this.duration))
      .fontSize(48).fontWeight(FontWeight.Bold).fontColor(this.isRunning ? this.themeColor : '#6B7280')
      .fontFamily('HarmonyOS Sans Condensed').margin({ bottom: 8 })
    
    // 中间：核心指标
    Row() {
      // 左侧：卡路里
      Column() {
        Row() {
           Text('🔥').fontSize(12).margin({ right: 2 })
           Text(`${this.calories.toFixed(2)}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }
        Text('Kcal').fontSize(10).fontColor('#6B7280')
      }
      
      Divider().vertical(true).height(20).color('#333').margin({ left: 12, right: 12 })

      // 右侧：动态指标
      Column() {
        Text(this.formatMetric()).fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White)
        Text(this.metricLabel).fontSize(10).fontColor('#6B7280')
      }
    }
    .margin({ bottom: 16 })

    // 底部：控制按钮区
    Row() {
      // 暂停/开始按钮
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        if (this.isRunning) {
           Rect().width(14).height(14).fill(Color.Black).radius(2)
        } else {
           Polygon().points([[0, 0], [0, 14], [12, 7]]).fill(Color.Black).margin({ left: 3 })
        }
      }
      .width(48).height(48).backgroundColor(this.isRunning ? '#F59E0B' : '#10B981')
      .onClick(() => { this.toggleTimer(); }).margin({ right: 16 })

      // 结束按钮 (固定尺寸防止跳动)
      Stack() {
        Progress({ value: this.holdProgress, total: 100, type: ProgressType.Ring })
          .width(56).height(56).color('#EF4444').style({ strokeWidth: 4 })
          .opacity(this.holdProgress > 0 ? 1 : 0)
        
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Rect().width(14).height(14).fill(Color.White).radius(2)
        }
        .width(48).height(48).backgroundColor('#EF4444')
        .gesture(
          LongPressGesture({ repeat: true, duration: 300 })
            .onAction(() => { this.startHold(); })
            .onActionEnd(() => { this.endHold(); })
            .onActionCancel(() => { this.endHold(); })
        )
      }
    }.width(56).height(56)
    }
    .alignItems(VerticalAlign.Center)
    
    // 操作提示
    Text(this.isRunning ? '点击暂停' : '点击开始 | 长按结束')
      .fontSize(10).fontColor('rgba(255,255,255,0.3)').margin({ top: 8 })
  }
  .width('100%').height('100%').justifyContent(FlexAlign.Start)
}
```

#### 计时器逻辑
```arkts
startTraining() {
  this.isRunning = true;
  this.timer = setInterval(() => {
    this.duration++;
    
    // 模拟真实数据 (心率波动范围 110-150)
    const currentHeartRate = 110 + Math.floor(Math.random() * 40);
    
    // 卡路里：每5秒随机增加 0.5~1.3 kcal，保留2位小数
    if (this.duration % 5 === 0) {
       this.calories = parseFloat((this.calories + Math.random() * 0.8 + 0.5).toFixed(2));
    }
    
    // 动态指标：用整数累加避免浮点误差
    if (this.metricLabel === '公里') {
       this.metricRaw += 3; // 每秒约3米
    } else if (this.metricLabel === '燃脂值') {
       this.metricRaw += 2; // 整数累加
    } else {
       this.metricRaw += 1; // 心流整数累加
    }
  }, 1000);
}

pauseTraining() {
  this.isRunning = false;
  if (this.timer) {
    clearInterval(this.timer);
    this.timer = 0;
  }
}
```

#### 长按结束逻辑
```arkts
startHold() {
  if (this.holdTimer !== 0) return;
  this.holdProgress = 0;
  // 总时长 ~1.2s 完成，每 30ms 更新一次，步长 2.5
  this.holdTimer = setInterval(() => {
    this.holdProgress = Math.min(this.holdProgress + 2.5, 100);
    if (this.holdProgress >= 100) {
      clearInterval(this.holdTimer);
      this.holdTimer = 0;
      this.finishTraining();
    }
  }, 30);
}

endHold() {
  if (this.holdTimer) {
    clearInterval(this.holdTimer);
    this.holdTimer = 0;
  }
  if (this.holdProgress < 100) {
    this.holdProgress = 0;
  }
}
```

#### 完成训练
```arkts
async finishTraining() {
  if (this.isFinished) return;
  this.isFinished = true;
  
  this.stopTimer();
  const durationMinutes = Math.ceil(this.duration / 60);
  
  try {
    // 1. 写入打卡记录 → plan_records 表
    await PlanRepository.clockIn(this.planId, durationMinutes, this.calories, 4);
    
    // 2. 运动产生的步数追加到今日累计（每分钟运动≈100步）→ 写入DB分布式同步
    const exerciseSteps = durationMinutes * 100;
    await HealthRepository.addExerciseSteps(exerciseSteps);
    
    // 3. 刷新健康快照 → health_metrics 分布式表（触发多端同步）
    await HealthRepository.refreshAndSaveSnapshot();
    
    promptAction.showToast({ message: '训练完成!', duration: 1500 });
    
    setTimeout(() => {
      router.back();
    }, 1000);
  } catch (e) {
    console.error('Training finish failed:', e);
    this.isFinished = false; // 允许重试
  }
}
```

---

### 6. 启动页

#### SplashPage.ets
启动页，展示应用 Logo 和名称，2 秒后自动跳转到主页面。

#### 启动页结构
```arkts
Stack({ alignContent: Alignment.Center }) {
  Column() {
    // Logo
    Image($r('app.media.ic_splash_logo'))
      .width(80)
      .height(80)

    // 标题
    Text('鸿蒙运动健康')
      .fontSize(24)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1F2937')
      .margin({ top: 16 })

    // 副标题
    Text('HarmonyOS Health')
      .fontSize(14)
      .fontColor('#9CA3AF')
      .margin({ top: 4 })

    // 加载指示器
    LoadingProgress()
      .width(24)
      .height(24)
      .color('#14B8A6')
      .margin({ top: 32 })
  }
  .width('100%')
  .height('100%')
  .justifyContent(FlexAlign.Center)
  .backgroundColor(Color.White)
}
.width('100%')
.height('100%')
```

---

## 依赖关系

### 模块依赖
- **@ohos/common**: 依赖 Common 模块的数据仓库和工具类

### 使用的主要仓库
- **HealthRepository**: 健康数据仓库
- **PlanRepository**: 计划数据仓库

### 使用的主要工具
- **HealthScoreUtil**: 健康评分工具
- **RdbManager**: 数据库管理器

---

## 状态管理

### 组件状态
```arkts
@State showSplash: boolean = true;
@State steps: number = 3000;
@State calories: number = 0;
@State heartRate: number = 72;
@State sleepHours: number = 0;
@State waveOffset: number = 0;
@State isRefreshing: boolean = false;
```

---

## 响应式适配

手表端为固定布局，不需要响应式适配。

### 适配特性
| 特性 | 说明 |
|------|------|
| 屏幕尺寸 | 454 x 454 |
| 背景颜色 | 纯黑（OLED 省电） |
| 字体颜色 | 白色为主 |
| 对话框位置 | 无对话框 |
| 导航方式 | 无导航栏 |

---

## 交互流程

### 1. 应用启动流程
```
应用启动 
→ WearableAbility.onCreate 
→ 初始化数据库和数据 
→ WearableAbility.onWindowStageCreate 
→ 设置沉浸式状态栏 
→ 加载首页 
→ 显示启动页 
→ 2 秒后跳转到主页面
```

### 2. 开始运动流程
```
用户点击"开始运动"按钮 
→ 跳转到计划列表页面 
→ 用户点击计划卡片上的"开始"按钮 
→ 跳转到沉浸式训练页面 
→ 用户点击"开始"按钮 
→ 启动计时器 
→ 显示计时、卡路里、动态指标 
→ 用户点击"暂停"按钮 
→ 暂停计时器 
→ 用户长按"结束"按钮 
→ 显示结束进度圆环 
→ 进度达到 100% 
→ 写入打卡记录 
→ 追加运动步数 
→ 刷新健康快照 
→ 显示"训练完成"提示 
→ 返回计划列表页面
```

---

## 数据同步

### 步数和心率同步
```arkts
// 每30秒模拟步数向上随机递增 + 心率上下波动
this.vitalTimer = setInterval(() => {
  this.simulateVitalUpdate();
}, 30000);

async simulateVitalUpdate() {
  try {
    const stepIncrement = 15 + Math.floor(Math.random() * 26);
    const newSteps = Math.min(this.steps + stepIncrement, 30000);
    const hrDelta = Math.floor(Math.random() * 7) - 3;
    const newHR = Math.max(60, Math.min(90, this.heartRate + hrDelta));

    // 写入DB（触发分布式同步到Phone/Tablet端）
    await HealthRepository.updateTodayStepsAndHeartRate(newSteps, newHR);

    // 直接更新UI（不走refreshData，避免触发notifyDataChange循环）
    this.steps = newSteps;
    this.heartRate = newHR;
  } catch (e) {
    console.error('[Wearable] simulateVitalUpdate failed:', e);
  }
}
```

### 打卡数据同步
```arkts
async finishTraining() {
  // 1. 写入打卡记录 → plan_records 表
  await PlanRepository.clockIn(this.planId, durationMinutes, this.calories, 4);
  
  // 2. 运动产生的步数追加到今日累计（每分钟运动≈100步）→ 写入DB分布式同步
  const exerciseSteps = durationMinutes * 100;
  await HealthRepository.addExerciseSteps(exerciseSteps);
  
  // 3. 刷新健康快照 → health_metrics 分布式表（触发多端同步）
  await HealthRepository.refreshAndSaveSnapshot();
}
```

---

## 构建配置

### build-profile.json5
```json5
{
  "apiType": "stageMode",
  "buildOption": {},
  "targets": [
    {
      "name": "default"
    }
  ]
}
```

---

## hvigorfile.ts

```typescript
import { hapTasks } from '@ohos/hvigor-ohos-plugin';
import { hapTasks } from '@ohos/hvigor-ohos-plugin';
export { hapTasks } from '@ohos/hvigor-ohos-plugin';
```