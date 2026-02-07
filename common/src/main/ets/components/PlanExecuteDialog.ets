import { BreakpointType } from '../utils/BreakpointSystem';
import { Constants } from '../constants/Constants';

@CustomDialog
export struct PlanExecuteDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  
  planTitle: string = ''
  nextWorkout: string = ''
  
  @State duration: number = 30
  @State calories: number = 200
  @State mood: number = 3 // 1: 累, 3: 正常, 5: 爽
  
  // Timer States
  @State isTimerRunning: boolean = false
  @State showCountdown: boolean = false
  @State countdownValue: number = 3
  @State timerSeconds: number = 0
  
  @State currentHeartRate: number = 0
  @State currentCalories: number = 0
  
  private timerId: number = -1

  onConfirm: (duration: number, calories: number, mood: number) => void = () => {}

  aboutToDisappear() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
    }
  }

  startTimer() {
    this.showCountdown = true
    this.countdownValue = 3
    this.timerId = setInterval(() => {
      this.countdownValue--
      if (this.countdownValue <= 0) {
        clearInterval(this.timerId)
        this.showCountdown = false
        this.isTimerRunning = true
        this.timerSeconds = 0
        this.currentCalories = 0
        this.currentHeartRate = 110
        
        this.timerId = setInterval(() => {
          this.timerSeconds++
          // 模拟心率波动 (110-150)
          this.currentHeartRate = 110 + Math.floor(Math.random() * 40)
          // 模拟卡路里消耗 (每秒约0.15千卡)
          this.currentCalories = parseFloat((this.timerSeconds * 0.15).toFixed(1))
        }, 1000)
      }
    }, 1000)
  }

  stopTimer() {
    clearInterval(this.timerId)
    this.timerId = -1
    this.isTimerRunning = false
    this.duration = Math.max(1, Math.ceil(this.timerSeconds / 60))
    this.calories = Math.floor(this.currentCalories) // Use actual calculated calories
  }

  formatTime(seconds: number): string {
    const min = Math.floor(seconds / 60)
    const sec = seconds % 60
    return `${min.toString().padStart(2, '0')}:${sec.toString().padStart(2, '0')}`
  }

  build() {
    Column() {
      if (this.isTimerRunning || this.showCountdown) {
        this.TimerView()
      } else {
        this.RecordView()
      }
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .padding({ left: 24, right: 24 })
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
  }

  @Builder
  TimerView() {
    Column() {
      if (this.showCountdown) {
        Text(this.countdownValue.toString())
          .fontSize(80)
          .fontWeight(FontWeight.Bold)
          .fontColor('#14B8A6')
          .animation({ duration: 200 })
          .margin({ top: 60, bottom: 60 })
      } else {
        Text('正在训练')
          .fontSize(16)
          .fontColor('#6B7280')
          .margin({ top: 32 })

        Text(this.formatTime(this.timerSeconds))
          .fontSize(60)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .fontFamily('Monospace')
          .margin({ top: 12, bottom: 24 })

        // 实时数据展示
        Row() {
          // 心率
          Column() {
            Text('❤️')
              .fontSize(24)
              .scale({ x: 1 + (this.currentHeartRate - 100) / 100 * 0.2, y: 1 + (this.currentHeartRate - 100) / 100 * 0.2 })
              .animation({ duration: 300, curve: Curve.EaseInOut })
            
            Text(`${this.currentHeartRate}`)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#EF4444')
              .margin({ top: 4 })
            
            Text('BPM')
              .fontSize(12)
              .fontColor('#9CA3AF')
          }
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)

          Divider().vertical(true).height(40).color('#F3F4F6')

          // 卡路里
          Column() {
            Text('🔥')
              .fontSize(24)
            
            Text(`${this.currentCalories}`)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#F59E0B')
              .margin({ top: 4 })
            
            Text('KCAL')
              .fontSize(12)
              .fontColor('#9CA3AF')
          }
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#F9FAFB')
        .borderRadius(16)
        .margin({ bottom: 32 })

        Button('完成训练')
          .width('100%')
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .backgroundColor('#EF4444')
          .fontColor(Color.White)
          .onClick(() => {
             this.stopTimer()
          })
          .margin({ bottom: 32 })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  RecordView() {
    Column() {
      // 标题
      Text('完成今日训练')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .margin({ top: 24 })

      Text(this.planTitle)
        .fontSize(14)
        .fontColor('#6B7280')
        .margin({ top: 4 })

      // 训练内容卡片
      Column() {
        Text('今日内容')
          .fontSize(12)
          .fontColor('#9CA3AF')
        
        Text(this.nextWorkout)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .margin({ top: 4 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#F9FAFB')
      .borderRadius(Constants.RADIUS_MD)
      .alignItems(HorizontalAlign.Start)
      .margin({ top: 24 })

      // 快速开始按钮
      Button() {
        Row() {
          Text('⏱️')
            .fontSize(20)
            .margin({ right: 8 })
          Text('开始计时训练')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
        }
      }
      .width('100%')
      .height(48)
      .backgroundColor('#3B82F6')
      .margin({ top: 16 })
      .onClick(() => {
        this.startTimer()
      })

      // 数据输入
      Column() {
        // 时长
        Row() {
          Text('时长 (分钟)')
            .fontSize(14)
            .fontColor('#374151')
          
          Blank()
          
          Counter() {
            Text(this.duration.toString())
              .fontSize(16)
          }
          .onInc(() => {
            this.duration += 5
          })
          .onDec(() => {
            if (this.duration > 5) this.duration -= 5
          })
        }
        .width('100%')
        .margin({ top: 16 })

        // 卡路里
        Row() {
          Text('消耗 (千卡)')
            .fontSize(14)
            .fontColor('#374151')
          
          Blank()
          
          Counter() {
            Text(this.calories.toString())
              .fontSize(16)
          }
          .onInc(() => {
            this.calories += 10
          })
          .onDec(() => {
            if (this.calories > 10) this.calories -= 10
          })
        }
        .width('100%')
        .margin({ top: 16 })
      }
      .width('100%')

      // 心情选择
      Column() {
        Text('训练感受')
          .fontSize(14)
          .fontColor('#374151')
          .width('100%')
          .margin({ top: 24, bottom: 12 })
        
        Row() {
          this.MoodItem('🥵', '累瘫', 1)
          this.MoodItem('😐', '还好', 3)
          this.MoodItem('🤩', '超爽', 5)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }

      // 按钮
      Row() {
        Button('取消')
          .backgroundColor('#F3F4F6')
          .fontColor('#4B5563')
          .layoutWeight(1)
          .margin({ right: 12 })
          .onClick(() => {
            this.controller.close()
          })

        Button('完成打卡')
          .backgroundColor('#14B8A6')
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => {
            this.onConfirm(this.duration, this.calories, this.mood)
            this.controller.close()
          })
      }
      .width('100%')
      .margin({ top: 32, bottom: 24 })
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '100%')
    .padding({ left: 24, right: 24 })
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
  }

  @Builder
  MoodItem(emoji: string, text: string, value: number) {
    Column() {
      Text(emoji)
        .fontSize(32)
        .scale({ x: this.mood === value ? 1.2 : 1, y: this.mood === value ? 1.2 : 1 })
        .animation({ duration: 200 })
      
      Text(text)
        .fontSize(12)
        .fontColor(this.mood === value ? '#14B8A6' : '#9CA3AF')
        .margin({ top: 4 })
    }
    .onClick(() => {
      this.mood = value
    })
    .padding(8)
    .borderRadius(8)
    .backgroundColor(this.mood === value ? '#F0FDFA' : Color.Transparent)
  }
}