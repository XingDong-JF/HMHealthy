
import {
  HealthRepository,
  HealthScoreUtil,
  RdbManager,
  PlanRepository,
  PlanStatus,
  EnvironmentInput,
  VitalsInput
} from '@ohos/common';
import router from '@ohos.router';
import { SplashPage } from './SplashPage';

@Entry
@Component
struct Index {
  @State showSplash: boolean = true;
  @State steps: number = 3000;
  @State calories: number = 0;
  @State heartRate: number = 72;
  @State sleepHours: number = 0;
  
  // 动画状态
  @State waveOffset: number = 0;
  // 步数/心率定时递增器
  private vitalTimer: number = 0;
  // 防重入锁：避免 notifyDataChange → refreshData → notifyDataChange 无限循环
  private isRefreshing: boolean = false;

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

  /**
   * 模拟步数向上随机递增 & 心率上下波动
   * 每30秒触发一次，写入DB实现三端分布式同步
   * 写入后直接更新UI，不走refreshData避免循环
   */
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

  /**
   * 只读刷新：从DB读取数据更新UI，不写入DB
   * 避免 refreshData → 写DB → notifyDataChange → refreshData 无限循环
   */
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

  build() {
    Stack() {
      if (!this.showSplash) {
        Stack() {
          // 纯黑背景 (OLED省电)
          Rect().width('100%').height('100%').fill(Color.Black)

          Column() {
            // ── 步数环形指示器 (表盘核心) ──
            Stack({ alignContent: Alignment.Center }) {
              // 背景环
              Progress({ value: 0, total: 100, type: ProgressType.Ring })
                .width(120)
                .height(120)
                .color('rgba(255,255,255,0.08)')
                .style({ strokeWidth: 6 })
              // 进度环 (目标 10000 步)
              Progress({ value: Math.min(this.steps / 100, 100), total: 100, type: ProgressType.Ring })
                .width(120)
                .height(120)
                .color('#14B8A6')
                .style({ strokeWidth: 6 })

              // 中心内容
              Column() {
                Text('👟').fontSize(18)
                Text(`${this.steps}`)
                  .fontSize(30)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                  .margin({ top: 2 })
                Text('/ 10000 步')
                  .fontSize(9)
                  .fontColor('rgba(255,255,255,0.4)')
              }
              .justifyContent(FlexAlign.Center)
            }
            .margin({ top: 4 })

            // ── 心率 & 睡眠 (紧凑单行) ──
            Row() {
              // 心率
              Row() {
                Text('❤️').fontSize(11).margin({ right: 3 })
                Text(`${this.heartRate}`)
                  .fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FB7185')
                Text(' bpm').fontSize(9).fontColor('rgba(255,255,255,0.35)')
                  .margin({ bottom: -1 })
              }
              .alignItems(VerticalAlign.Bottom)

              // 分隔点
              Circle({ width: 3, height: 3 })
                .fill('rgba(255,255,255,0.2)')
                .margin({ left: 12, right: 12 })

              // 睡眠
              Row() {
                Text('😴').fontSize(11).margin({ right: 3 })
                Text(`${this.sleepHours.toFixed(1)}`)
                  .fontSize(16).fontWeight(FontWeight.Bold).fontColor('#A78BFA')
                Text(' h').fontSize(9).fontColor('rgba(255,255,255,0.35)')
                  .margin({ bottom: -1 })
              }
              .alignItems(VerticalAlign.Bottom)
            }
            .margin({ top: 10 })
            .justifyContent(FlexAlign.Center)

            // ── 开始运动按钮 ──
            Button('开始运动', { type: ButtonType.Capsule, stateEffect: true })
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .backgroundColor('#3B82F6')
              .width(88)
              .height(32)
              .margin({ top: 12 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/PlanList' });
              })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        }
        .transition(TransitionEffect.OPACITY.animation({ duration: 500 }))
      }

      if (this.showSplash) {
        SplashPage({
          onFinish: () => {
            this.showSplash = false;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }
}
