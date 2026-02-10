/**
 * 健康指数评分工具类
 * 基于多维度指标，计算综合健康评分(0-100)
 *
 * 评分公式：
 * HealthScore = w1·S_exercise + w2·S_consistency + w3·S_mood + w4·S_environment + w5·S_vitals
 *
 * 各维度说明：
 * - S_exercise: 运动充足度（时长 + 卡路里与目标的比值）
 * - S_consistency: 运动连续性（近7天打卡天数占比）
 * - S_mood: 主观感受（打卡心情均值）
 * - S_environment: 环境适宜度（天气+AQI）
 * - S_vitals: 生命体征模拟（心率+睡眠+步数）
 */

/**
 * 健康维度评分结果
 */
export class DimensionScore {
  name: string = ''
  score: number = 0
  weight: number = 0
  label: string = ''
  icon: string = ''
  description: string = ''

  constructor(name: string, score: number, weight: number, label: string, icon: string, description: string) {
    this.name = name
    this.score = score
    this.weight = weight
    this.label = label
    this.icon = icon
    this.description = description
  }

  get weightedScore(): number {
    return this.score * this.weight
  }
}

/**
 * 健康评分结果
 */
export class HealthScoreResult {
  totalScore: number = 0
  level: string = '未知'
  levelColor: string = '#9CA3AF'
  dimensions: DimensionScore[] = []
  alerts: HealthAlert[] = []
  suggestion: string = ''

  constructor() {}
}

/**
 * 健康预警
 */
export class HealthAlert {
  type: string = 'info'  // 'warning' | 'danger' | 'info'
  icon: string = 'ℹ️'
  message: string = ''
  action: string = ''

  constructor(type: string, icon: string, message: string, action: string) {
    this.type = type
    this.icon = icon
    this.message = message
    this.action = action
  }
}

/**
 * 输入数据结构 - 运动统计
 */
export class ExerciseInput {
  todayDuration: number = 0
  todayCalories: number = 0
  weeklyWorkoutDays: number = 0
  weeklyTotalDuration: number = 0
  weeklyTotalCalories: number = 0
  avgMood: number = 3

  constructor() {}
}

/**
 * 输入数据结构 - 环境数据
 */
export class EnvironmentInput {
  temperature: number = 25
  airQuality: string = '良'
  humidity: number = 60

  constructor() {}
}

/**
 * 输入数据结构 - 生命体征（当前为模拟）
 */
export class VitalsInput {
  heartRateBpm: number = 72
  sleepHours: number = 7.5
  steps: number = 8000

  constructor() {}
}

export class HealthScoreUtil {
  // 权重配置
  private static readonly W_EXERCISE: number = 0.30
  private static readonly W_CONSISTENCY: number = 0.25
  private static readonly W_MOOD: number = 0.15
  private static readonly W_ENVIRONMENT: number = 0.10
  private static readonly W_VITALS: number = 0.20

  // 目标常量
  private static readonly TARGET_DAILY_DURATION: number = 60 // 分钟
  private static readonly TARGET_DAILY_CALORIES: number = 400
  private static readonly TARGET_WEEKLY_DAYS: number = 5
  private static readonly TARGET_STEPS: number = 10000
  private static readonly IDEAL_SLEEP_MIN: number = 7
  private static readonly IDEAL_SLEEP_MAX: number = 9
  private static readonly IDEAL_HR_MIN: number = 60
  private static readonly IDEAL_HR_MAX: number = 100

  /**
   * 计算综合健康评分
   */
  static calculate(
    exercise: ExerciseInput,
    environment: EnvironmentInput,
    vitals: VitalsInput
  ): HealthScoreResult {
    const result = new HealthScoreResult()
    const alerts: HealthAlert[] = []

    // 1. 运动充足度
    const exerciseScore = HealthScoreUtil.calcExerciseScore(exercise)
    result.dimensions.push(new DimensionScore(
      'exercise', exerciseScore, HealthScoreUtil.W_EXERCISE,
      '运动充足', '🏃',
      HealthScoreUtil.getExerciseDesc(exerciseScore, exercise)
    ))
    if (exercise.todayDuration === 0) {
      alerts.push(new HealthAlert('warning', '⚠️', '今日尚未运动，建议安排一次锻炼', '去运动'))
    }

    // 2. 运动连续性
    const consistencyScore = HealthScoreUtil.calcConsistencyScore(exercise)
    result.dimensions.push(new DimensionScore(
      'consistency', consistencyScore, HealthScoreUtil.W_CONSISTENCY,
      '运动规律', '📅',
      HealthScoreUtil.getConsistencyDesc(consistencyScore, exercise)
    ))
    if (exercise.weeklyWorkoutDays < 3) {
      alerts.push(new HealthAlert('warning', '📅', `本周仅运动${exercise.weeklyWorkoutDays}天，建议保持每周至少3天`, '查看计划'))
    }

    // 3. 心情/主观感受
    const moodScore = HealthScoreUtil.calcMoodScore(exercise.avgMood)
    result.dimensions.push(new DimensionScore(
      'mood', moodScore, HealthScoreUtil.W_MOOD,
      '身心状态', '😊',
      HealthScoreUtil.getMoodDesc(moodScore, exercise.avgMood)
    ))
    if (exercise.avgMood < 2.5 && exercise.avgMood > 0) {
      alerts.push(new HealthAlert('info', '💆', '近期心情偏低，建议适当减少运动强度，注意休息', '减量训练'))
    }

    // 4. 环境适宜度
    const envScore = HealthScoreUtil.calcEnvironmentScore(environment)
    result.dimensions.push(new DimensionScore(
      'environment', envScore, HealthScoreUtil.W_ENVIRONMENT,
      '环境适宜', '🌤️',
      HealthScoreUtil.getEnvironmentDesc(envScore, environment)
    ))
    if (envScore < 40) {
      alerts.push(new HealthAlert('warning', '🌫️', '当前环境不太适合户外运动，建议室内锻炼', '室内训练'))
    }

    // 5. 生命体征
    const vitalsScore = HealthScoreUtil.calcVitalsScore(vitals)
    result.dimensions.push(new DimensionScore(
      'vitals', vitalsScore, HealthScoreUtil.W_VITALS,
      '生命体征', '❤️',
      HealthScoreUtil.getVitalsDesc(vitalsScore, vitals)
    ))
    if (vitals.sleepHours < 6) {
      alerts.push(new HealthAlert('danger', '😴', '睡眠严重不足，请优先保证睡眠质量', '早点休息'))
    }
    if (vitals.heartRateBpm > 100) {
      alerts.push(new HealthAlert('danger', '❤️', '静息心率偏高，建议关注心血管健康', '注意休息'))
    }

    // 综合计算
    let total: number = 0
    for (const dim of result.dimensions) {
      total += dim.weightedScore
    }
    result.totalScore = Math.round(Math.min(100, Math.max(0, total)))
    result.alerts = alerts

    // 等级判定
    const levelInfo = HealthScoreUtil.getLevel(result.totalScore)
    result.level = levelInfo.level
    result.levelColor = levelInfo.color
    result.suggestion = HealthScoreUtil.getSuggestion(result)

    return result
  }

  /**
   * 运动充足度评分 (0-100)
   */
  private static calcExerciseScore(input: ExerciseInput): number {
    const durationRatio = Math.min(input.todayDuration / HealthScoreUtil.TARGET_DAILY_DURATION, 1.2)
    const calorieRatio = Math.min(input.todayCalories / HealthScoreUtil.TARGET_DAILY_CALORIES, 1.2)
    // 取均值，超额有少量加分但封顶120% → 归一化到 0-100
    const raw = ((durationRatio + calorieRatio) / 2) * 100
    return Math.round(Math.min(100, raw))
  }

  /**
   * 运动连续性评分 (0-100)
   */
  private static calcConsistencyScore(input: ExerciseInput): number {
    const ratio = input.weeklyWorkoutDays / HealthScoreUtil.TARGET_WEEKLY_DAYS
    // 使用 S 型曲线让评分更合理：0天→0分，3天→60分，5天→100分
    if (input.weeklyWorkoutDays === 0) return 0
    if (input.weeklyWorkoutDays >= HealthScoreUtil.TARGET_WEEKLY_DAYS) return 100
    return Math.round(ratio * 100)
  }

  /**
   * 心情/主观感受评分 (0-100)
   * mood 取值 1-5，3 为中性
   */
  private static calcMoodScore(avgMood: number): number {
    if (avgMood <= 0) return 60 // 无数据时给予中等评分
    return Math.round(Math.min(100, (avgMood / 5) * 100))
  }

  /**
   * 环境适宜度评分 (0-100)
   */
  private static calcEnvironmentScore(env: EnvironmentInput): number {
    let score: number = 100

    // 温度评分：15-25°C 最佳，偏离扣分
    const tempDiff = Math.abs(env.temperature - 20)
    if (tempDiff > 15) {
      score -= 30
    } else if (tempDiff > 10) {
      score -= 20
    } else if (tempDiff > 5) {
      score -= 10
    }

    // AQI 评分
    if (env.airQuality === '优') {
      // 不扣分
    } else if (env.airQuality === '良') {
      score -= 10
    } else if (env.airQuality === '中') {
      score -= 25
    } else if (env.airQuality === '差') {
      score -= 40
    } else if (env.airQuality === '很差') {
      score -= 60
    }

    // 湿度评分：40-70% 最佳
    if (env.humidity < 30 || env.humidity > 85) {
      score -= 15
    } else if (env.humidity < 40 || env.humidity > 70) {
      score -= 5
    }

    return Math.round(Math.max(0, Math.min(100, score)))
  }

  /**
   * 生命体征评分 (0-100)
   */
  private static calcVitalsScore(vitals: VitalsInput): number {
    let score: number = 0

    // 心率评分 (满分 35)
    if (vitals.heartRateBpm >= HealthScoreUtil.IDEAL_HR_MIN && vitals.heartRateBpm <= HealthScoreUtil.IDEAL_HR_MAX) {
      score += 35
    } else if (vitals.heartRateBpm < HealthScoreUtil.IDEAL_HR_MIN) {
      score += Math.max(15, 35 - (HealthScoreUtil.IDEAL_HR_MIN - vitals.heartRateBpm))
    } else {
      score += Math.max(10, 35 - (vitals.heartRateBpm - HealthScoreUtil.IDEAL_HR_MAX))
    }

    // 睡眠评分 (满分 40)
    if (vitals.sleepHours >= HealthScoreUtil.IDEAL_SLEEP_MIN && vitals.sleepHours <= HealthScoreUtil.IDEAL_SLEEP_MAX) {
      score += 40
    } else if (vitals.sleepHours < HealthScoreUtil.IDEAL_SLEEP_MIN) {
      const deficit = HealthScoreUtil.IDEAL_SLEEP_MIN - vitals.sleepHours
      score += Math.max(10, 40 - Math.round(deficit * 10))
    } else {
      const excess = vitals.sleepHours - HealthScoreUtil.IDEAL_SLEEP_MAX
      score += Math.max(20, 40 - Math.round(excess * 5))
    }

    // 步数评分 (满分 25)
    const stepsRatio = Math.min(vitals.steps / HealthScoreUtil.TARGET_STEPS, 1.0)
    score += Math.round(stepsRatio * 25)

    return Math.round(Math.min(100, score))
  }

  /**
   * 评分等级判定
   */
  private static getLevel(score: number): LevelInfo {
    if (score >= 90) return new LevelInfo('优秀', '#22C55E')
    if (score >= 75) return new LevelInfo('良好', '#14B8A6')
    if (score >= 60) return new LevelInfo('一般', '#F59E0B')
    if (score >= 40) return new LevelInfo('较差', '#F97316')
    return new LevelInfo('需改善', '#EF4444')
  }

  /**
   * 生成综合建议
   */
  private static getSuggestion(result: HealthScoreResult): string {
    // 找到最低分维度
    let minDim: DimensionScore = result.dimensions[0]
    for (const dim of result.dimensions) {
      if (dim.score < minDim.score) {
        minDim = dim
      }
    }

    if (result.totalScore >= 90) {
      return '状态非常棒！继续保持，注意劳逸结合。'
    } else if (result.totalScore >= 75) {
      return `整体状态良好，${minDim.label}维度可以再加强一下。`
    } else if (result.totalScore >= 60) {
      return `状态一般，建议重点关注「${minDim.label}」方面的改善。`
    } else {
      return `健康指数偏低，请优先改善「${minDim.label}」，循序渐进提升状态。`
    }
  }

  // ===== 描述文案 =====

  private static getExerciseDesc(score: number, input: ExerciseInput): string {
    if (input.todayDuration === 0) return '今日尚未运动'
    if (score >= 80) return `已运动${input.todayDuration}分钟，表现优秀`
    if (score >= 50) return `已运动${input.todayDuration}分钟，继续加油`
    return `已运动${input.todayDuration}分钟，建议增加时长`
  }

  private static getConsistencyDesc(score: number, input: ExerciseInput): string {
    if (score >= 80) return `本周已运动${input.weeklyWorkoutDays}天，非常规律`
    if (score >= 50) return `本周已运动${input.weeklyWorkoutDays}天，保持节奏`
    return `本周仅运动${input.weeklyWorkoutDays}天，需提高频率`
  }

  private static getMoodDesc(score: number, avgMood: number): string {
    if (avgMood <= 0) return '暂无心情记录'
    if (score >= 80) return '心情状态很好，适合挑战'
    if (score >= 50) return '心情状态还行，正常训练'
    return '心情偏低，注意调整状态'
  }

  private static getEnvironmentDesc(score: number, env: EnvironmentInput): string {
    if (score >= 80) return `${env.temperature}°C，空气${env.airQuality}，适宜运动`
    if (score >= 50) return `${env.temperature}°C，空气${env.airQuality}，注意防护`
    return `环境条件欠佳，建议室内运动`
  }

  private static getVitalsDesc(score: number, vitals: VitalsInput): string {
    if (score >= 80) return `心率${vitals.heartRateBpm}bpm，睡眠${vitals.sleepHours}h，状态优`
    if (score >= 50) return `心率${vitals.heartRateBpm}bpm，睡眠${vitals.sleepHours}h，状态尚可`
    return `心率${vitals.heartRateBpm}bpm，睡眠${vitals.sleepHours}h，需关注`
  }

  /**
   * 生成基于当日数据的模拟生命体征
   * 心率/步数随时间推移自然变化，而非全天固定
   */
  static generateSimulatedVitals(todayDuration: number, todayCalories: number, avgMood: number): VitalsInput {
    const vitals = new VitalsInput()
    const now = new Date()
    const daySeed = now.getDate()
    const hour = now.getHours()
    const minute = now.getMinutes()

    // ===== 心率：基于时间段 + 运动 + 每日波动 =====
    const baseHR = 72
    // 时间段影响：清晨偏低、上午回升、下午偏高、晚上回落
    let timeEffect: number = 0
    if (hour < 7) timeEffect = -5
    else if (hour < 10) timeEffect = -2
    else if (hour < 14) timeEffect = 2
    else if (hour < 18) timeEffect = 5
    else if (hour < 21) timeEffect = 1
    else timeEffect = -3
    // 每10分钟微调（-1 ~ +1）
    const minuteVariation = Math.round(((minute % 10) / 5) - 1)
    // 每日固定偏移（-3 ~ +3）
    const dayVariation = ((daySeed * 7) % 7) - 3
    // 运动者静息心率偏低
    const exerciseEffect = Math.min(todayDuration / 40, 1) * 5
    vitals.heartRateBpm = Math.round(baseHR + timeEffect + minuteVariation + dayVariation - exerciseEffect)
    vitals.heartRateBpm = Math.max(58, Math.min(95, vitals.heartRateBpm))

    // ===== 睡眠：心情 + 运动 + 每日波动 =====
    const baseSleep = 7.0
    const moodBonus = avgMood > 0 ? (avgMood - 3) * 0.3 : 0
    const exerciseSleepBonus = Math.min(todayDuration / 60, 1) * 0.5
    const sleepVariation = ((daySeed % 5) - 2) * 0.3
    vitals.sleepHours = parseFloat((baseSleep + moodBonus + exerciseSleepBonus + sleepVariation).toFixed(1))
    vitals.sleepHours = Math.max(4.0, Math.min(10.0, vitals.sleepHours))

    // ===== 步数：随时间累积（模拟日常行走）+ 运动补充 =====
    const awakeHours = Math.max(0, hour - 6 + minute / 60)
    const walkPerHour = 400 + ((daySeed % 3) * 100) // 400~600步/小时
    const baseSteps = Math.round(awakeHours * walkPerHour)
    const exerciseSteps = Math.round(todayDuration * 120)
    vitals.steps = Math.min(30000, baseSteps + exerciseSteps)

    return vitals
  }
}

/**
 * 等级信息
 */
class LevelInfo {
  level: string = ''
  color: string = ''

  constructor(level: string, color: string) {
    this.level = level
    this.color = color
  }
}
