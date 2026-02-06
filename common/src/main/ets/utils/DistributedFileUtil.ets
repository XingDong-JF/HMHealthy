import { fileIo as fs } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';

/**
 * 分布式文件工具类
 * 用于处理多端协同中的文件存储与访问
 */
export class DistributedFileUtil {
  private static context: common.UIAbilityContext;

  static init(context: common.UIAbilityContext) {
    DistributedFileUtil.context = context;
  }

  /**
   * 将本地文件复制到分布式目录
   * @param srcUri 源文件URI (如相册选择的图片)
   * @returns 分布式文件路径
   */
  static async copyToDistributedDir(srcUri: string): Promise<string> {
    try {
      // 1. 获取分布式目录路径
      const distributedDir = DistributedFileUtil.context.distributedFilesDir;
      if (!distributedDir) {
        console.error('Distributed directory is not available');
        return '';
      }

      // 2. 生成目标文件名 (使用时间戳)
      const fileName = `post_img_${Date.now()}_${Math.floor(Math.random() * 1000)}.jpg`;
      const destPath = `${distributedDir}/${fileName}`;

      // 3. 打开源文件
      const srcFile = await fs.open(srcUri, fs.OpenMode.READ_ONLY);
      
      // 4. 打开/创建目标文件
      const destFile = await fs.open(destPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);

      // 5. 复制内容
      const bufSize = 4096;
      const buffer = new ArrayBuffer(bufSize);
      let offset = 0;
      let len = 0;

      do {
        len = await fs.read(srcFile.fd, buffer, { offset: offset });
        if (len > 0) {
          await fs.write(destFile.fd, buffer, { offset: offset, length: len });
          offset += len;
        }
      } while (len > 0);

      // 6. 关闭文件
      await fs.close(srcFile.fd);
      await fs.close(destFile.fd);

      return fileName; // 返回文件名，另一端拼接 distributedFilesDir 使用
    } catch (err) {
      console.error(`Copy file to distributed dir failed: ${err.message}`);
      return '';
    }
  }

  /**
   * 获取分布式文件的完整路径
   * @param fileName 文件名
   */
  static getDistributedFilePath(fileName: string): string {
    if (!DistributedFileUtil.context) return '';
    return `file://${DistributedFileUtil.context.distributedFilesDir}/${fileName}`;
  }

  /**
   * 检查是否为分布式文件标记 (自定义协议或简单判断)
   * 这里的策略是：如果只是文件名（不含 /），则认为是分布式文件
   */
  static isDistributedFile(path: string): boolean {
    return !path.includes('/') && !path.startsWith('http');
  }

  /**
   * 解析图片路径
   * 如果是文件名，则转换为分布式 URI；否则原样返回
   */
  static resolveImagePath(path: string): string {
    if (DistributedFileUtil.isDistributedFile(path)) {
      return DistributedFileUtil.getDistributedFilePath(path);
    }
    return path;
  }
}
