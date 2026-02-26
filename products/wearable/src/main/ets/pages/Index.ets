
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
  @State steps: number = 0;
  @State calories: number = 0;
  @State heartRate: number = 0;
  
  // 动画状态
  @State waveOffset: number = 0;

  async aboutToAppear() {
    await RdbManager.getInstance().init(getContext(this));
    this.refreshData();
    PlanRepository.onDataChange(() => {
      this.refreshData();
    });

    // 启动波浪动画
    setInterval(() => {
      animateTo({ duration: 2000, curve: Curve.Linear }, () => {
        this.waveOffset = this.waveOffset === 0 ? 20 : 0;
      })
    }, 2000);
  }

  async refreshData() {
    const exerciseInput = await HealthRepository.getTodayExerciseInput();
    this.calories = exerciseInput.todayCalories;
    this.steps = Math.floor(this.calories * 25); 
    this.heartRate = 75;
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
                Text('7.5')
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
