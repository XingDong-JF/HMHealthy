/**
 * 健康数据模型
 */

/**
 * 心率数据
 */
@Observed
export class HeartRateData {
  bpm: number = 72
  status: string = '正常'
  trend: number = 2 // 相比昨天的变化
  lastUpdate: Date = new Date()

  constructor(bpm?: number, status?: string) {
    if (bpm) this.bpm = bpm
    if (status) this.status = status
  }
}

/**
 * 睡眠数据
 */
@Observed
export class SleepData {
  hours: number = 7.5
  quality: string = '良好'
  deepSleepHours: number = 2.5
  lightSleepHours: number = 4.0
  remHours: number = 1.0
  trend: number = 0.5 // 相比昨天的变化

  constructor(hours?: number, quality?: string) {
    if (hours) this.hours = hours
    if (quality) this.quality = quality
  }
}

/**
 * 步数数据
 */
@Observed
export class StepData {
  current: number = 8432
  target: number = 10000
  distance: number = 5.2 // 公里
  calories: number = 320
  trend: number = 1200 // 相比昨天的变化

  constructor(current?: number, target?: number) {
    if (current) this.current = current
    if (target) this.target = target
  }

  get progress(): number {
    return Math.min((this.current / this.target) * 100, 100)
  }

  get remaining(): number {
    return Math.max(this.target - this.current, 0)
  }
}

/**
 * 综合健康数据
 */
@Observed
export class HealthData {
  heartRate: HeartRateData = new HeartRateData()
  sleep: SleepData = new SleepData()
  steps: StepData = new StepData()

  // 今日活动数据
  exerciseMinutes: number = 45
  exerciseTarget: number = 60
  standingHours: number = 9
  standingTarget: number = 10

  constructor() {}

  get exerciseProgress(): number {
    return (this.exerciseMinutes / this.exerciseTarget) * 100
  }

  get standingProgress(): number {
    return (this.standingHours / this.standingTarget) * 100
  }

  get stepsProgress(): number {
    return this.steps.progress
  }
}