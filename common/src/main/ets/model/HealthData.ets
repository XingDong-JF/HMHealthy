/**
 * 健康数据模型
 * 扩展：增加健康指数评分、趋势、预警等智能检测字段
 */

import {
  HealthScoreResult,
  DimensionScore,
  HealthAlert
} from '../utils/HealthScoreUtil'

/**
 * 心率数据
 */
@Observed
export class HeartRateData {
  bpm: number = 72
  status: string = '正常'
  trend: number = 0 // 相比昨天的变化（由 updateVitals 计算）
  lastUpdate: Date = new Date()

  constructor(bpm?: number, status?: string) {
    if (bpm !== undefined) this.bpm = bpm
    if (status !== undefined) this.status = status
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
  trend: number = 0 // 相比昨天的变化（由 updateVitals 计算）

  constructor(hours?: number, quality?: string) {
    if (hours !== undefined) this.hours = hours
    if (quality !== undefined) this.quality = quality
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
  trend: number = 0 // 相比昨天的变化（由 updateVitals 计算）

  constructor(current?: number, target?: number) {
    if (current !== undefined) this.current = current
    if (target !== undefined) this.target = target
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
 * 扩展：包含智能健康评分与预警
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

  // ===== 健康指数智能检测扩展字段 =====

  /** 综合健康评分 (0-100) */
  healthScore: number = 0
  /** 评分等级文字 */
  healthLevel: string = '未知'
  /** 评分等级颜色 */
  healthLevelColor: string = '#9CA3AF'
  /** 昨日评分（用于趋势显示） */
  yesterdayScore: number = -1
  /** 评分趋势差值（正数上升，负数下降，-1 表示无数据） */
  scoreTrend: number = 0
  /** 各维度评分详情 */
  dimensions: DimensionScore[] = []
  /** 健康预警列表 */
  alerts: HealthAlert[] = []
  /** 综合建议 */
  healthSuggestion: string = ''
  /** 数据是否已加载（区分 Mock 与真实） */
  isRealData: boolean = false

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

  /** 评分趋势箭头文字 */
  get scoreTrendText(): string {
    if (this.yesterdayScore < 0) return '暂无趋势'
    if (this.scoreTrend > 0) return `↑${this.scoreTrend}`
    if (this.scoreTrend < 0) return `↓${Math.abs(this.scoreTrend)}`
    return '→持平'
  }

  /** 评分趋势颜色 */
  get scoreTrendColor(): string {
    if (this.yesterdayScore < 0) return '#9CA3AF'
    if (this.scoreTrend > 0) return '#22C55E'
    if (this.scoreTrend < 0) return '#EF4444'
    return '#F59E0B'
  }

  /**
   * 从 HealthScoreResult 更新字段
   */
  updateFromScoreResult(result: HealthScoreResult, yesterdayScore: number): void {
    this.healthScore = result.totalScore
    this.healthLevel = result.level
    this.healthLevelColor = result.levelColor
    this.yesterdayScore = yesterdayScore
    this.scoreTrend = yesterdayScore >= 0 ? result.totalScore - yesterdayScore : 0
    this.dimensions = result.dimensions
    this.alerts = result.alerts
    this.healthSuggestion = result.suggestion
    this.isRealData = true
  }

  /**
   * 从 VitalsInput 更新生命体征展示
   * @param heartRate 当前心率
   * @param sleepHours 当前睡眠
   * @param steps 当前步数
   * @param yesterdayHR 昨日心率（可选，用于计算趋势）
   * @param yesterdaySleep 昨日睡眠（可选）
   * @param yesterdaySteps 昨日步数（可选）
   */
  updateVitals(heartRate: number, sleepHours: number, steps: number,
    yesterdayHR?: number, yesterdaySleep?: number, yesterdaySteps?: number): void {
    // 心率
    this.heartRate.bpm = heartRate
    this.heartRate.status = heartRate >= 60 && heartRate <= 100 ? '正常' : heartRate > 100 ? '偏高' : '偏低'
    this.heartRate.trend = yesterdayHR !== undefined && yesterdayHR > 0 ? heartRate - yesterdayHR : 0

    // 睡眠
    this.sleep.hours = sleepHours
    if (sleepHours >= 7 && sleepHours <= 9) {
      this.sleep.quality = '良好'
    } else if (sleepHours >= 6) {
      this.sleep.quality = '一般'
    } else {
      this.sleep.quality = '不足'
    }
    this.sleep.trend = yesterdaySleep !== undefined && yesterdaySleep > 0
      ? parseFloat((sleepHours - yesterdaySleep).toFixed(1)) : 0

    // 步数
    this.steps.current = steps
    this.steps.distance = parseFloat((steps * 0.0007).toFixed(1))
    this.steps.calories = Math.round(steps * 0.04)
    this.steps.trend = yesterdaySteps !== undefined && yesterdaySteps > 0
      ? steps - yesterdaySteps : 0
  }

  /**
   * 更新运动数据（从真实打卡记录）
   */
  updateExercise(todayMinutes: number, todayCalories: number): void {
    this.exerciseMinutes = todayMinutes
  }
}