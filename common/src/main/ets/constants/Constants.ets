/**
 * 应用常量定义
 */
export class Constants {
  // 应用名称
  static readonly APP_NAME: string = '鸿蒙运动健康'
  static readonly APP_NAME_EN: string = 'HarmonyOS Health'

  // 版本信息
  static readonly VERSION: string = '2.0.1'

  // 导航项
  static readonly NAV_HOME: string = 'home'
  static readonly NAV_PLAN: string = 'plan'
  static readonly NAV_SOCIAL: string = 'social'
  static readonly NAV_PROFILE: string = 'profile'

  // 颜色常量
  static readonly COLOR_PRIMARY: string = '#14B8A6'
  static readonly COLOR_PRIMARY_DARK: string = '#0D9488'
  static readonly COLOR_SECONDARY: string = '#10B981'
  static readonly COLOR_ACCENT: string = '#8B5CF6'
  static readonly COLOR_WARNING: string = '#F59E0B'
  static readonly COLOR_ERROR: string = '#EF4444'
  static readonly COLOR_SUCCESS: string = '#22C55E'

  // 渐变色
  static readonly GRADIENT_PRIMARY: [string, string] = ['#14B8A6', '#10B981']
  static readonly GRADIENT_HEART: [string, string] = ['#FB7185', '#EF4444']
  static readonly GRADIENT_SLEEP: [string, string] = ['#818CF8', '#8B5CF6']
  static readonly GRADIENT_STEP: [string, string] = ['#34D399', '#14B8A6']
  static readonly GRADIENT_AI: [string, string] = ['#8B5CF6', '#A855F7']

  // 间距
  static readonly SPACE_XS: number = 4
  static readonly SPACE_SM: number = 8
  static readonly SPACE_MD: number = 12
  static readonly SPACE_LG: number = 16
  static readonly SPACE_XL: number = 24
  static readonly SPACE_XXL: number = 32

  // 圆角
  static readonly RADIUS_SM: number = 8
  static readonly RADIUS_MD: number = 12
  static readonly RADIUS_LG: number = 16
  static readonly RADIUS_XL: number = 24
  static readonly RADIUS_FULL: number = 999

  // 字体大小
  static readonly FONT_SIZE_XS: number = 10
  static readonly FONT_SIZE_SM: number = 12
  static readonly FONT_SIZE_MD: number = 14
  static readonly FONT_SIZE_LG: number = 16
  static readonly FONT_SIZE_XL: number = 18
  static readonly FONT_SIZE_XXL: number = 24
  static readonly FONT_SIZE_TITLE: number = 32

  // 动画时长
  static readonly ANIMATION_FAST: number = 150
  static readonly ANIMATION_NORMAL: number = 300
  static readonly ANIMATION_SLOW: number = 500

  // 底部导航高度
  static readonly BOTTOM_NAV_HEIGHT: number = 56

  // 侧边导航宽度
  static readonly SIDE_NAV_WIDTH: number = 240

  // 启动页时长
  static readonly SPLASH_DURATION: number = 2000

  // API 配置
  static readonly API_CAIYUN_BASE_URL: string = 'https://api.caiyunapp.com/'
  static readonly API_CAIYUN_TOKEN: string = 'Q9emjVNcz28xYX2C'

  static readonly API_GAODE_BASE_URL: string = 'https://restapi.amap.com/'
  static readonly API_GAODE_KEY: string = '5ecd80661913da37029b30ce71f5fc97'
}

/**
 * 断点常量 - 用于一多适配
 */
export class BreakpointConstants {
  // 断点值 (vp)
  static readonly BREAKPOINT_SM: number = 320
  static readonly BREAKPOINT_MD: number = 600
  static readonly BREAKPOINT_LG: number = 840

  // 栅格列数
  static readonly GRID_COLUMNS_SM: number = 4
  static readonly GRID_COLUMNS_MD: number = 8
  static readonly GRID_COLUMNS_LG: number = 12

  // 栅格间距
  static readonly GRID_GUTTER_SM: number = 12
  static readonly GRID_GUTTER_MD: number = 16
  static readonly GRID_GUTTER_LG: number = 24

  // 栅格边距
  static readonly GRID_MARGIN_SM: number = 16
  static readonly GRID_MARGIN_MD: number = 24
  static readonly GRID_MARGIN_LG: number = 32
}