/**
 * common 模块导出入口
 */

// 常量导出
export { commonConstants, colorConstants, sizeConstants } from './src/main/ets/constants/CommonConstants';
export { Constants, BreakpointConstants } from './src/main/ets/constants/Constants';

// 断点系统导出
export { BreakpointSystem, BreakpointValue, BreakpointType, breakpointSystem } from './src/main/ets/utils/BreakpointSystem';

// 数据模型导出
export { HealthData, HeartRateData, SleepData, StepData } from './src/main/ets/model/HealthData'
export { PlanData, PlanItem, PlanStatus, HistoryPlan, TodayGoalData } from './src/main/ets/model/PlanData'
export { PlanRepository } from './src/main/ets/db/PlanRepository'
export { UserData, UserStats, Achievement, MembershipInfo, MenuItemModel } from './src/main/ets/model/UserData'
export { PostData, Comment, TrendingTopicModel, RecommendUserModel, HotSearchModel, FollowedUser } from './src/main/ets/model/SocialData'
export { WeatherData, WeatherCondition, AirQualityEnum } from './src/main/ets/model/WeatherData'

// 组件导出
export { BottomNavBar } from './src/main/ets/components/BottomNavBar';
export { SideNavBar } from './src/main/ets/components/SideNavBar';
export { WeatherCard } from './src/main/ets/components/WeatherCard';
export { HealthCard } from './src/main/ets/components/HealthCard';
export { AIAssistantCard } from './src/main/ets/components/AIAssistantCard';
export { PlanCard, RecommendPlanCard } from './src/main/ets/components/PlanCard';
export { PlanExecuteDialog } from './src/main/ets/components/PlanExecuteDialog';
export { PlanDetailDialog } from './src/main/ets/components/PlanDetailDialog';
export { PlanCreateDialog } from './src/main/ets/components/PlanCreateDialog';
export { AiChatDialog } from './src/main/ets/components/AiChatDialog';
export { PostCard } from './src/main/ets/components/PostCard';
export { ReportDialog } from './src/main/ets/components/ReportDialog';
export { PostDetailDialog } from './src/main/ets/components/PostDetailDialog';
export { PostPublishDialog } from './src/main/ets/components/PostPublishDialog';
export { HotTopicDialog } from './src/main/ets/components/HotTopicDialog';
export { ActivityRings } from './src/main/ets/components/ActivityRings';
export { WeeklyReportDialog } from './src/main/ets/components/WeeklyReportDialog';
export { TrainingPage } from './src/main/ets/components/TrainingPage';
export { MyDataDialog, MyGoalsDialog, ExerciseRecordsDialog, MyFollowingDialog, MyFavoritesDialog } from './src/main/ets/components/ProfileDetailDialogs';
export { EditProfileDialog } from './src/main/ets/components/EditProfileDialog';
export { DeviceDialog, NotificationDialog, AchievementDialog, PrivacySettingsDialog, HelpFeedbackDialog, AboutUsDialog } from './src/main/ets/components/StaticDialogs';
export { ThemeDialog, RecentAchievementDialog } from './src/main/ets/components/TabletDialogs';
export { SettingsDialog } from './src/main/ets/components/SettingsDialog';
export { WeatherDetailDialog } from './src/main/ets/components/WeatherDetailDialog';

// 工具类导出
export { PermissionUtil } from './src/main/ets/utils/PermissionUtil';
export { LocationUtil } from './src/main/ets/utils/LocationUtil';
export { DistributedObjectUtil } from './src/main/ets/utils/DistributedObjectUtil';
export { DistributedFileUtil } from './src/main/ets/utils/DistributedFileUtil';
export { SkyUtil } from './src/main/ets/utils/SkyUtil';
export { HttpUtil } from './src/main/ets/utils/HttpUtil';
export { DeepSeekUtil } from './src/main/ets/utils/DeepSeekUtil';

// 数据库导出
export { RdbManager } from './src/main/ets/db/RdbManager';
export { SocialRepository } from './src/main/ets/db/SocialRepository';
export { ChatRepository } from './src/main/ets/db/ChatRepository';
export { UserRepository } from './src/main/ets/db/UserRepository';
export { HealthRepository, HealthDataPackage, DailyHealthSnapshot, HealthTrend } from './src/main/ets/db/HealthRepository';

// 健康评分工具导出
export { HealthScoreUtil, HealthScoreResult, DimensionScore, HealthAlert, ExerciseInput, EnvironmentInput, VitalsInput } from './src/main/ets/utils/HealthScoreUtil';
export { NotificationUtil } from './src/main/ets/utils/NotificationUtil';
