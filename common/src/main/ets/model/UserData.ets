/**
 * 用户数据模型
 */

/**
 * 成就勋章
 */
@Observed
export class Achievement {
  id: string = ''
  icon: string = ''
  title: string = ''
  description: string = ''
  earnedDate: Date = new Date()

  constructor(id: string, icon: string, title: string, earnedDate?: Date) {
    this.id = id
    this.icon = icon
    this.title = title
    if (earnedDate) this.earnedDate = earnedDate
  }

  get timeAgo(): string {
    const now = new Date()
    const diff = now.getTime() - this.earnedDate.getTime()
    const days = Math.floor(diff / (1000 * 60 * 60 * 24))

    if (days === 0) return '今天'
    if (days === 1) return '昨天'
    if (days < 7) return `${days}天前`
    if (days < 30) return `${Math.floor(days / 7)}周前`
    return `${Math.floor(days / 30)}月前`
  }
}

/**
 * 用户统计数据
 */
@Observed
export class UserStats {
  exerciseDays: number = 128
  totalDuration: number = 3600 // 单位：分钟
  totalKilometers: number = 856
  totalCalories: number = 45200
  totalMedals: number = 15
  followingCount: number = 56
  followersCount: number = 128
  postsCount: number = 32

  constructor() {}

  get formattedCalories(): string {
    if (this.totalCalories >= 10000) {
      return (this.totalCalories / 10000).toFixed(1) + 'w'
    }
    if (this.totalCalories >= 1000) {
      return (this.totalCalories / 1000).toFixed(1) + 'k'
    }
    return this.totalCalories.toString()
  }
}

/**
 * 会员信息
 */
@Observed
export class MembershipInfo {
  isVip: boolean = true
  level: string = '年度VIP'
  remainingDays: number = 265
  features: string[] = ['AI健康分析', '专属计划', '优先客服']

  constructor() {}
}

/**
 * 用户数据
 */
@Observed
export class UserData {
  id: string = 'HM20240001'
  nickname: string = '运动达人小明'
  avatar: string = '🧑‍💻'
  bio: string = '坚持运动，享受健康生活 💪'
  phoneNumber: string = '13800138000'
  hobbies: string[] = ['跑步', '游泳', '健身']
  stats: UserStats = new UserStats()
  membership: MembershipInfo = new MembershipInfo()
  achievements: Achievement[] = []

  constructor() {
    // 初始化一些成就
    this.achievements = [
      new Achievement('1', '🏃', '连续运动7天', new Date(Date.now() - 2 * 24 * 60 * 60 * 1000)),
      new Achievement('2', '🎯', '完成首个5K', new Date(Date.now() - 5 * 24 * 60 * 60 * 1000)),
      new Achievement('3', '💪', '力量等级提升', new Date(Date.now() - 7 * 24 * 60 * 60 * 1000))
    ]
  }
}

/**
 * 菜单项类
 */
@Observed
export class MenuItemModel {
  iconText: string = ''
  labelText: string = ''
  badgeText: string = ''
  routePath: string = ''

  constructor(iconText: string, labelText: string, badgeText?: string, routePath?: string) {
    this.iconText = iconText
    this.labelText = labelText
    if (badgeText) this.badgeText = badgeText
    if (routePath) this.routePath = routePath
  }
}