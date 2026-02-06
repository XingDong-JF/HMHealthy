import distributedObject from '@ohos.data.distributedDataObject';
import common from '@ohos.app.ability.common';

export class DistributedObjectUtil {
  private static instance: DistributedObjectUtil;
  private sessionId: string = 'HMHealthy_Social_Session';

  private constructor() {}

  public static getInstance(): DistributedObjectUtil {
    if (!DistributedObjectUtil.instance) {
      DistributedObjectUtil.instance = new DistributedObjectUtil();
    }
    return DistributedObjectUtil.instance;
  }

  /**
   * 创建分布式对象
   * @param context 上下文
   * @param source 源数据对象
   * @returns 分布式对象
   */
  createObject(context: common.Context, source: object): distributedObject.DataObject {
    const object = distributedObject.create(context, source);
    object.setSessionId(this.sessionId);
    return object;
  }

  /**
   * 监听对象变更
   * @param object 分布式对象
   * @param callback 变更回调
   */
  onChange(object: distributedObject.DataObject, callback: (sessionId: string, fields: string[]) => void) {
    object.on('change', callback);
  }

  /**
   * 停止监听
   */
  offChange(object: distributedObject.DataObject) {
    object.off('change');
  }

  /**
   * 加入组网 (通常 create 时已自动加入，此处可用于重连逻辑)
   */
  joinSession(object: distributedObject.DataObject) {
    object.setSessionId(this.sessionId);
  }
}

/**
 * 分布式会话数据接口
 */
export interface SessionData {
  currentPostId: string | undefined;
  deviceName: string | undefined;
  timestamp: number | undefined;
}
