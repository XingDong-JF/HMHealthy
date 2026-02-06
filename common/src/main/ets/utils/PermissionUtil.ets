import abilityAccessCtrl, { Permissions } from '@ohos.abilityAccessCtrl';
import bundleManager from '@ohos.bundle.bundleManager';
import common from '@ohos.app.ability.common';

/**
 * 权限工具类
 */
export class PermissionUtil {
  /**
   * 申请权限
   * @param permissions 权限列表
   * @param context UIAbilityContext
   */
  static async requestPermissions(context: common.UIAbilityContext, permissions: Array<Permissions>): Promise<boolean> {
    const atManager = abilityAccessCtrl.createAtManager();
    try {
      const result = await atManager.requestPermissionsFromUser(context, permissions);
      const grantStatus = result.authResults;
      const length = grantStatus.length;
      for (let i = 0; i < length; i++) {
        if (grantStatus[i] !== 0) {
          // 用户拒绝授权
          console.warn(`[Permission] Request denied for index ${i}, permission: ${permissions[i]}`);
          return false;
        }
      }
      return true;
    } catch (err) {
      console.error(`requestPermissions failed, code is ${err.code}, message is ${err.message}`);
      return false;
    }
  }

  /**
   * 检查是否拥有权限
   */
  static async checkPermission(permission: Permissions): Promise<boolean> {
    const atManager = abilityAccessCtrl.createAtManager();
    let grantStatus: abilityAccessCtrl.GrantStatus = abilityAccessCtrl.GrantStatus.PERMISSION_DENIED;

    // 获取应用程序的accessTokenID
    let tokenId: number = 0;
    try {
      const bundleInfo: bundleManager.BundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      const appInfo: bundleManager.ApplicationInfo = bundleInfo.appInfo;
      tokenId = appInfo.accessTokenId;
    } catch (err) {
      console.error(`getBundleInfoForSelf failed, code is ${err.code}, message is ${err.message}`);
      return false;
    }

    // 校验应用是否被授予权限
    try {
      grantStatus = await atManager.checkAccessToken(tokenId, permission);
    } catch (err) {
      console.error(`checkAccessToken failed, code is ${err.code}, message is ${err.message}`);
      // 异常情况下，默认无权限
      grantStatus = abilityAccessCtrl.GrantStatus.PERMISSION_DENIED;
    }

    return grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
  }
}
