/**
 * 帖子卡片组件 - 社交论坛使用
 * 完全还原React原型微博风格效果
 */
import { Constants } from '../constants/Constants'
import { PostData } from '../model/SocialData'
import { BreakpointType } from '../utils/BreakpointSystem'
import { promptAction } from '@kit.ArkUI'
import { pasteboard } from '@kit.BasicServicesKit'
import { SocialRepository } from '../db/SocialRepository'
import { DistributedFileUtil } from '../utils/DistributedFileUtil'

@Component
export struct PostCard {
  @ObjectLink post: PostData
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM
  onMoreClick: () => void = () => {}
  onContentClick: () => void = () => {}
  onCommentClick: () => void = () => {}

  build() {
    Column() {
      // 用户信息行
      Row() {
        // 头像
        Stack({ alignContent: Alignment.Center }) {
          Text(this.post.avatar)
            .fontSize(24)
        }
        .width(48)
        .height(48)
        .borderRadius(24)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [['#F3F4F6', 0], ['#E5E7EB', 1]]
        })

        // 名称和时间
        Column() {
          Row() {
            Text(this.post.name)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#111827')

            // 认证标识
            if (this.post.verified) {
              Stack({ alignContent: Alignment.Center }) {
                Text('✓')
                  .fontSize(10)
                  .fontColor(Color.White)
              }
              .width(16)
              .height(16)
              .borderRadius(8)
              .backgroundColor('#14B8A6')
              .margin({ left: 4 })
            }
          }

          Text(this.post.time)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        // 更多按钮
        Text('•••')
          .fontSize(12)
          .fontColor('#9CA3AF')
          .padding(8)
          .onClick(() => {
            this.onMoreClick()
          })
      }
      .width('100%')

      // 内容
      Text(this.post.content)
        .fontSize(14)
        .fontColor('#374151')
        .lineHeight(22)
        .margin({ top: 12 })
        .width('100%')
        .onClick(() => {
          this.onContentClick()
        })

      // 图片网格
      if (this.post.images.length > 0) {
        Column() {
          this.ImagesGrid()
        }
        .onClick(() => {
          this.onContentClick()
        })
      }

      // 互动按钮行
      Row() {
        // 点赞
        PostActionButton({
          activeIcon: '❤️',
          inactiveIcon: '🤍',
          count: this.post.formattedLikes,
          isActive: this.post.isLiked,
          activeColor: '#EF4444',
          onTap: () => {
            this.post.toggleLike()
            SocialRepository.updatePost(this.post)
          }
        })

        // 评论
        PostActionButton({
          activeIcon: '💬',
          inactiveIcon: '💬',
          count: this.post.formattedComments,
          isActive: false,
          activeColor: '#14B8A6',
          onTap: () => {
            this.onCommentClick()
          }
        })

        // 分享
        PostActionButton({
          activeIcon: '🔗',
          inactiveIcon: '🔗',
          count: this.post.formattedShares,
          isActive: false,
          activeColor: '#14B8A6',
          onTap: () => {
            const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, 'https://hmhealthy.com/post/' + this.post.id);
            pasteboard.getSystemPasteboard().setData(pasteboardData).then(() => {
              promptAction.showToast({ message: '已复制分享链接' });
              this.post.shares++; // Increment share count locally
              SocialRepository.updatePost(this.post)
            });
          }
        })

        // 收藏
        PostActionButton({
          activeIcon: '🔖',
          inactiveIcon: '📑',
          count: '',
          isActive: this.post.isBookmarked,
          activeColor: '#F59E0B',
          onTap: () => {
            this.post.toggleBookmark()
            SocialRepository.updatePost(this.post)
            if (this.post.isBookmarked) {
              promptAction.showToast({ message: '已收藏' })
            } else {
              promptAction.showToast({ message: '已取消收藏' })
            }
          }
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 16 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
    .shadow(this.currentBreakpoint === BreakpointType.LG ? {
      radius: 8,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetY: 2
    } : {
      radius: 0,
      color: Color.Transparent
    })
  }

  @Builder
  ImagesGrid() {
    if (this.post.images.length === 1) {
      // 单张图片
      Stack({ alignContent: Alignment.Center }) {
        Image(DistributedFileUtil.resolveImagePath(this.post.images[0]))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .borderRadius(Constants.RADIUS_MD)
      }
      .width('100%')
      .height(180)
      .borderRadius(Constants.RADIUS_MD)
      .backgroundColor('#F3F4F6')
      .margin({ top: 12 })
    } else if (this.post.images.length === 2) {
      // 两张图片
      Row() {
        ForEach(this.post.images, (img: string, index: number) => {
          Stack({ alignContent: Alignment.Center }) {
            Image(DistributedFileUtil.resolveImagePath(img))
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
              .borderRadius(Constants.RADIUS_MD)
          }
          .layoutWeight(1)
          .height(140)
          .borderRadius(Constants.RADIUS_MD)
          .backgroundColor('#F3F4F6')
          .margin({ right: index === 0 ? 8 : 0 })
        })
      }
      .width('100%')
      .margin({ top: 12 })
    } else {
      // 三张或更多图片 - 3列网格
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.post.images.slice(0, Math.min(this.post.images.length, 9)), (img: string, index: number) => {
          Stack({ alignContent: Alignment.Center }) {
            Image(DistributedFileUtil.resolveImagePath(img))
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
              .borderRadius(Constants.RADIUS_SM)

            // 显示更多图片数量
            if (index === 8 && this.post.images.length > 9) {
              Stack({ alignContent: Alignment.Center }) {
                Text(`+${this.post.images.length - 9}`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
              }
              .width('100%')
              .height('100%')
              .backgroundColor('rgba(0, 0, 0, 0.5)')
            }
          }
          .width('31%')
          .aspectRatio(1)
          .borderRadius(Constants.RADIUS_SM)
          .backgroundColor('#F3F4F6')
          .margin({
            right: (index + 1) % 3 === 0 ? 0 : '2%',
            bottom: 8
          })
        })
      }
      .width('100%')
      .margin({ top: 12 })
    }
  }
}

@Component
struct PostActionButton {
  @Prop activeIcon: string
  @Prop inactiveIcon: string
  @Prop count: string
  @Prop isActive: boolean
  @Prop activeColor: string
  onTap: () => void = () => {}

  @State scaleValue: number = 1

  build() {
    Row() {
      Text(this.isActive ? this.activeIcon : this.inactiveIcon)
        .fontSize(18)
      if (this.count !== '') {
        Text(this.count)
          .fontSize(13)
          .fontColor(this.isActive ? this.activeColor : '#6B7280')
          .margin({ left: 4 })
      }
    }
    .padding({ left: 8, right: 8, top: 8, bottom: 8 })
    .scale({ x: this.scaleValue, y: this.scaleValue })
    .onClick(() => {
      // 动画效果
      animateTo({ curve: Curve.Friction, duration: 200 }, () => {
        this.scaleValue = 1.2
      })
      setTimeout(() => {
        animateTo({ curve: Curve.Friction, duration: 200 }, () => {
          this.scaleValue = 1
        })
      }, 200)
      
      this.onTap()
    })
  }
}
