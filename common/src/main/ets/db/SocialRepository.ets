import { RdbManager } from './RdbManager';
import { PostData, Comment, FollowedUser } from '../model/SocialData';
import relationalStore from '@ohos.data.relationalStore';

export class SocialRepository {
  private static readonly TABLE_POSTS = 'posts';
  private static readonly TABLE_COMMENTS = 'comments';
  private static readonly TABLE_FOLLOWING = 'following';

  static async initData(): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;
    
    // 检查并初始化默认关注数据
    const predicatesFollowing = new relationalStore.RdbPredicates(SocialRepository.TABLE_FOLLOWING);
    const resultSetFollowing = await store.query(predicatesFollowing);
    const countFollowing = resultSetFollowing.rowCount;
    resultSetFollowing.close();

    if (countFollowing === 0) {
      console.info('Initializing default following data...');
      const defaultFollowed = [
        new FollowedUser('u1', '晨跑小队长', '🏃‍♂️', '每天五公里，健康你我他'),
        new FollowedUser('u2', '瑜伽安娜', '🧘‍♀️', '身心合一，专注当下'),
        new FollowedUser('u3', '力量训练营', '💪', '增肌减脂，科学训练'),
        new FollowedUser('u4', '健康饮食指南', '🥗', '吃出健康，吃出好身材')
      ];
      
      for (const user of defaultFollowed) {
        await SocialRepository.followUser(user);
      }
    }

    // Check if posts empty
    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_POSTS);
    const resultSet = await store.query(predicates);
    const count = resultSet.rowCount;
    
    let needInit = count === 0;

    // Check for legacy data (emoji images) if not empty
    if (!needInit && resultSet.goToFirstRow()) {
      const imagesStr = resultSet.getString(resultSet.getColumnIndex('images'));
      if (imagesStr && (imagesStr.includes('🏋️‍♂️') || imagesStr.includes('🏃‍♀️'))) {
        console.info('Detected legacy mock data with emoji images, re-initializing...');
        await store.delete(new relationalStore.RdbPredicates(SocialRepository.TABLE_POSTS));
        await store.delete(new relationalStore.RdbPredicates(SocialRepository.TABLE_COMMENTS));
        needInit = true;
      }
    }
    resultSet.close();

    if (needInit) {
      console.info('Initializing mock data for posts...');
      const mockPosts = SocialRepository.getMockPosts();
      for (const post of mockPosts) {
        await SocialRepository.addPost(post);
        // 初始化 Mock 评论
        const mockComments = SocialRepository.getMockComments(post.id, post.comments);
        for (const comment of mockComments) {
          await SocialRepository.addComment(post.id, comment);
        }
      }
    }
  }

  static async getPosts(): Promise<PostData[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_POSTS);
    predicates.orderByDesc('id'); 
    
    const resultSet = await store.query(predicates);
    const posts: PostData[] = [];
    
    while (resultSet.goToNextRow()) {
      const post = new PostData();
      post.id = resultSet.getString(resultSet.getColumnIndex('id'));
      post.content = resultSet.getString(resultSet.getColumnIndex('content'));
      
      const imagesStr = resultSet.getString(resultSet.getColumnIndex('images'));
      post.images = imagesStr ? JSON.parse(imagesStr) : [];
      
      post.time = resultSet.getString(resultSet.getColumnIndex('time'));
      post.name = resultSet.getString(resultSet.getColumnIndex('userName'));
      post.avatar = resultSet.getString(resultSet.getColumnIndex('userAvatar'));
      post.likes = resultSet.getLong(resultSet.getColumnIndex('likes'));
      post.comments = resultSet.getLong(resultSet.getColumnIndex('comments'));
      post.shares = resultSet.getLong(resultSet.getColumnIndex('shares'));
      post.isLiked = resultSet.getLong(resultSet.getColumnIndex('isLiked')) === 1;
      
      // 读取 isBookmarked
      try {
        const bookmarkedIndex = resultSet.getColumnIndex('isBookmarked');
        if (bookmarkedIndex !== -1) {
          post.isBookmarked = resultSet.getLong(bookmarkedIndex) === 1;
        }
      } catch (e) {
        // 忽略旧数据可能没有此字段
      }

      const topicsStr = resultSet.getString(resultSet.getColumnIndex('topics'));
      post.topics = topicsStr ? JSON.parse(topicsStr) : [];
      
      post.verified = false; // Default
      
      // 加载评论列表
      post.commentList = await SocialRepository.getComments(post.id);

      posts.push(post);
    }
    resultSet.close();
    return posts;
  }

  static async getBookmarkedPosts(): Promise<PostData[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_POSTS);
    predicates.equalTo('isBookmarked', 1);
    predicates.orderByDesc('id');

    const resultSet = await store.query(predicates);
    const posts: PostData[] = [];

    while (resultSet.goToNextRow()) {
      const post = new PostData();
      post.id = resultSet.getString(resultSet.getColumnIndex('id'));
      post.content = resultSet.getString(resultSet.getColumnIndex('content'));
      
      const imagesStr = resultSet.getString(resultSet.getColumnIndex('images'));
      post.images = imagesStr ? JSON.parse(imagesStr) : [];
      
      post.time = resultSet.getString(resultSet.getColumnIndex('time'));
      post.name = resultSet.getString(resultSet.getColumnIndex('userName'));
      post.avatar = resultSet.getString(resultSet.getColumnIndex('userAvatar'));
      post.likes = resultSet.getLong(resultSet.getColumnIndex('likes'));
      post.comments = resultSet.getLong(resultSet.getColumnIndex('comments'));
      post.shares = resultSet.getLong(resultSet.getColumnIndex('shares'));
      post.isLiked = resultSet.getLong(resultSet.getColumnIndex('isLiked')) === 1;
      post.isBookmarked = true;

      const topicsStr = resultSet.getString(resultSet.getColumnIndex('topics'));
      post.topics = topicsStr ? JSON.parse(topicsStr) : [];
      
      post.verified = false;
      
      posts.push(post);
    }
    resultSet.close();
    return posts;
  }

  static async getFollowedUsers(): Promise<FollowedUser[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_FOLLOWING);
    const resultSet = await store.query(predicates);
    const users: FollowedUser[] = [];

    while (resultSet.goToNextRow()) {
      const id = resultSet.getString(resultSet.getColumnIndex('id'));
      const name = resultSet.getString(resultSet.getColumnIndex('name'));
      const avatar = resultSet.getString(resultSet.getColumnIndex('avatar'));
      const bio = resultSet.getString(resultSet.getColumnIndex('bio'));
      users.push(new FollowedUser(id, name, avatar, bio));
    }
    resultSet.close();
    return users;
  }

  static async followUser(user: FollowedUser): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    const valueBucket: relationalStore.ValuesBucket = {
      id: user.id,
      name: user.name,
      avatar: user.avatar,
      bio: user.bio
    };
    
    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_FOLLOWING);
    predicates.equalTo('id', user.id);
    const resultSet = await store.query(predicates);
    if (resultSet.rowCount === 0) {
      await store.insert(SocialRepository.TABLE_FOLLOWING, valueBucket);
      SocialRepository.notifyDataChange();
    }
    resultSet.close();
  }

  static async unfollowUser(userId: string): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_FOLLOWING);
    predicates.equalTo('id', userId);
    await store.delete(predicates);
    SocialRepository.notifyDataChange();
  }

  static async isFollowing(userId: string): Promise<boolean> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return false;

    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_FOLLOWING);
    predicates.equalTo('id', userId);
    const resultSet = await store.query(predicates);
    const exists = resultSet.rowCount > 0;
    resultSet.close();
    return exists;
  }

  static async getFollowingCount(): Promise<number> {
    const users = await SocialRepository.getFollowedUsers();
    return users.length;
  }

  static async addPost(post: PostData): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    const valueBucket: relationalStore.ValuesBucket = {
      id: post.id,
      content: post.content,
      images: JSON.stringify(post.images),
      time: post.time,
      userId: 'current_user',
      userName: post.name,
      userAvatar: post.avatar,
      likes: post.likes,
      comments: post.comments,
      shares: post.shares,
      isLiked: post.isLiked ? 1 : 0,
      isBookmarked: post.isBookmarked ? 1 : 0,
      topics: JSON.stringify(post.topics || [])
    };

    await store.insert(SocialRepository.TABLE_POSTS, valueBucket);
    SocialRepository.notifyDataChange();
  }

  static async updatePost(post: PostData): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    const valueBucket: relationalStore.ValuesBucket = {
      content: post.content,
      images: JSON.stringify(post.images),
      likes: post.likes,
      comments: post.comments,
      shares: post.shares,
      isLiked: post.isLiked ? 1 : 0,
      isBookmarked: post.isBookmarked ? 1 : 0
    };

    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_POSTS);
    predicates.equalTo('id', post.id);

    await store.update(valueBucket, predicates);
    SocialRepository.notifyDataChange();
  }

  static async getComments(postId: string): Promise<Comment[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    const predicates = new relationalStore.RdbPredicates(SocialRepository.TABLE_COMMENTS);
    predicates.equalTo('postId', postId);
    predicates.orderByDesc('time');

    const resultSet = await store.query(predicates);
    const comments: Comment[] = [];

    while (resultSet.goToNextRow()) {
      const id = resultSet.getString(resultSet.getColumnIndex('id'));
      const userName = resultSet.getString(resultSet.getColumnIndex('userName'));
      const userAvatar = resultSet.getString(resultSet.getColumnIndex('userAvatar'));
      const content = resultSet.getString(resultSet.getColumnIndex('content'));
      const time = resultSet.getLong(resultSet.getColumnIndex('time'));
      const likes = resultSet.getLong(resultSet.getColumnIndex('likes'));

      const comment = new Comment(id, userName, userAvatar, content);
      comment.time = new Date(time);
      comment.likes = likes;
      comments.push(comment);
    }
    resultSet.close();
    return comments;
  }

  static async addComment(postId: string, comment: Comment): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    // 1. 插入评论
    const valueBucket: relationalStore.ValuesBucket = {
      id: comment.id,
      postId: postId,
      userId: comment.userId,
      userName: comment.userName,
      userAvatar: comment.userAvatar,
      content: comment.content,
      time: comment.time.getTime(),
      likes: comment.likes
    };
    await store.insert(SocialRepository.TABLE_COMMENTS, valueBucket);

    // 2. 更新帖子评论数
    // 获取当前帖子
    const posts = await SocialRepository.getPosts(); 
    const post = posts.find(p => p.id === postId);
    if (post) {
      post.comments++; // Increment count
      await SocialRepository.updatePost(post);
    }
  }

  // ===== 观察者模式：数据变更通知 =====
  private static socialListeners: (() => void)[] = [];
  private static isListeningToRemote: boolean = false;

  static onDataChange(callback: () => void) {
    SocialRepository.socialListeners.push(callback);

    if (!SocialRepository.isListeningToRemote) {
      const store = RdbManager.getInstance().getStore();
      if (!store) return;

      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, (devices) => {
        console.info(`SocialRepository: remote data changed from devices: ${devices}`);
        SocialRepository.notifyDataChange();
      });
      SocialRepository.isListeningToRemote = true;
    }
  }

  static notifyDataChange() {
    SocialRepository.socialListeners.forEach(cb => cb());
  }

  private static getMockPosts(): PostData[] {
     return [
      PostData.create('1700000000005', '👨‍🦱', '健身教练老李', true, '5分钟前',
        '分享一个很多人都做错的深蹲动作要点：\n\n1. 脚尖微微外展30度\n2. 膝盖跟随脚尖方向\n3. 下蹲时臀部先往后坐\n4. 保持核心收紧\n\n记住这四点，深蹲效果翻倍！💪',
        ['https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=400'], 2341, 0, 423, false, []),
      PostData.create('1700000000004', '👩', '跑步爱好者小美', false, '15分钟前',
        '今天完成了人生第一个半程马拉松！21.0975公里，用时2小时05分钟。\n\n感谢这半年来的坚持，从5公里都跑不下来，到现在能完成半马。运动真的能改变一个人！#半马打卡 #跑步日记',
        ['https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?q=80&w=400'], 5672, 0, 156, true, ['半马打卡', '跑步日记']),
      PostData.create('1700000000003', '🧔', '营养师王博士', true, '1小时前',
        '运动后的黄金30分钟补充指南：\n\n✅ 优质蛋白质 20-30g\n✅ 碳水化合物 40-60g\n✅ 水分补充 500ml以上\n\n推荐组合：香蕉+蛋白粉+牛奶，简单又有效！',
        [], 1823, 0, 234, false, []),
      PostData.create('1700000000002', '👱‍♀️', '瑜伽导师Anna', true, '2小时前',
        '早安～分享今天的晨间瑜伽序列：\n\n1. 猫牛式 x10\n2. 下犬式 30秒\n3. 战士一式 每边30秒\n4. 三角式 每边30秒\n5. 婴儿式 1分钟\n\n每天10分钟，唤醒身体活力✨',
        ['https://images.unsplash.com/photo-1518241353330-0f7941c2d9b5?q=80&w=400'], 3421, 0, 567, false, []),
      PostData.create('1700000000001', '🧑‍💻', '程序员健身日记', false, '3小时前',
        '作为一个996的程序员，分享我的碎片化健身方案：\n\n⏰ 早起15分钟做拉伸\n⏰ 午休时间快走20分钟\n⏰ 晚上睡前10分钟核心训练\n\n坚持3个月，体重降了8斤，精神状态好了很多！',
        ['https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?q=80&w=400', 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?q=80&w=400'], 8934, 0, 1234, true, [])
    ];
  }

  private static getMockComments(postId: string, count: number): Comment[] {
    const comments: Comment[] = [];
    const mockUsers: MockUser[] = [
      new MockUser('运动小白', '👶'),
      new MockUser('举铁狂魔', '💪'),
      new MockUser('瑜伽达人', '🧘'),
      new MockUser('路人甲', '👤')
    ];
    
    // 为每个帖子生成 2-5 条评论
    const numComments = Math.floor(Math.random() * 4) + 2;
    for (let i = 0; i < numComments; i++) {
      const user = mockUsers[Math.floor(Math.random() * mockUsers.length)];
      const comment = new Comment(
        `${postId}_comment_${i}`,
        user.name,
        user.avatar,
        `这是第 ${i + 1} 条精彩评论！支持一下！`
      );
      comment.time = new Date(Date.now() - Math.floor(Math.random() * 10000000));
      comment.likes = Math.floor(Math.random() * 100);
      comments.push(comment);
    }
    return comments;
  }
}

class MockUser {
  name: string
  avatar: string

  constructor(name: string, avatar: string) {
    this.name = name
    this.avatar = avatar
  }
}
