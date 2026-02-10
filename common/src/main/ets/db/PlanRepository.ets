import { RdbManager } from './RdbManager';
import { PlanData, PlanStatus, TodayGoalData, PlanItem, PlanRecord } from '../model/PlanData';
import { HealthScoreUtil } from '../utils/HealthScoreUtil';
import relationalStore from '@ohos.data.relationalStore';

export class PlanRepository {
  private static readonly TABLE_PLANS = 'plans';
  private static readonly TABLE_PLAN_RECORDS = 'plan_records';

  /**
   * 根据标题获取对应图标
   */
  public static getIconForTitle(title: string): string {
    if (title.includes('跑')) return '🏃';
    if (title.includes('骑') || title.includes('车')) return '🚴';
    if (title.includes('泳') || title.includes('水')) return '🏊';
    if (title.includes('瑜伽') || title.includes('冥想') || title.includes('静')) return '🧘';
    if (title.includes('力') || title.includes('肌') || title.includes('举') || title.includes('铁')) return '💪';
    if (title.includes('走') || title.includes('步') || title.includes('散')) return '🚶';
    if (title.includes('球')) return '🏀';
    if (title.includes('操') || title.includes('舞')) return '🤸';
    if (title.includes('拳') || title.includes('击')) return '🥊';
    
    // 随机回退：根据标题哈希值选择，确保同一标题图标固定
    const icons = ['🏃', '🚴', '🏊', '🧘', '💪', '🚶', '🤸', '🏋️', '⛹️', '🤺', '🧗', '🚣'];
    let sum = 0;
    for (let i = 0; i < title.length; i++) {
      sum += title.charCodeAt(i);
    }
    return icons[sum % icons.length];
  }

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

      // Add "Today's Plans" mock data as initial active plans
      const morningRun = new PlanData();
      morningRun.title = '晨跑 5公里';
      morningRun.description = '06:30 - 07:00';
      morningRun.totalWeeks = 1;
      morningRun.icon = '🏃';
      morningRun.gradientColors = ['#14B8A6', '#10B981'];
      await PlanRepository.joinPlan(morningRun, PlanStatus.IN_PROGRESS);

      const strength = new PlanData();
      strength.title = '力量训练';
      strength.description = '18:00 - 19:00';
      strength.totalWeeks = 4;
      strength.icon = '💪';
      strength.gradientColors = ['#F59E0B', '#FBBF24'];
      await PlanRepository.joinPlan(strength, PlanStatus.IN_PROGRESS);

      const yoga = new PlanData();
      yoga.title = '瑜伽放松';
      yoga.description = '21:00 - 21:30';
      yoga.totalWeeks = 2;
      yoga.icon = '🧘';
      yoga.gradientColors = ['#A855F7', '#EC4899'];
      await PlanRepository.joinPlan(yoga, PlanStatus.IN_PROGRESS);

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

  static async getCompletedPlans(): Promise<PlanData[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
    predicates.equalTo('status', PlanStatus.COMPLETED);
    predicates.orderByDesc('id'); // Assuming newer plans have higher IDs or use a date field if available

    const resultSet = await store.query(predicates);
    const plans: PlanData[] = [];

    while (resultSet.goToNextRow()) {
      const plan = new PlanData();
      plan.id = resultSet.getString(resultSet.getColumnIndex('id'));
      plan.title = resultSet.getString(resultSet.getColumnIndex('title'));
      plan.description = resultSet.getString(resultSet.getColumnIndex('description'));
      plan.totalWeeks = resultSet.getLong(resultSet.getColumnIndex('totalWeeks'));
      plan.icon = resultSet.getString(resultSet.getColumnIndex('icon'));
      plan.status = PlanStatus.COMPLETED;
      // Note: Gradient colors and other complex fields might need JSON parsing if stored, 
      // but for list display, title/icon/desc/weeks are usually enough.
      // If we stored gradientColors as string, we'd parse it here.
      
      plans.push(plan);
    }
    resultSet.close();
    return plans;
  }

  static async getActivePlanCount(): Promise<number> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return 0;

    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
    predicates.equalTo('status', PlanStatus.IN_PROGRESS);
    
    const resultSet = await store.query(predicates);
    const count = resultSet.rowCount;
    resultSet.close();
    return count;
  }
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

      // 动态获取图标
      plan.icon = PlanRepository.getIconForTitle(plan.title);

      // 简单模拟 duration 字符串
      plan.duration = `${plan.totalWeeks}周`;
      
      // 检查今日是否已打卡
      const todayStart = new Date().setHours(0,0,0,0);
      const recordPredicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLAN_RECORDS);
      recordPredicates.equalTo('planId', plan.id);
      recordPredicates.greaterThanOrEqualTo('date', todayStart);
      const recordSet = await store.query(recordPredicates);
      const isTodayDone = recordSet.rowCount > 0;
      recordSet.close();

      plan.nextWorkout = isTodayDone ? '今日训练已完成' : '今日训练待完成'; 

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
    PlanRepository.notifyDataChange();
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
    PlanRepository.notifyDataChange();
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
    PlanRepository.notifyDataChange();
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
      
      plan.icon = PlanRepository.getIconForTitle(plan.title);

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

    // 获取所有进行中的计划作为总目标数
    const activePlans = await PlanRepository.getUserPlans(PlanStatus.IN_PROGRESS);
    const totalGoalItems = activePlans.length > 0 ? activePlans.length : 3; // 至少显示3个作为默认

    stats.exerciseMinutes = totalDuration;
    stats.caloriesBurned = totalCalories;
    stats.completedItems = completedCount;
    stats.totalItems = totalGoalItems;
    stats.kilometers = parseFloat((totalDuration * 0.15).toFixed(1)); // 估算公里数
    // 心率基于运动时长动态估算（而非硬编码）
    const simVitals = HealthScoreUtil.generateSimulatedVitals(totalDuration, totalCalories, 3)
    stats.avgHeartRate = completedCount > 0 ? simVitals.heartRateBpm : 0;
    stats.completionRate = Math.min(100, Math.round((completedCount / totalGoalItems) * 100));

    return stats;
  }
  
  private static listeners: (() => void)[] = [];
  private static isListeningToRemote: boolean = false;

  static onDataChange(callback: () => void) {
    PlanRepository.listeners.push(callback);

    if (!PlanRepository.isListeningToRemote) {
      const store = RdbManager.getInstance().getStore();
      if (!store) return;
      
      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, (devices) => {
        console.info(`Plan data changed from devices: ${devices}`);
        PlanRepository.notifyDataChange();
      });
      PlanRepository.isListeningToRemote = true;
    }
  }

  static notifyDataChange() {
    PlanRepository.listeners.forEach(callback => callback());
  }

  /**
   * 获取今日计划（未完成）
   */
  static async getTodayPlans(): Promise<PlanItem[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    // 1. 获取所有进行中的计划
    const activePlans = await PlanRepository.getUserPlans(PlanStatus.IN_PROGRESS);
    const todayPlans: PlanItem[] = [];
    const todayStart = new Date().setHours(0,0,0,0);

    for (const plan of activePlans) {
        // 2. 检查今日是否已打卡
        const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLAN_RECORDS);
        predicates.equalTo('planId', plan.id);
        predicates.greaterThanOrEqualTo('date', todayStart);
        
        const resultSet = await store.query(predicates);
        const hasClockedIn = resultSet.rowCount > 0;
        resultSet.close();

        // 添加到今日待办 (包括已完成，方便展示)
        todayPlans.push(new PlanItem(
            plan.id, 
            plan.title, 
            hasClockedIn ? '已完成' : '全天可做', 
            plan.icon || PlanRepository.getIconForTitle(plan.title), 
            hasClockedIn ? PlanStatus.COMPLETED : PlanStatus.NOT_STARTED
        ));
    }
    return todayPlans;
  }

  /**
   * 获取所有打卡记录
   */
  static async getPlanRecords(): Promise<PlanRecord[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    // 1. 获取所有计划标题映射
    const planPredicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLANS);
    const planResultSet = await store.query(planPredicates);
    const planMap = new Map<string, string>();
    while(planResultSet.goToNextRow()) {
        const id = planResultSet.getString(planResultSet.getColumnIndex('id'));
        const title = planResultSet.getString(planResultSet.getColumnIndex('title'));
        planMap.set(id, title);
    }
    planResultSet.close();

    // 2. 获取记录
    const predicates = new relationalStore.RdbPredicates(PlanRepository.TABLE_PLAN_RECORDS);
    predicates.orderByDesc('date');
    
    const resultSet = await store.query(predicates);
    const records: PlanRecord[] = [];
    
    while (resultSet.goToNextRow()) {
      const id = resultSet.getString(resultSet.getColumnIndex('id'));
      const planId = resultSet.getString(resultSet.getColumnIndex('planId'));
      const date = new Date(resultSet.getLong(resultSet.getColumnIndex('date')));
      const duration = resultSet.getLong(resultSet.getColumnIndex('duration'));
      const calories = resultSet.getLong(resultSet.getColumnIndex('calories'));
      const mood = resultSet.getLong(resultSet.getColumnIndex('mood'));
      
      const title = planMap.get(planId) || '未知计划';
      
      records.push(new PlanRecord(id, planId, title, date, duration, calories, mood));
    }
    resultSet.close();
    return records;
  }
}