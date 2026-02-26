
import {
  PlanRepository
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
  @State metricValue: number = 0.0; // 动态指标 (距离/次数等)
  @State metricLabel: string = '公里'; // 动态指标标签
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
      
      // 卡路里计算公式: (METs * 3.5 * weight / 200) * minutes
      // 简化版: 每分钟 7-12 kcal
      if (this.duration % 5 === 0) { // 每5秒更新一次
         this.calories += parseFloat((Math.random() * 0.8 + 0.5).toFixed(1)); 
      }
      
      // 动态指标更新
      if (this.metricLabel === '公里') {
         // 配速 5'00" - 6'00" -> 每秒约 2.7 - 3.3 米
         this.metricValue += 0.003; 
      } else if (this.metricLabel === '燃脂值') {
         this.metricValue += 1.5;
      } else {
         this.metricValue += 0.5; // 心流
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
      await PlanRepository.clockIn(this.planId, durationMinutes, this.calories, 4);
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
               Text(`${this.calories}`)
                 .fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White)
            }
            Text('Kcal').fontSize(10).fontColor('#6B7280')
          }
          
          Divider().vertical(true).height(20).color('#333').margin({ left: 12, right: 12 })

          // 右侧：动态指标
          Column() {
            Text(`${this.metricValue.toFixed(2)}`)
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
