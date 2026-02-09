import { Constants } from '../constants/Constants'
import { PostData, Comment } from '../model/SocialData'
import { BreakpointType } from '../utils/BreakpointSystem'
import { DistributedFileUtil } from '../utils/DistributedFileUtil'
import { SocialRepository } from '../db/SocialRepository'

@CustomDialog
export struct PostDetailDialog {
  controller: CustomDialogController
  @ObjectLink post: PostData
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State commentText: string = ''

  build() {
    Column() {
      // Safe Area Spacer for Phone
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Blank().height(38)
      }

      // 顶部标题栏
      Row() {
        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Text(this.post.avatar)
              .fontSize(24)
          }
          .width(40)
          .height(40)
          .borderRadius(20)
          .backgroundColor('#F3F4F6')

          Column() {
            Text(this.post.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
            
            Text(this.post.time)
              .fontSize(12)
              .fontColor('#9CA3AF')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
        }

        Blank()

        Text('✕')
          .fontSize(20)
          .fontColor('#6B7280')
          .padding(8)
          .onClick(() => {
            this.controller.close()
          })
      }
      .width('100%')
      .padding(16)
      .border({ width: { bottom: 1 }, color: '#F3F4F6' })

      // 内容列表
      List() {
        // 帖子内容
        ListItem() {
          Column() {
            Text(this.post.content)
              .fontSize(16)
              .lineHeight(26)
              .fontColor('#374151')
              .width('100%')

            // 图片展示
            if (this.post.images.length > 0) {
              this.ImagesList()
            }
            
            // 数据统计
            Row() {
              Text(`${this.post.formattedLikes} 点赞`)
                .fontSize(13)
                .fontColor('#6B7280')
              Text(' · ')
                .fontSize(13)
                .fontColor('#6B7280')
              Text(`${this.post.formattedComments} 评论`)
                .fontSize(13)
                .fontColor('#6B7280')
            }
            .margin({ top: 16 })
          }
          .padding(20)
        }

        // 评论区标题
        ListItem() {
          Text('全部评论')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .padding({ left: 20, top: 10, bottom: 10 })
            .backgroundColor(Color.White)
        }

        // 评论列表
        if (this.post.commentList.length === 0) {
          ListItem() {
            Column() {
              Text('暂无评论，快来抢沙发吧~')
                .fontSize(14)
                .fontColor('#9CA3AF')
                .margin({ top: 32, bottom: 32 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
          }
        } else {
          ForEach(this.post.commentList, (comment: Comment) => {
            ListItem() {
              Row() {
                Text(comment.userAvatar)
                  .fontSize(28)
                  .width(40)
                  .height(40)
                  .textAlign(TextAlign.Center)
                  .backgroundColor('#F3F4F6')
                  .borderRadius(20)

                Column() {
                  Text(comment.userName)
                    .fontSize(14)
                    .fontColor('#6B7280')
                  
                  Text(comment.content)
                    .fontSize(15)
                    .fontColor('#1F2937')
                    .margin({ top: 4 })
                    .lineHeight(20)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 12 })
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 12, bottom: 12 })
              .alignItems(VerticalAlign.Top)
            }
          })
        }
      }
      .layoutWeight(1)
      .divider({ strokeWidth: 1, color: '#F3F4F6', startMargin: 72, endMargin: 20 })

      // 底部评论框
      Row() {
        TextInput({ placeholder: '说点什么...', text: this.commentText })
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F3F4F6')
          .borderRadius(20)
          .onChange((value: string) => {
            this.commentText = value
          })

        Button('发送')
          .height(32)
          .fontSize(14)
          .backgroundColor(this.commentText ? '#14B8A6' : '#E5E7EB')
          .fontColor(this.commentText ? Color.White : '#9CA3AF')
          .enabled(!!this.commentText)
          .margin({ left: 12 })
          .onClick(async () => {
            if (this.commentText) {
              // 1. 创建评论对象
              const newComment = new Comment(
                Date.now().toString(),
                '我', // 实际应从 UserData 获取
                '👨‍💻',
                this.commentText
              )
              newComment.userId = 'current_user'
              newComment.time = new Date()
              newComment.likes = 0

              // 2. 更新本地视图
              this.post.commentList.unshift(newComment)
              this.post.comments++

              // 3. 写入数据库
              await SocialRepository.addComment(this.post.id, newComment)
              
              this.commentText = ''
            }
          })
      }
      .padding({ left: 16, right: 16, top: 12, bottom: 12 + (this.currentBreakpoint === BreakpointType.LG ? 0 : 16) })
      .border({ width: { top: 1 }, color: '#F3F4F6' })
      .backgroundColor(Color.White)
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? '500vp' : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? '80%' : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder
  ImagesList() {
    Column() {
      ForEach(this.post.images, (img: string) => {
        Stack({ alignContent: Alignment.Center }) {
          Image(DistributedFileUtil.resolveImagePath(img))
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Contain)
            .borderRadius(Constants.RADIUS_MD)
        }
        .width('100%')
        .height(200)
        .backgroundColor('#F3F4F6')
        .borderRadius(Constants.RADIUS_MD)
        .margin({ top: 12 })
      })
    }
    .width('100%')
    .margin({ top: 12 })
  }
}
