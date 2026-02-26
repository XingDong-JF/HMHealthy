
import {
  PlanRepository,
  HealthRepository
} from '@ohos/common';
import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';

@Entry
@Component
struct Training {
  @State planId: string = '';
  @State planTitle: string = '';
  @State themeColor: string = '#10B981';
  
  @State isRunning: boolean = false;
  @State duration: number = 0; // 秒
  @State calories: number = 0;
  @State metricLabel: string = '公里'; // 动态指标标签
  // 使用整数累加避免浮点精度丢失
  @State metricRaw: number = 0; // 累加原始值（米 / 燃脂整数 / 心流整数）
  @State holdProgress: number = 0; 
  
  timer: number = 0;
  holdTimer: number = 0;

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    if (params) {
      this.planId = params['planId'];
      this.planTitle = params['planTitle'];
      if (params['themeColor']) this.themeColor = params['themeColor'];
      
      // 根据计划类型设置指标单位
      if (this.planTitle.includes('瑜伽') || this.planTitle.includes('冥想')) {
        this.metricLabel = '心流';
      } else if (this.planTitle.includes('燃脂') || this.planTitle.includes('HIIT')) {
        this.metricLabel = '燃脂值';
      } else {
        this.metricLabel = '公里';
      }
    }
  }

  aboutToDisappear() {
    this.stopTimer();
  }

  toggleTimer() {
    if (this.isRunning) {
      this.pauseTraining();
    } else {
      this.startTraining();
    }
  }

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

  stopTimer() {
    this.pauseTraining();
  }

  startHold() {
    // 防止重复触发（repeat: true 会多次调用 onAction）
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

  @State isFinished: boolean = false;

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
      
      // 延迟返回，确保 Toast 显示
      setTimeout(() => {
        router.back();
      }, 1000);
    } catch (e) {
      console.error('Training finish failed:', e);
      this.isFinished = false; // 允许重试
    }
  }

  formatMetric(): string {
    if (this.metricLabel === '公里') {
      return (this.metricRaw / 1000).toFixed(2); // 米转公里，保留2位
    } else if (this.metricLabel === '燃脂值') {
      return (this.metricRaw / 100).toFixed(2); // 保留2位小数
    } else {
      return (this.metricRaw / 100).toFixed(2); // 心流保留2位小数
    }
  }

  formatTime(seconds: number): string {
    const m = Math.floor(seconds / 60);
    const s = seconds % 60;
    return `${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
  }

  build() {
    Stack() {
      // 全黑背景 (更省电，更专业)
      Rect().width('100%').height('100%').fill(Color.Black)

      // 结束进度圆环 (长按时显示在结束按钮周围)
      if (this.holdProgress > 0) {
        // 全屏遮罩提示
        Rect().width('100%').height('100%').fill('rgba(0,0,0,0.7)')
      }

      Column() {
        // 顶部：计划标题 & 状态 (缩小间距)
        Text(this.planTitle)
          .fontSize(14)
          .fontColor('#9CA3AF')
          .margin({ top: 10, bottom: 2 })
        
        // 巨型计时器 (缩小字体适配屏幕)
        Text(this.formatTime(this.duration))
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isRunning ? this.themeColor : '#6B7280')
          .fontFamily('HarmonyOS Sans Condensed')
          .margin({ bottom: 8 })
        
        // 中间：核心指标 (更紧凑布局)
        Row() {
          // 左侧：卡路里
          Column() {
            Row() {
               Text('🔥').fontSize(12).margin({ right: 2 })
               Text(`${this.calories.toFixed(2)}`)
                 .fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White)
            }
            Text('Kcal').fontSize(10).fontColor('#6B7280')
          }
          
          Divider().vertical(true).height(20).color('#333').margin({ left: 12, right: 12 })

          // 右侧：动态指标
          Column() {
            Text(this.formatMetric())
              .fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White)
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
          .width(48)
          .height(48)
          .backgroundColor(this.isRunning ? '#F59E0B' : '#10B981')
          .onClick(() => {
            this.toggleTimer();
          })
          .margin({ right: 16 })

          // 结束按钮 (固定尺寸防止跳动)
          Stack() {
            // 进度圆环始终渲染，通过 opacity 控制显隐，避免布局抖动
            Progress({ value: this.holdProgress, total: 100, type: ProgressType.Ring })
              .width(56)
              .height(56)
              .color('#EF4444')
              .style({ strokeWidth: 4 })
              .opacity(this.holdProgress > 0 ? 1 : 0)
            
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Rect().width(14).height(14).fill(Color.White).radius(2)
            }
            .width(48)
            .height(48)
            .backgroundColor('#EF4444')
            .gesture(
              LongPressGesture({ repeat: true, duration: 300 })
                .onAction(() => {
                  this.startHold();
                })
                .onActionEnd(() => {
                  this.endHold();
                })
                .onActionCancel(() => {
                  this.endHold();
                })
            )
          }
          .width(56)
          .height(56)
        }
        .alignItems(VerticalAlign.Center)
        
        // 操作提示
        Text(this.isRunning ? '点击暂停' : '点击开始 | 长按结束')
          .fontSize(10)
          .fontColor('rgba(255,255,255,0.3)')
          .margin({ top: 8 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Start)
    }
  }
}
