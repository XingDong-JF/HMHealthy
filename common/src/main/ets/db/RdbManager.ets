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

    try {
      this.rdbStore.executeSql(createPostsTable);
      this.rdbStore.executeSql(createCommentsTable);
      
      // 尝试添加新字段 (用于兼容旧版本 DB)
      try {
        this.rdbStore.executeSql('ALTER TABLE posts ADD COLUMN isBookmarked INTEGER');
      } catch (ignore) {
        // 字段可能已存在
      }

      console.info('Table posts and comments created or updated.');
      
      // 设置为分布式表
      this.rdbStore.setDistributedTables(['posts']);
      console.info('Set distributed tables successfully.');
    } catch (e) {
      console.error('ExecuteSql or setDistributedTables failed:', e);
    }
  }

  public getStore(): relationalStore.RdbStore | null {
    return this.rdbStore;
  }
}
