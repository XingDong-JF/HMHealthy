import { RdbManager } from './RdbManager';
import { PlanData, PlanStatus, TodayGoalData, PlanItem } from '../model/PlanData';
import relationalStore from '@ohos.data.relationalStore';

export class PlanRepository {
  private static readonly TABLE_PLANS = 'plans';
  private static readonly TABLE_PLAN_RECORDS = 'plan_records';

  /**
   * 初始化数据
   */
  static async initData(): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    // 检查是否有数据，无数据则预置一个默认计划，方便演示
    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
    const resultSet = await store.query(predicates);
    const count = resultSet.rowCount;
    resultSet.close();

    if (count === 0) {
      console.info('No plans found, initializing default plan...');
      const defaultPlan = new PlanData();
      defaultPlan.title = '全身燃脂初级计划';
      defaultPlan.description = '适合新手的全身燃脂训练，无需器械';
      defaultPlan.totalWeeks = 4;
      defaultPlan.gradientColors = ['#F97316', '#EF4444'];
      
      await PlanRepository.joinPlan(defaultPlan);

      // 预置一些历史计划 (Optimization 2)
      console.info('Initializing history plans...');
      const historyPlan1 = new PlanData();
      historyPlan1.title = '腹肌撕裂者';
      historyPlan1.description = '针对核心肌群的强化训练';
      historyPlan1.totalWeeks = 2;
      historyPlan1.gradientColors = ['#3B82F6', '#6366F1'];
      await PlanRepository.joinPlan(historyPlan1, PlanStatus.COMPLETED);

      const historyPlan2 = new PlanData();
      historyPlan2.title = '晨间瑜伽唤醒';
      historyPlan2.description = '10分钟快速唤醒身体';
      historyPlan2.totalWeeks = 1;
      historyPlan2.gradientColors = ['#A855F7', '#EC4899'];
      await PlanRepository.joinPlan(historyPlan2, PlanStatus.COMPLETED);
    }
  }

  /**
   * 获取用户的计划列表
   * @param status 计划状态
   */
  static async getUserPlans(status: PlanStatus): Promise<PlanData[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
    
    if (status === PlanStatus.IN_PROGRESS) {
      predicates.equalTo('status', 1); // 1: IN_PROGRESS
    } else if (status === PlanStatus.COMPLETED) {
      predicates.equalTo('status', 2); // 2: COMPLETED
    }
    
    predicates.orderByDesc('startDate');

    const resultSet = await store.query(predicates);
    const plans: PlanData[] = [];

    while (resultSet.goToNextRow()) {
      const plan = new PlanData();
      plan.id = resultSet.getString(resultSet.getColumnIndex('id'));
      plan.title = resultSet.getString(resultSet.getColumnIndex('title'));
      plan.description = resultSet.getString(resultSet.getColumnIndex('description'));
      plan.totalWeeks = resultSet.getLong(resultSet.getColumnIndex('totalWeeks'));
      plan.currentWeek = resultSet.getLong(resultSet.getColumnIndex('currentWeek'));
      plan.startDate = new Date(resultSet.getLong(resultSet.getColumnIndex('startDate')));
      plan.progress = resultSet.getLong(resultSet.getColumnIndex('progress'));
      
      const gradientColorsStr = resultSet.getString(resultSet.getColumnIndex('gradientColors'));
      plan.gradientColors = JSON.parse(gradientColorsStr);
      
      const statusVal = resultSet.getLong(resultSet.getColumnIndex('status'));
      plan.status = statusVal === 1 ? PlanStatus.IN_PROGRESS : 
                   statusVal === 2 ? PlanStatus.COMPLETED : PlanStatus.NOT_STARTED;

      // 简单模拟 duration 字符串
      plan.duration = `${plan.totalWeeks}周`;
      // 简单模拟 nextWorkout
      plan.nextWorkout = '今日训练待完成'; 

      plans.push(plan);
    }
    resultSet.close();
    return plans;
  }

  /**
   * 用户加入计划
   * @param plan 计划数据
   * @param status 初始状态 (默认进行中)
   */
  static async joinPlan(plan: PlanData, status: PlanStatus = PlanStatus.IN_PROGRESS): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    // 检查是否已存在同名进行中计划 (可选逻辑)
    
    const valueBucket: relationalStore.ValuesBucket = {
      id: `${Date.now()}_${Math.floor(Math.random() * 1000)}`, // Generate new ID
      title: plan.title,
      description: plan.description,
      totalWeeks: plan.totalWeeks,
      currentWeek: status === PlanStatus.COMPLETED ? plan.totalWeeks : 1,
      startDate: Date.now() - (status === PlanStatus.COMPLETED ? plan.totalWeeks * 7 * 24 * 3600 * 1000 : 0),
      status: status === PlanStatus.IN_PROGRESS ? 1 : 2, 
      progress: status === PlanStatus.COMPLETED ? 100 : 0,
      gradientColors: JSON.stringify(plan.gradientColors)
    };

    await store.insert(PlanRepository.TABLE_PLANS, valueBucket);
  }

  /**
   * 删除计划
   * @param planId 计划ID
   */
  static async deletePlan(planId: string): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
    predicates.equalTo('id', planId);
    await store.delete(predicates);

    // 同时删除相关的打卡记录
    const recordPredicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLAN_RECORDS);
    recordPredicates.equalTo('planId', planId);
    await store.delete(recordPredicates);
  }

  /**
   * 打卡
   * @param planId 计划ID
   * @param duration 运动时长(分钟)
   * @param calories 消耗卡路里
   * @param mood 心情 (1-5)
   */
  static async clockIn(planId: string, duration: number, calories: number, mood: number): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    // 1. 插入记录
    const recordValues: relationalStore.ValuesBucket = {
      id: `${Date.now()}_${Math.floor(Math.random() * 1000)}`,
      planId: planId,
      date: new Date().setHours(0,0,0,0), // 记录当天零点时间戳，方便按天查询
      duration: duration,
      calories: calories,
      status: 1, // COMPLETED
      mood: mood,
      actualDuration: duration
    };
    await store.insert(PlanRepository.TABLE_PLAN_RECORDS, recordValues);

    // 2. 更新计划进度
    const plan = await PlanRepository.getPlanById(planId);
    if (plan) {
      // 简单进度逻辑：每打卡一次增加 5% 进度，满 100% 则完成
      // 实际逻辑应该是根据 总天数 计算
      let newProgress = plan.progress + 5;
      if (newProgress >= 100) {
        newProgress = 100;
        plan.status = PlanStatus.COMPLETED;
      }
      
      const updateValues: relationalStore.ValuesBucket = {
        progress: newProgress,
        status: plan.status === PlanStatus.COMPLETED ? 2 : 1
      };
      
      const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
      predicates.equalTo('id', planId);
      await store.update(updateValues, predicates);
    }
  }

  static async getPlanById(planId: string): Promise<PlanData | null> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return null;

    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
    predicates.equalTo('id', planId);
    
    const resultSet = await store.query(predicates);
    if (resultSet.goToFirstRow()) {
      const plan = new PlanData();
      plan.id = resultSet.getString(resultSet.getColumnIndex('id'));
      plan.title = resultSet.getString(resultSet.getColumnIndex('title'));
      plan.description = resultSet.getString(resultSet.getColumnIndex('description'));
      plan.totalWeeks = resultSet.getLong(resultSet.getColumnIndex('totalWeeks'));
      plan.currentWeek = resultSet.getLong(resultSet.getColumnIndex('currentWeek'));
      plan.startDate = new Date(resultSet.getLong(resultSet.getColumnIndex('startDate')));
      plan.progress = resultSet.getLong(resultSet.getColumnIndex('progress'));
      
      const gradientColorsStr = resultSet.getString(resultSet.getColumnIndex('gradientColors'));
      plan.gradientColors = JSON.parse(gradientColorsStr);
      
      const statusVal = resultSet.getLong(resultSet.getColumnIndex('status'));
      plan.status = statusVal === 1 ? PlanStatus.IN_PROGRESS : 
                   statusVal === 2 ? PlanStatus.COMPLETED : PlanStatus.NOT_STARTED;

      resultSet.close();
      return plan;
    }
    resultSet.close();
    return null;
  }

  /**
   * 获取本周运动统计数据
   */
  static async getWeeklyStats(): Promise<string> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return '暂无数据';

    // 获取本周起始时间 (简单处理：过去7天)
    const oneWeekAgo = Date.now() - 7 * 24 * 3600 * 1000;
    
    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLAN_RECORDS);
    predicates.greaterThanOrEqualTo('date', oneWeekAgo);
    
    const resultSet = await store.query(predicates);
    let totalDuration = 0;
    let totalCalories = 0;
    let days = 0;
    
    while (resultSet.goToNextRow()) {
      totalDuration += resultSet.getDouble(resultSet.getColumnIndex('duration'));
      totalCalories += resultSet.getDouble(resultSet.getColumnIndex('calories'));
      days++;
    }
    resultSet.close();

    return JSON.stringify({
      totalDuration: Math.round(totalDuration),
      totalCalories: Math.round(totalCalories),
      workoutDays: days,
      period: '近7天'
    });
  }

  /**
   * 获取今日统计数据
   */
  static async getTodayStats(): Promise<TodayGoalData> {
    const store = RdbManager.getInstance().getStore();
    const stats = new TodayGoalData();
    if (!store) return stats;

    const todayStart = new Date().setHours(0,0,0,0);
    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLAN_RECORDS);
    predicates.greaterThanOrEqualTo('date', todayStart);

    const resultSet = await store.query(predicates);
    
    let totalDuration = 0;
    let totalCalories = 0;
    let completedCount = 0;

    while (resultSet.goToNextRow()) {
      totalDuration += resultSet.getLong(resultSet.getColumnIndex('duration'));
      totalCalories += resultSet.getLong(resultSet.getColumnIndex('calories'));
      completedCount++;
    }
    resultSet.close();

    stats.exerciseMinutes = totalDuration;
    stats.caloriesBurned = totalCalories;
    stats.completedItems = completedCount;
    stats.totalItems = 3; // 假定每日目标3个
    stats.kilometers = parseFloat((totalDuration * 0.15).toFixed(1)); // 估算公里数
    stats.avgHeartRate = completedCount > 0 ? 135 : 0; // 模拟心率
    stats.completionRate = Math.min(100, Math.round((completedCount / 3) * 100));

    return stats;
  }
  
  static onDataChange(callback: () => void) {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;
    
    store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, (devices) => {
      console.info(`Plan data changed from devices: ${devices}`);
      callback();
    });
  }
}