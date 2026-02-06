import distributedObject from '@ohos.data.distributedDataObject';
import { PostData } from '../model/SocialData';

/**
 * 分布式帖子对象
 * 用于多端同步的数据载体
 */
// 修正：ArkTS 中继承外部模块的类时，如果该类未导出或定义为接口，应检查使用方式。
// distributedObject.DistributedObject 实际上是一个接口或抽象定义，在 ArkTS 中直接继承可能会有问题，
// 通常我们只需要定义一个符合要求的数据类，然后通过 create 创建实例。
// 但为了类型提示，我们可以定义一个接口或普通类。
export class DistributedPost {
  // 必须初始化为 undefined 或具体值，不能仅声明类型
  id: string | undefined = undefined;
  avatar: string | undefined = undefined;
  name: string | undefined = undefined;
  verified: boolean | undefined = undefined;
  time: string | undefined = undefined;
  content: string | undefined = undefined;
  images: string[] | undefined = undefined; // 存储分布式文件 URI
  likes: number | undefined = undefined;
  comments: number | undefined = undefined;
  shares: number | undefined = undefined;
  isLiked: boolean | undefined = undefined;
  topics: string[] | undefined = undefined;
  
  // 协同状态
  sessionId: string | undefined = undefined;

  constructor() {}
}

/**
 * 将本地 PostData 转换为分布式对象所需的数据结构
 */
export function toDistributedData(post: PostData): DistributedPost {
  const distPost = new DistributedPost();
  distPost.id = post.id;
  distPost.avatar = post.avatar;
  distPost.name = post.name;
  distPost.verified = post.verified;
  distPost.time = post.time;
  distPost.content = post.content;
  distPost.images = post.images;
  distPost.likes = post.likes;
  distPost.comments = post.comments;
  distPost.shares = post.shares;
  distPost.isLiked = post.isLiked;
  distPost.topics = post.topics;
  return distPost;
}

/**
 * 分布式信息流对象
 * 用于同步整个帖子列表
 */
export class DistributedFeed {
  // 序列化后的帖子列表 JSON 字符串
  postsJson: string | undefined = undefined;
  
  constructor() {}
}
