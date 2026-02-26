import { RdbManager } from './RdbManager';
import { UserData } from '../model/UserData';
import relationalStore from '@ohos.data.relationalStore';

export class UserRepository {
  private static readonly TABLE_USER = 'user_profile';

  // ===== 分布式同步监听 =====
  private static listeners: (() => void)[] = [];
  private static isListeningToRemote: boolean = false;

  /**
   * 注册用户数据变更监听
   * 同时订阅 RDB 分布式远端同步事件
   */
  static onDataChange(callback: () => void) {
    UserRepository.listeners.push(callback);

    if (!UserRepository.isListeningToRemote) {
      const store = RdbManager.getInstance().getStore();
      if (!store) return;

      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, () => {
        console.info('UserRepository: remote data changed');
        UserRepository.notifyDataChange();
      });
      UserRepository.isListeningToRemote = true;
    }
  }

  /**
   * 通知所有监听者
   */
  static notifyDataChange() {
    UserRepository.listeners.forEach(cb => cb());
  }

  /**
   * 获取当前用户信息
   * 如果数据库中没有用户，则创建一个默认用户并返回
   */
  static async getUser(): Promise<UserData> {
    const store = RdbManager.getInstance().getStore();
    if (!store) {
      return new UserData(); // 返回默认数据
    }

    const predicates = new relationalStore.RdbPredicates(UserRepository.TABLE_USER);
    const resultSet = await store.query(predicates);

    if (resultSet.rowCount === 0) {
      resultSet.close();
      const defaultUser = new UserData();
      await UserRepository.saveUser(defaultUser);
      return defaultUser;
    }

    resultSet.goToFirstRow();
    const userData = new UserData();
    userData.id = resultSet.getString(resultSet.getColumnIndex('id'));
    userData.nickname = resultSet.getString(resultSet.getColumnIndex('nickname'));
    userData.avatar = resultSet.getString(resultSet.getColumnIndex('avatar'));
    userData.bio = resultSet.getString(resultSet.getColumnIndex('bio'));
    userData.phoneNumber = resultSet.getString(resultSet.getColumnIndex('phoneNumber'));
    
    const hobbiesStr = resultSet.getString(resultSet.getColumnIndex('hobbies'));
    try {
      userData.hobbies = hobbiesStr ? JSON.parse(hobbiesStr) : [];
    } catch (e) {
      userData.hobbies = [];
    }

    resultSet.close();
    return userData;
  }

  /**
   * 更新或保存用户信息
   */
  static async saveUser(user: UserData): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    const valueBucket: relationalStore.ValuesBucket = {
      id: user.id,
      nickname: user.nickname,
      avatar: user.avatar,
      bio: user.bio,
      phoneNumber: user.phoneNumber,
      hobbies: JSON.stringify(user.hobbies)
    };

    const predicates = new relationalStore.RdbPredicates(UserRepository.TABLE_USER);
    predicates.equalTo('id', user.id);
    
    const resultSet = await store.query(predicates);
    if (resultSet.rowCount > 0) {
      await store.update(valueBucket, predicates);
    } else {
      await store.insert(UserRepository.TABLE_USER, valueBucket);
    }
    resultSet.close();
    
    // 触发本地数据更新通知
    AppStorage.setOrCreate('userDataUpdateTrigger', Date.now());
    UserRepository.notifyDataChange();
  }
}
