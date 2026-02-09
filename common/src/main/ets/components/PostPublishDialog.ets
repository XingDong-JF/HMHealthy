import { Constants } from '../constants/Constants'
import { BreakpointType } from '../utils/BreakpointSystem'
import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { promptAction } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'

@CustomDialog
export struct PostPublishDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State content: string = ''
  @State images: string[] = []
  
  richEditorController: RichEditorController = new RichEditorController()
  
  // 话题正则: #开头, 空格结尾
  private topicRegex = /#([^\s]+)(\s|$)/g
  
  onPublish: (content: string, images: string[], topics: string[]) => void = () => {}

  build() {
    Column() {
      // Safe Area Spacer for Phone
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Blank().height(38)
      }

      // 顶部操作栏
      Row() {
        Text('取消')
          .fontSize(16)
          .fontColor('#6B7280')
          .onClick(() => {
            this.controller.close()
          })

        Text('发布动态')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button('发布')
          .height(32)
          .fontSize(14)
          .backgroundColor('#14B8A6')
          .fontColor(Color.White)
          .onClick(() => {
            this.handlePublish()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .border({ width: { bottom: 1 }, color: '#F3F4F6' })

      // 内容输入区 (RichEditor)
      Column() {
        RichEditor({ controller: this.richEditorController })
          .width('100%')
          .height(150)
          .backgroundColor(Color.Transparent)
          .onIMEInputComplete(() => {
            this.highlightTopics()
          })
          .aboutToIMEInput((value: RichEditorInsertValue) => {
            // 可以处理输入前的逻辑，这里主要靠 inputComplete 后处理高亮
            return true
          })
      }
      .padding(16)
      .width('100%')

      // 图片选择区
      Grid() {
        ForEach(this.images, (img: string, index: number) => {
          GridItem() {
            Stack({ alignContent: Alignment.TopEnd }) {
              Image(img)
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
                .borderRadius(8)
              
              // 删除按钮
              Image($r('sys.media.ohos_ic_public_cancel'))
                .width(20)
                .height(20)
                .margin(4)
                .fillColor('rgba(0,0,0,0.5)')
                .onClick(() => {
                  this.images.splice(index, 1)
                })
            }
            .width('100%')
            .height('100%')
          }
        })

        // 添加图片按钮
        if (this.images.length < 9) {
          GridItem() {
            Column() {
              Text('+')
                .fontSize(32)
                .fontColor('#9CA3AF')
              Text('添加图片')
                .fontSize(12)
                .fontColor('#9CA3AF')
                .margin({ top: 4 })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .backgroundColor('#F3F4F6')
            .borderRadius(8)
            .onClick(() => {
              this.selectImages()
            })
          }
        }
      }
      .columnsTemplate('1fr 1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
      .padding(16)
      .height(this.images.length > 0 ? 240 : 120)
      .width('100%')

    }
    .width(this.currentBreakpoint === BreakpointType.LG ? '600vp' : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 'auto' : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
    .alignItems(HorizontalAlign.Start)
  }

  async selectImages() {
    try {
      const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 9 - this.images.length;
      
      const photoViewPicker = new photoAccessHelper.PhotoViewPicker();
      const photoSelectResult = await photoViewPicker.select(photoSelectOptions);
      
      if (photoSelectResult && photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        this.images = [...this.images, ...photoSelectResult.photoUris];
      }
    } catch (err) {
      console.error(`PhotoViewPicker failed, code is ${err.code}, message is ${err.message}`);
      promptAction.showToast({ message: '选择图片失败' });
    }
  }

  highlightTopics() {
    // 获取当前所有文本
    let fullText = ''
    this.richEditorController.getSpans().forEach(span => {
      if (typeof (span as RichEditorTextSpanResult).value === 'string') {
        fullText += (span as RichEditorTextSpanResult).value
      }
    })

    // 重置所有样式为默认
    this.richEditorController.updateSpanStyle({
      start: 0,
      end: fullText.length,
      textStyle: {
        fontColor: '#374151',
        fontSize: 16
      }
    })

    // 查找并高亮话题
    let match: RegExpExecArray | null
    // 重置 lastIndex
    this.topicRegex.lastIndex = 0
    while ((match = this.topicRegex.exec(fullText)) !== null) {
      const start = match.index
      const end = match.index + match[0].length
      
      this.richEditorController.updateSpanStyle({
        start: start,
        end: end,
        textStyle: {
          fontColor: '#14B8A6', // 主题色
          fontSize: 16,
          fontWeight: FontWeight.Bold
        }
      })
    }
  }

  handlePublish() {
    let fullText = ''
    this.richEditorController.getSpans().forEach(span => {
      if (typeof (span as RichEditorTextSpanResult).value === 'string') {
        fullText += (span as RichEditorTextSpanResult).value
      }
    })

    if (!fullText.trim() && this.images.length === 0) {
      promptAction.showToast({ message: '请输入内容或选择图片' })
      return
    }

    // 提取话题
    const topics: string[] = []
    let match: RegExpExecArray | null
    this.topicRegex.lastIndex = 0
    while ((match = this.topicRegex.exec(fullText)) !== null) {
      // match[1] 是捕获组，即话题内容（不含#和空格）
      if (match[1]) {
        topics.push(match[1])
      }
    }

    this.onPublish(fullText, this.images, topics)
    this.controller.close()
  }
}
