/**
 * 社交论坛数据模型
 */

/**
 * 评论
 */
@Observed
export class Comment {
  id: string = ''
  userId: string = ''
  userName: string = ''
  userAvatar: string = ''
  content: string = ''
  time: Date = new Date()
  likes: number = 0

  constructor(id: string, userName: string, userAvatar: string, content: string) {
    this.id = id
    this.userName = userName
    this.userAvatar = userAvatar
    this.content = content
  }
}

/**
 * 关注用户
 */
@Observed
export class FollowedUser {
  id: string = ''
  name: string = ''
  avatar: string = ''
  bio: string = ''

  constructor(id: string, name: string, avatar: string, bio: string) {
    this.id = id
    this.name = name
    this.avatar = avatar
    this.bio = bio
  }
}

/**
 * 帖子数据
 */
@Observed
export class PostData {
  id: string = ''
  avatar: string = ''
  name: string = ''
  verified: boolean = false
  time: string = ''
  content: string = ''
  topics: string[] = []
  images: string[] = []
  likes: number = 0
  comments: number = 0
  shares: number = 0
  isLiked: boolean = false
  isBookmarked: boolean = false
  commentList: Comment[] = []

  constructor() {}

  static create(
    id: string,
    avatar: string,
    name: string,
    verified: boolean,
    time: string,
    content: string,
    images: string[],
    likes: number,
    comments: number,
    shares: number,
    isLiked: boolean,
    topics: string[] = []
  ): PostData {
    const post = new PostData()
    post.id = id
    post.avatar = avatar
    post.name = name
    post.verified = verified
    post.time = time
    post.content = content
    post.images = images
    post.likes = likes
    post.comments = comments
    post.shares = shares
    post.isLiked = isLiked
    post.topics = topics
    return post
  }

  get formattedLikes(): string {
    return this.formatNumber(this.likes)
  }

  get formattedComments(): string {
    return this.formatNumber(this.comments)
  }

  get formattedShares(): string {
    return this.formatNumber(this.shares)
  }

  private formatNumber(num: number): string {
    if (num >= 10000) {
      return (num / 10000).toFixed(1) + '万'
    }
    if (num >= 1000) {
      return (num / 1000).toFixed(1) + 'k'
    }
    return num.toString()
  }

  toggleLike(): void {
    this.isLiked = !this.isLiked
    this.likes += this.isLiked ? 1 : -1
  }

  toggleBookmark(): void {
    this.isBookmarked = !this.isBookmarked
  }

  addComment(content: string, userName: string, userAvatar: string): void {
    const comment = new Comment(
      Date.now().toString(),
      userName,
      userAvatar,
      content
    )
    this.commentList.unshift(comment)
    this.comments++
  }
}

/**
 * 热门话题类
 */
@Observed
export class TrendingTopicModel {
  tagText: string = ''
  countText: string = ''

  constructor(tagText: string, countText: string) {
    this.tagText = tagText
    this.countText = countText
  }
}

/**
 * 推荐用户类
 */
@Observed
export class RecommendUserModel {
  avatarIcon: string = ''
  userName: string = ''
  followersCount: string = ''
  isFollowing: boolean = false

  constructor(avatarIcon: string, userName: string, followersCount: string, isFollowing?: boolean) {
    this.avatarIcon = avatarIcon
    this.userName = userName
    this.followersCount = followersCount
    if (isFollowing !== undefined) this.isFollowing = isFollowing
  }
}

/**
 * 热门搜索类
 */
@Observed
export class HotSearchModel {
  keyword: string = ''
  isHot: boolean = false

  constructor(keyword: string, isHot?: boolean) {
    this.keyword = keyword
    if (isHot !== undefined) this.isHot = isHot
  }
}