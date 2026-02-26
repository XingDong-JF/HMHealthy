import relationalStore from '@ohos.data.relationalStore';
import { common } from '@kit.AbilityKit';

export class RdbManager {
  private static instance: RdbManager;
  private rdbStore: relationalStore.RdbStore | null = null;
  private static readonly STORE_CONFIG: relationalStore.StoreConfig = {
    name: 'HMHealthy.db',
    securityLevel: relationalStore.SecurityLevel.S1
  };

  private constructor() {}

  public static getInstance(): RdbManager {
    if (!RdbManager.instance) {
      RdbManager.instance = new RdbManager();
    }
    return RdbManager.instance;
  }

  public init(context: common.Context): Promise<void> {
    if (this.rdbStore) {
      return Promise.resolve();
    }
    return new Promise((resolve, reject) => {
      relationalStore.getRdbStore(context, RdbManager.STORE_CONFIG, (err, store) => {
        if (err) {
          console.error(`Failed to get RdbStore. Code:${err.code}, message:${err.message}`);
          reject(err);
          return;
        }
        console.info('Succeeded in getting RdbStore.');
        this.rdbStore = store;
        this.createTables();
        resolve();
      });
    });
  }

  private createTables() {
    if (!this.rdbStore) return;

    // 帖子表
    const createPostsTable = `
      CREATE TABLE IF NOT EXISTS posts (
        id TEXT PRIMARY KEY,
        content TEXT,
        images TEXT,
        time TEXT,
        userId TEXT,
        userName TEXT,
        userAvatar TEXT,
        likes INTEGER,
        comments INTEGER,
        shares INTEGER,
        isLiked INTEGER,
        isBookmarked INTEGER,
        topics TEXT
      )
    `;
    
    // 评论表
    const createCommentsTable = `
      CREATE TABLE IF NOT EXISTS comments (
        id TEXT PRIMARY KEY,
        postId TEXT,
        userId TEXT,
        userName TEXT,
        userAvatar TEXT,
        content TEXT,
        time INTEGER,
        likes INTEGER
      )
    `;

    // 计划表
    const createPlansTable = `
      CREATE TABLE IF NOT EXISTS plans (
        id TEXT PRIMARY KEY,
        title TEXT,
        description TEXT,
        totalWeeks INTEGER,
        currentWeek INTEGER,
        startDate INTEGER,
        status INTEGER,
        progress INTEGER,
        gradientColors TEXT
      )
    `;

    // 计划打卡记录表
    const createPlanRecordsTable = `
      CREATE TABLE IF NOT EXISTS plan_records (
        id TEXT PRIMARY KEY,
        planId TEXT,
        date INTEGER,
        duration INTEGER,
        calories INTEGER,
        status INTEGER,
        mood INTEGER,
        actualDuration INTEGER
      )
    `;

    // 聊天记录表
    const createChatHistoryTable = `
      CREATE TABLE IF NOT EXISTS chat_history (
        id TEXT PRIMARY KEY,
        role TEXT,
        content TEXT,
        type INTEGER,
        timestamp INTEGER,
        planData TEXT
      )
    `;

    // 关注用户表
    const createFollowingTable = `
      CREATE TABLE IF NOT EXISTS following (
        id TEXT PRIMARY KEY,
        name TEXT,
        avatar TEXT,
        bio TEXT
      )
    `;

    // 用户信息表
    const createUserTable = `
      CREATE TABLE IF NOT EXISTS user_profile (
        id TEXT PRIMARY KEY,
        nickname TEXT,
        avatar TEXT,
        bio TEXT,
        phoneNumber TEXT,
        hobbies TEXT
      )
    `;

    // 健康指标快照表（健康指数智能检测）
    const createHealthMetricsTable = `
      CREATE TABLE IF NOT EXISTS health_metrics (
        date TEXT PRIMARY KEY,
        totalScore INTEGER,
        level TEXT,
        exerciseScore INTEGER,
        consistencyScore INTEGER,
        moodScore INTEGER,
        environmentScore INTEGER,
        vitalsScore INTEGER,
        exerciseMinutes INTEGER,
        calories INTEGER,
        heartRate INTEGER,
        sleepHours REAL,
        steps INTEGER,
        timestamp INTEGER
      )
    `;

    try {
      this.rdbStore.executeSql(createPostsTable);
      this.rdbStore.executeSql(createCommentsTable);
      this.rdbStore.executeSql(createPlansTable);
      this.rdbStore.executeSql(createPlanRecordsTable);
      this.rdbStore.executeSql(createChatHistoryTable);
      this.rdbStore.executeSql(createFollowingTable);
      this.rdbStore.executeSql(createUserTable);
      this.rdbStore.executeSql(createHealthMetricsTable);
      
      // 尝试添加新字段 (用于兼容旧版本 DB)
      try {
        this.rdbStore.executeSql('ALTER TABLE posts ADD COLUMN isBookmarked INTEGER');
      } catch (ignore) {
        // 字段可能已存在
      }

      console.info('Tables created or updated.');
      
      // 设置为分布式表（8张表全部注册，支持跨端完整同步）
      this.rdbStore.setDistributedTables([
        'posts', 'comments', 'following',
        'plans', 'plan_records',
        'chat_history',
        'health_metrics',
        'user_profile'
      ]);
      console.info('Set distributed tables successfully (8 tables).');
    } catch (e) {
      console.error('ExecuteSql or setDistributedTables failed:', e);
    }
  }

  public getStore(): relationalStore.RdbStore | null {
    return this.rdbStore;
  }
}
