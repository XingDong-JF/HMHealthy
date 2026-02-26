/**
 * 健康数据仓库
 * 负责：
 * 1. 从 plan_records 聚合运动/心情数据
 * 2. 结合天气数据生成环境输入
 * 3. 调用 HealthScoreUtil 计算评分
 * 4. 持久化健康评分快照到 health_metrics 表
 * 5. 提供趋势查询接口
 */
import { RdbManager } from './RdbManager'
import {
  HealthScoreUtil,
  HealthScoreResult,
  ExerciseInput,
  EnvironmentInput,
  VitalsInput
} from '../utils/HealthScoreUtil'
import relationalStore from '@ohos.data.relationalStore'

/**
 * 每日健康快照
 */
export class DailyHealthSnapshot {
  date: string = ''          // yyyy-MM-dd
  totalScore: number = 0
  level: string = ''
  exerciseScore: number = 0
  consistencyScore: number = 0
  moodScore: number = 0
  environmentScore: number = 0
  vitalsScore: number = 0
  exerciseMinutes: number = 0
  calories: number = 0
  heartRate: number = 72
  sleepHours: number = 7.5
  steps: number = 8000
  timestamp: number = 0

  constructor() {}
}

/**
 * 健康趋势数据
 */
export class HealthTrend {
  snapshots: DailyHealthSnapshot[] = []
  avgScore: number = 0
  scoreTrend: number = 0      // 正数上升，负数下降
  bestDay: string = ''
  worstDay: string = ''

  constructor() {}
}

export class HealthRepository {
  private static readonly TABLE_NAME = 'health_metrics'

  // ===== 观察者模式：数据变更通知 =====
  private static healthListeners: (() => void)[] = []
  private static isHealthListeningToRemote: boolean = false

  /**
   * 注册健康数据变更监听
   * 同时自动订阅 RDB 分布式远端同步事件
   */
  static onDataChange(callback: () => void) {
    HealthRepository.healthListeners.push(callback)

    if (!HealthRepository.isHealthListeningToRemote) {
      const store = RdbManager.getInstance().getStore()
      if (!store) return

      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, () => {
        console.info('HealthRepository: remote data changed, notifying listeners')
        HealthRepository.notifyDataChange()
      })
      HealthRepository.isHealthListeningToRemote = true
    }
  }

  /**
   * 通知所有健康数据监听者
   */
  static notifyDataChange() {
    HealthRepository.healthListeners.forEach(cb => cb())
  }

  // ===== 步数 & 心率 DB 读写（三端共用，分布式同步） =====

  /**
   * 获取今日步数（从 health_metrics 表）
   * 当天无记录时返回基线 3000
   */
  static async getTodaySteps(): Promise<number> {
    const store = RdbManager.getInstance().getStore()
    if (!store) {
      console.warn('[HealthRepo] getTodaySteps: store is null, returning 3000')
      return 3000
    }

    const now = new Date()
    const dateStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
    const predicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
    predicates.equalTo('date', dateStr)
    const resultSet = await store.query(predicates)
    let steps = 3000 // 基线默认值
    if (resultSet.goToFirstRow()) {
      steps = resultSet.getLong(resultSet.getColumnIndex('steps'))
      if (steps <= 0) steps = 3000
    }
    resultSet.close()
    console.info(`[HealthRepo] getTodaySteps: ${steps} (date=${dateStr})`)
    return steps
  }

  /**
   * 获取今日心率（从 health_metrics 表）
   * 当天无记录时返回基线 72
   */
  static async getTodayHeartRate(): Promise<number> {
    const store = RdbManager.getInstance().getStore()
    if (!store) {
      console.warn('[HealthRepo] getTodayHeartRate: store is null, returning 72')
      return 72
    }

    const now = new Date()
    const dateStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
    const predicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
    predicates.equalTo('date', dateStr)
    const resultSet = await store.query(predicates)
    let hr = 72
    if (resultSet.goToFirstRow()) {
      hr = resultSet.getLong(resultSet.getColumnIndex('heartRate'))
      if (hr <= 0) hr = 72
    }
    resultSet.close()
    console.info(`[HealthRepo] getTodayHeartRate: ${hr} (date=${dateStr})`)
    return hr
  }

  /**
   * 更新今日步数和心率写入 DB（触发分布式同步）
   * 三端均通过此方法统一写入，实现分布式同步
   */
  static async updateTodayStepsAndHeartRate(steps: number, heartRate: number): Promise<void> {
    const store = RdbManager.getInstance().getStore()
    if (!store) {
      console.warn('[HealthRepo] updateTodayStepsAndHeartRate: store is null, skip')
      return
    }

    const now = new Date()
    const dateStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
    console.info(`[HealthRepo] updateTodayStepsAndHeartRate: steps=${steps}, HR=${heartRate}, date=${dateStr}`)

    const checkPredicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
    checkPredicates.equalTo('date', dateStr)
    const checkResult = await store.query(checkPredicates)
    const exists = checkResult.rowCount > 0
    checkResult.close()

    if (exists) {
      const updatePredicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
      updatePredicates.equalTo('date', dateStr)
      const valueBucket: relationalStore.ValuesBucket = {
        steps: steps,
        heartRate: heartRate,
        timestamp: Date.now()
      }
      await store.update(valueBucket, updatePredicates)
    } else {
      // 首次写入：创建当天记录（其余字段由后续 refreshAndSaveSnapshot 补全）
      const valueBucket: relationalStore.ValuesBucket = {
        date: dateStr,
        totalScore: 0,
        level: '未知',
        exerciseScore: 0,
        consistencyScore: 0,
        moodScore: 0,
        environmentScore: 0,
        vitalsScore: 0,
        exerciseMinutes: 0,
        calories: 0,
        heartRate: heartRate,
        sleepHours: 7.0,
        steps: steps,
        timestamp: Date.now()
      }
      await store.insert(HealthRepository.TABLE_NAME, valueBucket)
    }
    console.info(`[HealthRepo] updateTodayStepsAndHeartRate: DB write done`)
    HealthRepository.notifyDataChange()
  }

  /**
   * 完成运动后追加步数（读取当前值 + 增量 → 写回 DB）
   * @param extraSteps 运动产生的额外步数
   */
  static async addExerciseSteps(extraSteps: number): Promise<void> {
    const current = await HealthRepository.getTodaySteps()
    const newSteps = Math.min(current + extraSteps, 30000)
    const hr = await HealthRepository.getTodayHeartRate()
    await HealthRepository.updateTodayStepsAndHeartRate(newSteps, hr)
  }

  /**
   * 刷新并保存今日健康快照（便捷方法）
   * 步数和心率从 DB 读取（而非重新生成），确保分布式同步一致性
   */
  static async refreshAndSaveSnapshot(
    weatherTemp: number = 25,
    weatherAqi: string = '良',
    humidity: number = 60
  ): Promise<void> {
    const exercise = await HealthRepository.getTodayExerciseInput()
    const environment = new EnvironmentInput()
    environment.temperature = weatherTemp
    environment.airQuality = weatherAqi
    environment.humidity = humidity

    const vitals = HealthScoreUtil.generateSimulatedVitals(
      exercise.todayDuration, exercise.todayCalories, exercise.avgMood
    )
    // 用 DB 中的真实步数和心率覆盖生成值
    vitals.steps = await HealthRepository.getTodaySteps()
    vitals.heartRateBpm = await HealthRepository.getTodayHeartRate()

    const scoreResult = HealthScoreUtil.calculate(exercise, environment, vitals)
    await HealthRepository.saveDailySnapshot(scoreResult, exercise, vitals)
    HealthRepository.notifyDataChange()
  }

  /**
   * 从 plan_records 聚合今日运动数据
   */
  static async getTodayExerciseInput(): Promise<ExerciseInput> {
    const store = RdbManager.getInstance().getStore()
    const input = new ExerciseInput()
    if (!store) return input

    const todayStart = new Date().setHours(0, 0, 0, 0)

    // --- 今日数据 ---
    const todayPredicates = new relationalStore.RdbPredicates('plan_records')
    todayPredicates.greaterThanOrEqualTo('date', todayStart)

    const todayResult = await store.query(todayPredicates)
    let todayDuration: number = 0
    let todayCalories: number = 0
    let moodSum: number = 0
    let moodCount: number = 0

    while (todayResult.goToNextRow()) {
      todayDuration += todayResult.getLong(todayResult.getColumnIndex('duration'))
      todayCalories += todayResult.getLong(todayResult.getColumnIndex('calories'))
      const mood = todayResult.getLong(todayResult.getColumnIndex('mood'))
      if (mood > 0) {
        moodSum += mood
        moodCount++
      }
    }
    todayResult.close()

    input.todayDuration = todayDuration
    input.todayCalories = todayCalories

    // --- 本周数据 ---
    const oneWeekAgo = Date.now() - 7 * 24 * 3600 * 1000
    const weekPredicates = new relationalStore.RdbPredicates('plan_records')
    weekPredicates.greaterThanOrEqualTo('date', oneWeekAgo)

    const weekResult = await store.query(weekPredicates)
    const workoutDays = new Set<string>()
    let weekDuration: number = 0
    let weekCalories: number = 0
    let weekMoodSum: number = 0
    let weekMoodCount: number = 0

    while (weekResult.goToNextRow()) {
      const dateVal = weekResult.getLong(weekResult.getColumnIndex('date'))
      const dayStr = new Date(dateVal).toDateString()
      workoutDays.add(dayStr)

      weekDuration += weekResult.getLong(weekResult.getColumnIndex('duration'))
      weekCalories += weekResult.getLong(weekResult.getColumnIndex('calories'))
      const mood = weekResult.getLong(weekResult.getColumnIndex('mood'))
      if (mood > 0) {
        weekMoodSum += mood
        weekMoodCount++
      }
    }
    weekResult.close()

    input.weeklyWorkoutDays = workoutDays.size
    input.weeklyTotalDuration = weekDuration
    input.weeklyTotalCalories = weekCalories

    // 心情取今日优先，否则取本周均值
    if (moodCount > 0) {
      input.avgMood = parseFloat((moodSum / moodCount).toFixed(1))
    } else if (weekMoodCount > 0) {
      input.avgMood = parseFloat((weekMoodSum / weekMoodCount).toFixed(1))
    } else {
      input.avgMood = 0 // 无数据
    }

    return input
  }

  /**
   * 计算当前健康评分
   * @param weatherTemp 天气温度
   * @param weatherAqi 空气质量文字
   * @param humidity 湿度
   */
  static async calculateCurrentScore(
    weatherTemp: number,
    weatherAqi: string,
    humidity: number
  ): Promise<HealthScoreResult> {
    const exercise = await HealthRepository.getTodayExerciseInput()

    const environment = new EnvironmentInput()
    environment.temperature = weatherTemp
    environment.airQuality = weatherAqi
    environment.humidity = humidity

    const vitals = HealthScoreUtil.generateSimulatedVitals(
      exercise.todayDuration,
      exercise.todayCalories,
      exercise.avgMood
    )
    // 用 DB 步数和心率覆盖
    vitals.steps = await HealthRepository.getTodaySteps()
    vitals.heartRateBpm = await HealthRepository.getTodayHeartRate()

    return HealthScoreUtil.calculate(exercise, environment, vitals)
  }

  /**
   * 获取用于 HealthData 模型刷新的完整数据包
   */
  static async getHealthDataPackage(
    weatherTemp: number,
    weatherAqi: string,
    humidity: number
  ): Promise<HealthDataPackage> {
    const exercise = await HealthRepository.getTodayExerciseInput()

    const environment = new EnvironmentInput()
    environment.temperature = weatherTemp
    environment.airQuality = weatherAqi
    environment.humidity = humidity

    const vitals = HealthScoreUtil.generateSimulatedVitals(
      exercise.todayDuration,
      exercise.todayCalories,
      exercise.avgMood
    )
    // 用 DB 中的分布式同步步数和心率覆盖生成值
    vitals.steps = await HealthRepository.getTodaySteps()
    vitals.heartRateBpm = await HealthRepository.getTodayHeartRate()

    const scoreResult = HealthScoreUtil.calculate(exercise, environment, vitals)

    const pkg = new HealthDataPackage()
    pkg.scoreResult = scoreResult
    pkg.exercise = exercise
    pkg.vitals = vitals
    pkg.environment = environment
    return pkg
  }

  /**
   * 保存今日健康快照
   */
  static async saveDailySnapshot(
    scoreResult: HealthScoreResult,
    exercise: ExerciseInput,
    vitals: VitalsInput
  ): Promise<void> {
    const store = RdbManager.getInstance().getStore()
    if (!store) return

    const now = new Date()
    const dateStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`

    // 先检查今天是否已有记录
    const checkPredicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
    checkPredicates.equalTo('date', dateStr)
    const checkResult = await store.query(checkPredicates)
    const exists = checkResult.rowCount > 0
    checkResult.close()

    // 提取各维度分数
    let exerciseScore: number = 0
    let consistencyScore: number = 0
    let moodScore: number = 0
    let environmentScore: number = 0
    let vitalsScore: number = 0

    for (const dim of scoreResult.dimensions) {
      if (dim.name === 'exercise') exerciseScore = dim.score
      else if (dim.name === 'consistency') consistencyScore = dim.score
      else if (dim.name === 'mood') moodScore = dim.score
      else if (dim.name === 'environment') environmentScore = dim.score
      else if (dim.name === 'vitals') vitalsScore = dim.score
    }

    const valueBucket: relationalStore.ValuesBucket = {
      date: dateStr,
      totalScore: scoreResult.totalScore,
      level: scoreResult.level,
      exerciseScore: exerciseScore,
      consistencyScore: consistencyScore,
      moodScore: moodScore,
      environmentScore: environmentScore,
      vitalsScore: vitalsScore,
      exerciseMinutes: exercise.todayDuration,
      calories: exercise.todayCalories,
      heartRate: vitals.heartRateBpm,
      sleepHours: vitals.sleepHours,
      steps: vitals.steps,
      timestamp: Date.now()
    }

    if (exists) {
      const updatePredicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
      updatePredicates.equalTo('date', dateStr)
      await store.update(valueBucket, updatePredicates)
    } else {
      await store.insert(HealthRepository.TABLE_NAME, valueBucket)
    }
  }

  /**
   * 获取近 N 天的健康趋势
   */
  static async getHealthTrend(days: number): Promise<HealthTrend> {
    const store = RdbManager.getInstance().getStore()
    const trend = new HealthTrend()
    if (!store) return trend

    const cutoff = new Date()
    cutoff.setDate(cutoff.getDate() - days)
    const cutoffStr = `${cutoff.getFullYear()}-${(cutoff.getMonth() + 1).toString().padStart(2, '0')}-${cutoff.getDate().toString().padStart(2, '0')}`

    const predicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
    predicates.greaterThanOrEqualTo('date', cutoffStr)
    predicates.orderByAsc('date')

    const resultSet = await store.query(predicates)
    let totalScore: number = 0
    let maxScore: number = -1
    let minScore: number = 999
    let bestDay: string = ''
    let worstDay: string = ''

    while (resultSet.goToNextRow()) {
      const snapshot = new DailyHealthSnapshot()
      snapshot.date = resultSet.getString(resultSet.getColumnIndex('date'))
      snapshot.totalScore = resultSet.getLong(resultSet.getColumnIndex('totalScore'))
      snapshot.level = resultSet.getString(resultSet.getColumnIndex('level'))
      snapshot.exerciseScore = resultSet.getLong(resultSet.getColumnIndex('exerciseScore'))
      snapshot.consistencyScore = resultSet.getLong(resultSet.getColumnIndex('consistencyScore'))
      snapshot.moodScore = resultSet.getLong(resultSet.getColumnIndex('moodScore'))
      snapshot.environmentScore = resultSet.getLong(resultSet.getColumnIndex('environmentScore'))
      snapshot.vitalsScore = resultSet.getLong(resultSet.getColumnIndex('vitalsScore'))
      snapshot.exerciseMinutes = resultSet.getLong(resultSet.getColumnIndex('exerciseMinutes'))
      snapshot.calories = resultSet.getLong(resultSet.getColumnIndex('calories'))
      snapshot.heartRate = resultSet.getLong(resultSet.getColumnIndex('heartRate'))
      snapshot.sleepHours = resultSet.getDouble(resultSet.getColumnIndex('sleepHours'))
      snapshot.steps = resultSet.getLong(resultSet.getColumnIndex('steps'))
      snapshot.timestamp = resultSet.getLong(resultSet.getColumnIndex('timestamp'))

      trend.snapshots.push(snapshot)
      totalScore += snapshot.totalScore

      if (snapshot.totalScore > maxScore) {
        maxScore = snapshot.totalScore
        bestDay = snapshot.date
      }
      if (snapshot.totalScore < minScore) {
        minScore = snapshot.totalScore
        worstDay = snapshot.date
      }
    }
    resultSet.close()

    const count = trend.snapshots.length
    if (count > 0) {
      trend.avgScore = Math.round(totalScore / count)
      trend.bestDay = bestDay
      trend.worstDay = worstDay

      // 趋势：最近一半与前一半的均分差
      if (count >= 2) {
        const half = Math.floor(count / 2)
        let firstHalf: number = 0
        let secondHalf: number = 0
        for (let i = 0; i < half; i++) {
          firstHalf += trend.snapshots[i].totalScore
        }
        for (let i = half; i < count; i++) {
          secondHalf += trend.snapshots[i].totalScore
        }
        trend.scoreTrend = Math.round((secondHalf / (count - half)) - (firstHalf / half))
      }
    }

    return trend
  }

  /**
   * 获取昨日评分（用于趋势对比）
   */
  static async getYesterdayScore(): Promise<number> {
    const store = RdbManager.getInstance().getStore()
    if (!store) return -1

    const yesterday = new Date()
    yesterday.setDate(yesterday.getDate() - 1)
    const dateStr = `${yesterday.getFullYear()}-${(yesterday.getMonth() + 1).toString().padStart(2, '0')}-${yesterday.getDate().toString().padStart(2, '0')}`

    const predicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
    predicates.equalTo('date', dateStr)

    const resultSet = await store.query(predicates)
    let score: number = -1
    if (resultSet.goToFirstRow()) {
      score = resultSet.getLong(resultSet.getColumnIndex('totalScore'))
    }
    resultSet.close()
    return score
  }

  /**
   * 获取昨日生命体征快照（用于趋势对比）
   * 返回 [heartRate, sleepHours, steps]，无数据返回 [-1, -1, -1]
   */
  static async getYesterdayVitals(): Promise<number[]> {
    const store = RdbManager.getInstance().getStore()
    if (!store) return [-1, -1, -1]

    const yesterday = new Date()
    yesterday.setDate(yesterday.getDate() - 1)
    const dateStr = `${yesterday.getFullYear()}-${(yesterday.getMonth() + 1).toString().padStart(2, '0')}-${yesterday.getDate().toString().padStart(2, '0')}`

    const predicates = new relationalStore.RdbPredicates(HealthRepository.TABLE_NAME)
    predicates.equalTo('date', dateStr)

    const resultSet = await store.query(predicates)
    let hr: number = -1
    let sleep: number = -1
    let steps: number = -1
    if (resultSet.goToFirstRow()) {
      hr = resultSet.getLong(resultSet.getColumnIndex('heartRate'))
      sleep = resultSet.getDouble(resultSet.getColumnIndex('sleepHours'))
      steps = resultSet.getLong(resultSet.getColumnIndex('steps'))
    }
    resultSet.close()
    return [hr, sleep, steps]
  }

  /**
   * 为 AI 生成健康数据上下文字符串
   */
  static async getHealthContextForAI(): Promise<string> {
    const exercise = await HealthRepository.getTodayExerciseInput()
    const vitals = HealthScoreUtil.generateSimulatedVitals(
      exercise.todayDuration, exercise.todayCalories, exercise.avgMood
    )
    // 用 DB 步数和心率覆盖
    vitals.steps = await HealthRepository.getTodaySteps()
    vitals.heartRateBpm = await HealthRepository.getTodayHeartRate()

    const lines: string[] = [
      `- 今日运动时长: ${exercise.todayDuration}分钟`,
      `- 今日消耗卡路里: ${exercise.todayCalories}kcal`,
      `- 本周运动天数: ${exercise.weeklyWorkoutDays}天`,
      `- 本周累计时长: ${exercise.weeklyTotalDuration}分钟`,
      `- 本周累计卡路里: ${exercise.weeklyTotalCalories}kcal`,
      `- 近期平均心情: ${exercise.avgMood > 0 ? exercise.avgMood + '/5' : '暂无记录'}`,
      `- 心率: ${vitals.heartRateBpm} bpm`,
      `- 睡眠: ${vitals.sleepHours} 小时`,
      `- 步数: ${vitals.steps} 步`
    ]

    // 尝试获取趋势
    const trend = await HealthRepository.getHealthTrend(7)
    if (trend.snapshots.length > 0) {
      lines.push(`- 近7天平均健康评分: ${trend.avgScore}`)
      lines.push(`- 评分趋势: ${trend.scoreTrend > 0 ? '上升' + trend.scoreTrend + '分' : trend.scoreTrend < 0 ? '下降' + Math.abs(trend.scoreTrend) + '分' : '持平'}`)
    }

    return lines.join('\n')
  }
}

/**
 * 健康数据包（一次性获取 UI 所需的全部数据）
 */
export class HealthDataPackage {
  scoreResult: HealthScoreResult = new HealthScoreResult()
  exercise: ExerciseInput = new ExerciseInput()
  vitals: VitalsInput = new VitalsInput()
  environment: EnvironmentInput = new EnvironmentInput()

  constructor() {}
}
