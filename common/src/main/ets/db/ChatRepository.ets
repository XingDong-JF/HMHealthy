import { RdbManager } from './RdbManager';
import { ChatMessage, MessageRole, MessageType } from '../model/ChatData';
import relationalStore from '@ohos.data.relationalStore';

export class ChatRepository {
  private static readonly TABLE_NAME = 'chat_history';

  // ===== 分布式同步监听 =====
  private static listeners: (() => void)[] = [];
  private static isListeningToRemote: boolean = false;

  /**
   * 注册聊天记录数据变更监听
   * 同时订阅 RDB 分布式远端同步事件
   */
  static onDataChange(callback: () => void) {
    ChatRepository.listeners.push(callback);

    if (!ChatRepository.isListeningToRemote) {
      const store = RdbManager.getInstance().getStore();
      if (!store) return;

      store.on('dataChange', relationalStore.SubscribeType.SUBSCRIBE_TYPE_REMOTE, () => {
        console.info('ChatRepository: remote data changed');
        ChatRepository.notifyDataChange();
      });
      ChatRepository.isListeningToRemote = true;
    }
  }

  /**
   * 通知所有监听者
   */
  static notifyDataChange() {
    ChatRepository.listeners.forEach(cb => cb());
  }

  /**
   * 获取聊天记录
   */
  static async getMessages(): Promise<ChatMessage[]> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return [];

    const predicates = new relationalStore.RdbPredicates(ChatRepository.TABLE_NAME);
    predicates.orderByAsc('timestamp'); // 按时间正序

    const resultSet = await store.query(predicates);
    const messages: ChatMessage[] = [];

    while (resultSet.goToNextRow()) {
      const msg = new ChatMessage(MessageRole.USER, '');
      msg.id = resultSet.getString(resultSet.getColumnIndex('id'));
      msg.role = resultSet.getString(resultSet.getColumnIndex('role')) as MessageRole;
      msg.content = resultSet.getString(resultSet.getColumnIndex('content'));
      msg.type = resultSet.getLong(resultSet.getColumnIndex('type'));
      msg.timestamp = resultSet.getLong(resultSet.getColumnIndex('timestamp'));
      msg.planData = resultSet.getString(resultSet.getColumnIndex('planData'));
      
      messages.push(msg);
    }
    resultSet.close();
    return messages;
  }

  /**
   * 添加消息
   */
  static async addMessage(message: ChatMessage): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;

    const valueBucket: relationalStore.ValuesBucket = {
      id: message.id,
      role: message.role,
      content: message.content,
      type: message.type,
      timestamp: message.timestamp,
      planData: message.planData || ''
    };

    await store.insert(ChatRepository.TABLE_NAME, valueBucket);
    ChatRepository.notifyDataChange();
  }
  
  /**
   * 清除聊天记录 (可选)
   */
  static async clearHistory(): Promise<void> {
    const store = RdbManager.getInstance().getStore();
    if (!store) return;
    
    const predicates = new relationalStore.RdbPredicates(ChatRepository.TABLE_NAME);
    await store.delete(predicates);
    ChatRepository.notifyDataChange();
  }
}
