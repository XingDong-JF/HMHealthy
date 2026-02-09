/**
 * 运动计划数据模型
 */

/**
 * 计划状态枚举
 */
export enum PlanStatus {
  NOT_STARTED = 'not_started',
  IN_PROGRESS = 'in_progress',
  COMPLETED = 'completed',
  PAUSED = 'paused',
  ABANDONED = 'abandoned'
}

/**
 * 计划项目
 */
@Observed
export class PlanItem {
  id: string = ''
  title: string = ''
  time: string = ''
  duration: number = 30 // 分钟
  icon: string = '🏃'
  status: PlanStatus = PlanStatus.NOT_STARTED
  calories: number = 0

  constructor(id: string, title: string, time: string, icon: string, status: PlanStatus) {
    this.id = id
    this.title = title
    this.time = time
    this.icon = icon
    this.status = status
  }

  get statusText(): string {
    switch (this.status) {
      case PlanStatus.COMPLETED:
        return '已完成'
      case PlanStatus.IN_PROGRESS:
        return '进行中'
      case PlanStatus.PAUSED:
        return '已暂停'
      case PlanStatus.ABANDONED:
        return '已放弃'
      default:
        return '待开始'
    }
  }

  get statusColor(): string {
    switch (this.status) {
      case PlanStatus.COMPLETED:
        return '#14B8A6'
      case PlanStatus.IN_PROGRESS:
        return '#F59E0B'
      case PlanStatus.PAUSED:
        return '#6B7280'
      case PlanStatus.ABANDONED:
        return '#EF4444'
      default:
        return '#9CA3AF'
    }
  }
}

/**
 * 运动计划
 */
@Observed
export class PlanData {
  id: string = ''
  title: string = ''
  description: string = ''
  duration: string = '' // 例如：12周
  totalWeeks: number = 12
  currentWeek: number = 1
  progress: number = 0
  nextWorkout: string = ''
  icon: string = '🏃'
  gradientColors: [string, string] = ['#F97316', '#EF4444']
  items: PlanItem[] = []
  difficulty: string = '中级'
  participants: string = '0'
  features: string[] = []
  startDate: Date = new Date()
  status: PlanStatus = PlanStatus.NOT_STARTED

  constructor() {}

  static createCurrentPlan(
    id: string,
    title: string,
    description: string,
    duration: string,
    totalWeeks: number,
    currentWeek: number,
    progress: number,
    nextWorkout: string,
    gradientColors: [string, string]
  ): PlanData {
    const plan = new PlanData()
    plan.id = id
    plan.title = title
    plan.description = description
    plan.duration = duration
    plan.totalWeeks = totalWeeks
    plan.currentWeek = currentWeek
    plan.progress = progress
    plan.nextWorkout = nextWorkout
    plan.gradientColors = gradientColors
    plan.status = PlanStatus.IN_PROGRESS
    return plan
  }

  static createRecommendPlan(
    id: string,
    title: string,
    description: string,
    duration: string,
    difficulty: string,
    participants: string,
    icon: string,
    gradientColors: [string, string],
    features: string[]
  ): PlanData {
    const plan = new PlanData()
    plan.id = id
    plan.title = title
    plan.description = description
    plan.duration = duration
    plan.difficulty = difficulty
    plan.participants = participants
    plan.icon = icon
    plan.gradientColors = gradientColors
    plan.features = features
    plan.status = PlanStatus.NOT_STARTED
    return plan
  }

  // Helper method to convert to plain object if needed, though RdbManager uses ValuesBucket directly
  toValuesBucket(): Record<string, Object> {
     return {
        'id': this.id,
        'title': this.title,
        'description': this.description,
        'totalWeeks': this.totalWeeks,
        'currentWeek': this.currentWeek,
        'startDate': this.startDate.getTime(),
        'status': this.status === PlanStatus.COMPLETED ? 2 : (this.status === PlanStatus.IN_PROGRESS ? 1 : 0),
        'progress': this.progress,
        'gradientColors': JSON.stringify(this.gradientColors)
     }
  }
}

/**
 * 历史计划
 */
@Observed
export class HistoryPlan {
  id: string = ''
  title: string = ''
  duration: string = ''
  status: string = '已完成'
  result: string = ''
  icon: string = ''
  rating: number = 5

  constructor(id: string, title: string, duration: string, status: string, result: string, icon: string, rating: number) {
    this.id = id
    this.title = title
    this.duration = duration
    this.status = status
    this.result = result
    this.icon = icon
    this.rating = rating
  }
}

/**
 * 今日目标数据
 */
@Observed
export class TodayGoalData {
  exerciseMinutes: number = 45
  caloriesBurned: number = 320
  completedItems: number = 2
  totalItems: number = 3
  kilometers: number = 5.2
  avgHeartRate: number = 128
  completionRate: number = 85

  constructor() {}
}

/**
 * 计划打卡记录 (含计划信息)
 */
@Observed
export class PlanRecord {
  id: string = ''
  planId: string = ''
  planTitle: string = ''
  date: Date = new Date()
  duration: number = 0
  calories: number = 0
  mood: number = 3
  
  constructor(id: string, planId: string, planTitle: string, date: Date, duration: number, calories: number, mood: number) {
    this.id = id
    this.planId = planId
    this.planTitle = planTitle
    this.date = date
    this.duration = duration
    this.calories = calories
    this.mood = mood
  }
}