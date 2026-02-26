import { Constants } from '../constants/Constants';
import { BreakpointType } from '../utils/BreakpointSystem';
import { backgroundTaskManager } from '@kit.BackgroundTasksKit';
import { notificationManager } from '@kit.NotificationKit';
import { common, wantAgent } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { preferences } from '@kit.ArkData';
import { NotificationUtil } from '../utils/NotificationUtil';
import { KEY_WORKOUT_BG } from './SettingsDialog';

const PREF_NAME = 'hm_healthy_prefs';
const NOTIFICATION_ID = 1001;

@CustomDialog
export struct TrainingPage {
  controller: CustomDialogController;
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM;
  
  // Params
  trainingType: string = '自由训练';
  @State bgImage: ResourceStr = $r('app.media.paobu_phone'); // Default
  
  // State
  @State duration: number = 0;
  @State isPaused: boolean = false;
  // 使用整数累加避免浮点精度丢失
  private distanceMeters: number = 0; // 米
  private caloriesCenti: number = 0;  // 0.01 kcal
  @State distance: number = 0.00;
  @State calories: number = 0;
  @State heartRate: number = 75;
  @State countdown: number = 3;
  @State isStarted: boolean = false;
  @State enableWorkoutBg: boolean = true;

  timer: number = -1;
  heartRateTimer: number = -1;
  private isBackgroundRunning: boolean = false;

  // Callbacks
  onComplete: (duration: number, calories: number) => void = () => {}

  async aboutToAppear() {
    // Load preference
    try {
      const context = getContext(this) as common.UIAbilityContext;
      const prefs = await preferences.getPreferences(context, PREF_NAME);
      this.enableWorkoutBg = await prefs.get(KEY_WORKOUT_BG, true) as boolean;
    } catch (e) {
      console.error('TrainingPage: Failed to load preferences');
    }

    // Determine background based on device and type (simplified logic)
    // In real app, we might map trainingType to specific images
    if (this.currentBreakpoint === BreakpointType.LG) {
        // Tablet images
        if (this.trainingType.includes('跑步')) this.bgImage = $r('app.media.paobu_tablet');
        else if (this.trainingType.includes('骑行')) this.bgImage = $r('app.media.qixing_tablet');
        else if (this.trainingType.includes('游泳')) this.bgImage = $r('app.media.youyong_tablet');
        else if (this.trainingType.includes('冥想')) this.bgImage = $r('app.media.mingxiang_tablet');
        else this.bgImage = $r('app.media.paobu_tablet'); // Fallback
    } else {
        // Phone images
        if (this.trainingType.includes('跑步')) this.bgImage = $r('app.media.paobu_phone');
        else if (this.trainingType.includes('骑行')) this.bgImage = $r('app.media.qixing_phone');
        else if (this.trainingType.includes('游泳')) this.bgImage = $r('app.media.youyong_phone');
        else if (this.trainingType.includes('冥想')) this.bgImage = $r('app.media.mingxiang_phone');
        else this.bgImage = $r('app.media.paobu_phone'); // Fallback
    }

    this.startCountdown();
  }

  aboutToDisappear() {
    this.stopTimer();
    this.stopBackgroundTask();
  }

  async startBackgroundTask() {
    if (!this.enableWorkoutBg) return;
    try {
      const context = getContext(this) as common.UIAbilityContext;

      // 创建 WantAgent，startBackgroundRunning 要求第三个参数为 WantAgent 对象
      const wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [
          {
            bundleName: context.abilityInfo.bundleName,
            abilityName: context.abilityInfo.name
          }
        ],
        operationType: wantAgent.OperationType.START_ABILITY,
        requestCode: 0,
        wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
      };
      const agent = await wantAgent.getWantAgent(wantAgentInfo);

      // 启动后台长时任务
      await backgroundTaskManager.startBackgroundRunning(context,
        backgroundTaskManager.BackgroundMode.DATA_TRANSFER,
        agent
      );
      this.isBackgroundRunning = true;
    } catch (e) {
      const err = e as BusinessError;
      console.error(`Failed to start background task: ${err.message ?? 'Unknown error'}`);
    }
  }

  async stopBackgroundTask() {
    if (!this.enableWorkoutBg || !this.isBackgroundRunning) return;
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await backgroundTaskManager.stopBackgroundRunning(context);
      // 主动取消通知，防止残留
      await NotificationUtil.cancelNotification(NOTIFICATION_ID);
    } catch (e) {
       console.error(`Failed to stop background task`);
    } finally {
      this.isBackgroundRunning = false;
    }
  }

  async updateNotification() {
    if (!this.enableWorkoutBg || this.isPaused) return; // 暂停时不更新
    await NotificationUtil.publishNotification(
      NOTIFICATION_ID,
      this.trainingType,
      `耗时 ${this.formatTime(this.duration)} | ${Math.round(this.calories)} 千卡`,
      notificationManager.SlotType.SERVICE_INFORMATION
    );
  }

  startCountdown() {
    const interval = setInterval(() => {
      this.countdown--;
      if (this.countdown <= 0) {
        clearInterval(interval);
        this.isStarted = true;
        this.startBackgroundTask(); // 启动后台保活
        this.startTimer();
      }
    }, 1000);
  }

  startTimer() {
    this.timer = setInterval(() => {
      if (!this.isPaused) {
        this.duration++;
        // Simulate metrics
        this.distanceMeters += 3; // 每秒约3米
        this.distance = this.distanceMeters / 1000;
        this.caloriesCenti += 15; // 每秒约0.15kcal
        this.calories = this.caloriesCenti / 100;
        
        // 更新通知 (每秒)
        this.updateNotification();
      }
    }, 1000);

    this.heartRateTimer = setInterval(() => {
       if (!this.isPaused) {
           // Random fluctuation around 120-150
           this.heartRate = Math.floor(120 + Math.random() * 30);
       }
    }, 2000);
  }

  stopTimer() {
    clearInterval(this.timer);
    clearInterval(this.heartRateTimer);
  }

  togglePause() {
    this.isPaused = !this.isPaused;
    if (this.isPaused) {
       NotificationUtil.publishNotification(
          NOTIFICATION_ID,
          this.trainingType,
          `已暂停 | ${this.formatTime(this.duration)}`,
          notificationManager.SlotType.SERVICE_INFORMATION
       );
    }
  }

  formatTime(seconds: number): string {
    const m = Math.floor(seconds / 60);
    const s = seconds % 60;
    return `${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
  }

  build() {
    Stack() {
      // Background Image
      Image(this.bgImage)
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      // Overlay
      Column() {
        // Safe Area Spacer
        Blank().height(38)

        if (!this.isStarted) {
          // Countdown
          Text(this.countdown.toString())
            .fontSize(120)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .shadow({ radius: 10, color: 'rgba(0,0,0,0.5)', offsetY: 4 })
        } else {
          // Top Metrics Panel
          Column() {
             Row() {
               Text(this.trainingType)
                 .fontSize(20)
                 .fontWeight(FontWeight.Bold)
                 .fontColor(Color.White)
               
               Blank()
               
               // Battery/Time/Signal could go here
             }
             .width('100%')
             .margin({ bottom: 20 })

             Row() {
               this.MetricItem('距离 (km)', (this.distanceMeters / 1000).toFixed(2))
               this.MetricItem('卡路里 (kcal)', Math.round(this.calories).toString())
               this.MetricItem('心率 (bpm)', this.heartRate.toString())
             }
             .width('100%')
             .justifyContent(FlexAlign.SpaceAround)
          }
          .width('90%')
          .padding(20)
          .backgroundColor('rgba(0, 0, 0, 0.4)') // Semi-transparent black
          .borderRadius(20)
          .backdropBlur(10) // Blur effect
          .margin({ top: 40 })

          Blank()

          // Center Timer
          Text(this.formatTime(this.duration))
            .fontSize(80)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .fontFamily('Monospace')
            .shadow({ radius: 10, color: 'rgba(0,0,0,0.5)', offsetY: 4 })
            .margin({ bottom: 40 })

          Blank()

          // Bottom Controls
          Row() {
            // Stop Button
            Button() {
               Text('⏹')
                 .fontSize(30)
                 .fontColor(Color.White)
            }
            .width(80)
            .height(80)
            .backgroundColor('#EF4444') // Red
            .borderRadius(40)
            .onClick(() => {
               this.onComplete(Math.ceil(this.duration / 60), Math.round(this.calories));
               this.stopBackgroundTask(); // 显式停止后台任务
               this.controller.close();
            })

            // Pause/Resume Button
            Button() {
               Text(this.isPaused ? '▶' : '⏸')
                 .fontSize(30)
                 .fontColor(Color.White)
            }
            .width(80)
            .height(80)
            .backgroundColor('#F59E0B') // Amber
            .borderRadius(40)
            .margin({ left: 40 })
            .onClick(() => {
               this.togglePause();
            })
          }
          .margin({ bottom: 60 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  MetricItem(label: string, value: string) {
    Column() {
      Text(value)
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      
      Text(label)
        .fontSize(12)
        .fontColor('rgba(255, 255, 255, 0.8)')
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Center)
  }
}
