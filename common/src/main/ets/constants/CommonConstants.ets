/**
 * 公共常量定义
 */

/**
 * 常量接口定义
 */
interface CommonConstantsInterface {
  // 断点名称
  breakpointsSmName: string;
  breakpointsMdName: string;
  breakpointsLgName: string;
  breakpointsXlName: string;
  // 断点尺寸
  breakpointsSmSize: number;
  breakpointsMdSize: number;
  breakpointsLgSize: number;
  breakpointsXlSize: number;
  // 初始化值
  breakpointsInitializeName: string;
  breakpointIdInitializeName: string;
}

/**
 * 公共常量
 */
export const commonConstants: CommonConstantsInterface = {
  /**
   * 断点 sm - 小屏（手机竖屏）
   */
  breakpointsSmName: 'sm',

  /**
   * 断点 md - 中屏（手机横屏/折叠屏）
   */
  breakpointsMdName: 'md',

  /**
   * 断点 lg - 大屏（平板）
   */
  breakpointsLgName: 'lg',

  /**
   * 断点 xl - 超大屏
   */
  breakpointsXlName: 'xl',

  /**
   * sm 断点值 0vp
   */
  breakpointsSmSize: 0,

  /**
   * md 断点值 600vp
   */
  breakpointsMdSize: 600,

  /**
   * lg 断点值 840vp
   */
  breakpointsLgSize: 840,

  /**
   * xl 断点值 1320vp
   */
  breakpointsXlSize: 1320,

  /**
   * 初始化断点名称
   */
  breakpointsInitializeName: 'md',

  /**
   * 初始化断点ID
   */
  breakpointIdInitializeName: 'currentBreakpoint'
};

/**
 * 颜色常量
 */
interface ColorConstantsInterface {
  // 品牌色
  primaryColor: string;
  primaryGradientStart: string;
  primaryGradientEnd: string;
  // 功能色
  successColor: string;
  warningColor: string;
  errorColor: string;
  // 健康指数颜色
  heartRateColor: string;
  heartRateColorEnd: string;
  sleepColor: string;
  sleepColorEnd: string;
  stepsColor: string;
  stepsColorEnd: string;
  // 天气颜色
  weatherColorStart: string;
  weatherColorEnd: string;
  // AI助手颜色
  aiColorStart: string;
  aiColorEnd: string;
  // 背景色
  backgroundPrimary: string;
  backgroundSecondary: string;
  backgroundCard: string;
  // 文字颜色
  textPrimary: string;
  textSecondary: string;
  textTertiary: string;
  textWhite: string;
  // 边框颜色
  borderColor: string;
  dividerColor: string;
}

export const colorConstants: ColorConstantsInterface = {
  // 品牌色
  primaryColor: '#667EEA',
  primaryGradientStart: '#667EEA',
  primaryGradientEnd: '#764BA2',
  // 功能色
  successColor: '#22C55E',
  warningColor: '#F59E0B',
  errorColor: '#EF4444',
  // 健康指数颜色
  heartRateColor: '#EF4444',
  heartRateColorEnd: '#DC2626',
  sleepColor: '#8B5CF6',
  sleepColorEnd: '#7C3AED',
  stepsColor: '#10B981',
  stepsColorEnd: '#059669',
  // 天气颜色
  weatherColorStart: '#3B82F6',
  weatherColorEnd: '#1D4ED8',
  // AI助手颜色
  aiColorStart: '#8B5CF6',
  aiColorEnd: '#6D28D9',
  // 背景色
  backgroundPrimary: '#F8FAFC',
  backgroundSecondary: '#F1F5F9',
  backgroundCard: '#FFFFFF',
  // 文字颜色
  textPrimary: '#1E293B',
  textSecondary: '#64748B',
  textTertiary: '#94A3B8',
  textWhite: '#FFFFFF',
  // 边框颜色
  borderColor: '#E2E8F0',
  dividerColor: '#F1F5F9'
};

/**
 * 尺寸常量
 */
interface SizeConstantsInterface {
  // 圆角
  radiusSmall: number;
  radiusMedium: number;
  radiusLarge: number;
  radiusXLarge: number;
  radiusFull: number;
  // 间距
  spacingXs: number;
  spacingSmall: number;
  spacingMedium: number;
  spacingLarge: number;
  spacingXLarge: number;
  // 字体大小
  fontSizeXs: number;
  fontSizeSmall: number;
  fontSizeMedium: number;
  fontSizeLarge: number;
  fontSizeXLarge: number;
  fontSizeXXLarge: number;
  fontSizeHuge: number;
  // 导航栏
  bottomNavHeight: number;
  sideNavWidth: number;
  // 图标大小
  iconSizeSmall: number;
  iconSizeMedium: number;
  iconSizeLarge: number;
}

export const sizeConstants: SizeConstantsInterface = {
  // 圆角
  radiusSmall: 4,
  radiusMedium: 8,
  radiusLarge: 12,
  radiusXLarge: 16,
  radiusFull: 999,
  // 间距
  spacingXs: 4,
  spacingSmall: 8,
  spacingMedium: 12,
  spacingLarge: 16,
  spacingXLarge: 24,
  // 字体大小
  fontSizeXs: 10,
  fontSizeSmall: 12,
  fontSizeMedium: 14,
  fontSizeLarge: 16,
  fontSizeXLarge: 20,
  fontSizeXXLarge: 24,
  fontSizeHuge: 48,
  // 导航栏
  bottomNavHeight: 56,
  sideNavWidth: 256,
  // 图标大小
  iconSizeSmall: 16,
  iconSizeMedium: 24,
  iconSizeLarge: 32
};
