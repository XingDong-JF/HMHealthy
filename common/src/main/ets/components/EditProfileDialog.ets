import { Constants } from '../constants/Constants';
import { BreakpointType } from '../utils/BreakpointSystem';
import { UserData } from '../model/UserData';
import { UserRepository } from '../db/UserRepository';
import { DistributedFileUtil } from '../utils/DistributedFileUtil';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { promptAction } from '@kit.ArkUI';

@CustomDialog
export struct EditProfileDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @Link userData: UserData
  
  // 临时状态，用于编辑
  @State tempNickname: string = ''
  @State tempBio: string = ''
  @State tempPhone: string = ''
  @State tempAvatar: string = ''
  @State tempHobbies: string[] = []
  @State newHobby: string = ''
  @State isEditingHobby: boolean = false

  private defaultAvatars: string[] = ['👨‍💻', '🏃‍♂️', '🧘‍♀️', '💪', '🥗', '🚴‍♂️', '🏊‍♂️', '🧗‍♂️', '⛹️‍♂️', '🤸‍♀️', '🏌️‍♂️', '🏄‍♂️']

  aboutToAppear() {
    this.tempNickname = this.userData.nickname
    this.tempBio = this.userData.bio
    this.tempPhone = this.userData.phoneNumber
    this.tempAvatar = this.userData.avatar
    this.tempHobbies = [...this.userData.hobbies]
  }

  build() {
    Column() {
      // 1. 顶部避让区域 (仅手机端需要，Tablet通常居中显示有自动避让或无需避让)
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Blank().height(38) // 状态栏避让，视具体设备而定，这里使用近似值
      }

      // 2. 标题栏
      Row() {
        Text('取消')
          .fontSize(16)
          .fontColor('#6B7280')
          .onClick(() => {
            this.controller.close()
          })

        Text('编辑资料')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .fontColor('#1F2937')

        Text('保存')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#14B8A6')
          .onClick(() => {
            this.saveProfile()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .border({ width: { bottom: 1 }, color: '#F3F4F6' })
      .backgroundColor(Color.White)

      // 3. 内容区域
      if (this.currentBreakpoint === BreakpointType.LG) {
        this.TabletLayout()
      } else {
        this.PhoneLayout()
      }
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? '700vp' : '100%') // Tablet 加宽
    .height(this.currentBreakpoint === BreakpointType.LG ? '600vp' : '100%') // Tablet 固定高度，Phone 全屏
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
    .clip(true)
  }

  @Builder
  TabletLayout() {
    Row() {
      // 左侧：头像选择区
      Column() {
        this.AvatarSelectionSection()
      }
      .width('40%')
      .height('100%')
      .padding({ left: 12, right: 12, top: 24, bottom: 24 })
      .border({ width: { right: 1 }, color: '#F3F4F6' })
      .alignItems(HorizontalAlign.Center)

      // 右侧：表单区
      Column() {
        Scroll() {
          Column({ space: 24 }) {
            this.FormSection()
          }
          .padding({ left: 24, right: 24, bottom: 24, top: 0 })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Auto)
      }
      .layoutWeight(1)
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  PhoneLayout() {
    Scroll() {
      Column() {
        // 头像区
        Column() {
          this.AvatarSelectionSection()
        }
        .padding({ left: 16, right: 16 })
        .margin({ top: 24, bottom: 24 })
        
        Divider().color('#F3F4F6').strokeWidth(8)

        // 表单区
        Column({ space: 24 }) {
          this.FormSection()
        }
        .padding(16)
        
        // 底部避让
        Blank().height(20)
      }
      .width('100%')
    }
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  AvatarSelectionSection() {
    Column() {
      // 当前头像大图
      Stack({ alignContent: Alignment.BottomEnd }) {
        if (this.tempAvatar.length > 2 && (this.tempAvatar.startsWith('http') || this.tempAvatar.startsWith('file') || this.tempAvatar.startsWith('datashare'))) {
            Image(this.tempAvatar)
            .width(100)
            .height(100)
            .borderRadius(50)
            .objectFit(ImageFit.Cover)
            .border({ width: 2, color: '#F3F4F6' })
        } else if (this.tempAvatar && !this.tempAvatar.includes('/') && this.tempAvatar.includes('.')) {
            // 分布式文件 (文件名)
            Image(DistributedFileUtil.resolveImagePath(this.tempAvatar))
            .width(100)
            .height(100)
            .borderRadius(50)
            .objectFit(ImageFit.Cover)
            .border({ width: 2, color: '#F3F4F6' })
        } else {
            Text(this.tempAvatar)
            .fontSize(50)
            .width(100)
            .height(100)
            .textAlign(TextAlign.Center)
            .backgroundColor('#F3F4F6')
            .borderRadius(50)
        }
        
        Image($r('sys.media.ohos_ic_public_edit'))
          .width(28)
          .height(28)
          .backgroundColor('#14B8A6')
          .borderRadius(14)
          .padding(5)
          .fillColor(Color.White)
          .border({ width: 2, color: Color.White })
      }
      .onClick(() => {
        // 手机端点击大图也可以触发相册选择，或者只作为展示
        this.selectFromGallery()
      })

      Text('从相册选择')
        .fontSize(14)
        .fontColor('#14B8A6')
        .margin({ top: 12 })
        .onClick(() => {
          this.selectFromGallery()
        })

      // 默认头像选择
      Text('推荐头像')
        .fontSize(14)
        .fontColor('#9CA3AF')
        .margin({ top: 24, bottom: 12 })
        .width('100%')
        .textAlign(TextAlign.Start)
        .padding({ left: 12 })

      Grid() {
        ForEach(this.defaultAvatars, (avatar: string) => {
          GridItem() {
            Text(avatar)
              .fontSize(28)
              .width('100%')
              .height(48)
              .textAlign(TextAlign.Center)
              .backgroundColor(this.tempAvatar === avatar ? '#E0F2F1' : '#F9FAFB')
              .borderRadius(24)
              .border({ 
                width: this.tempAvatar === avatar ? 2 : 0, 
                color: '#14B8A6' 
              })
              .onClick(() => {
                this.tempAvatar = avatar
              })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsGap(12)
      .columnsGap(8)
      .height(180) // 3 rows approx
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    // .padding({ left: 16, right: 16 }) // Moved to caller to fix Tablet layout issues
  }

  @Builder
  FormSection() {
    Column({ space: 20 }) {
      // ID (不可编辑)
      this.FormItem('用户ID', this.userData.id, false)
      
      // 昵称
      this.FormInput('昵称', '请输入昵称', this.tempNickname, (val) => this.tempNickname = val)
      
      // 电话
      this.FormInput('手机号码', '请输入手机号码', this.tempPhone, (val) => this.tempPhone = val, InputType.PhoneNumber)
      
      // 个性签名
      this.FormInput('个性签名', '一句话介绍自己', this.tempBio, (val) => this.tempBio = val)

      // 爱好
      Column() {
        Row() {
          Text('我的爱好')
            .fontSize(14)
            .fontColor('#6B7280')
          
          Blank()
          
          Text(`${this.tempHobbies.length}/10`)
            .fontSize(12)
            .fontColor('#9CA3AF')
        }
        .width('100%')
        .margin({ bottom: 12 })
        
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.tempHobbies, (hobby: string, index: number) => {
            Row() {
              Text(hobby)
                .fontSize(14)
                .fontColor('#374151')
              
              Text('×')
                .fontSize(16)
                .fontColor('#9CA3AF')
                .margin({ left: 6 })
                .onClick(() => {
                  this.tempHobbies.splice(index, 1)
                })
            }
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .backgroundColor('#F3F4F6')
            .borderRadius(20)
            .margin({ right: 8, bottom: 8 })
          })

          // 添加按钮/输入框
          if (this.isEditingHobby) {
             Row() {
               TextInput({ placeholder: '输入...', text: this.newHobby })
                 .fontSize(14)
                 .height(36)
                 .backgroundColor(Color.Transparent)
                 .onChange((val) => this.newHobby = val)
                 .onSubmit(() => {
                   this.addHobby()
                 })
                 .onBlur(() => {
                    this.addHobby()
                 })
                 .width(100)
                 .defaultFocus(true)
             }
             .padding({ left: 4, right: 4 })
             .backgroundColor(Color.White)
             .borderRadius(20)
             .border({ width: 1, color: '#14B8A6' })
             .margin({ right: 8, bottom: 8 })
          } else {
             Row() {
               Text('+ 添加')
                 .fontSize(14)
                 .fontColor('#14B8A6')
                 .fontWeight(FontWeight.Medium)
             }
             .padding({ left: 16, right: 16, top: 8, bottom: 8 })
             .backgroundColor('#E0F2F1')
             .borderRadius(20)
             .border({ width: 1, color: '#E0F2F1', style: BorderStyle.Dashed }) // Solid border looks better on colored bg
             .onClick(() => {
               this.isEditingHobby = true
               this.newHobby = ''
             })
             .margin({ right: 8, bottom: 8 })
          }
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
  }

  @Builder
  FormItem(label: string, value: string, isEditable: boolean) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#6B7280')
        .width('100%')
        .margin({ bottom: 8 })
      
      Text(value)
        .fontSize(16)
        .fontColor(isEditable ? '#1F2937' : '#9CA3AF')
        .width('100%')
        .padding(12)
        .backgroundColor('#F9FAFB')
        .borderRadius(8)
    }
  }

  @Builder
  FormInput(label: string, placeholder: string, value: string, onChange: (val: string) => void, type: InputType = InputType.Normal) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#6B7280')
        .width('100%')
        .margin({ bottom: 8 })
      
      TextInput({ text: value, placeholder: placeholder })
        .fontSize(16)
        .fontColor('#1F2937')
        .placeholderColor('#D1D5DB')
        .width('100%')
        .height(48)
        .padding({ left: 12, right: 12 })
        .backgroundColor('#F9FAFB')
        .borderRadius(8)
        .type(type)
        .onChange(onChange)
    }
  }

  addHobby() {
    if (this.newHobby.trim()) {
      if (!this.tempHobbies.includes(this.newHobby.trim())) {
        this.tempHobbies.push(this.newHobby.trim())
      }
    }
    this.isEditingHobby = false
    this.newHobby = ''
  }

  async selectFromGallery() {
    try {
      const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      
      const photoViewPicker = new photoAccessHelper.PhotoViewPicker();
      const photoSelectResult = await photoViewPicker.select(photoSelectOptions);
      
      if (photoSelectResult && photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        this.tempAvatar = photoSelectResult.photoUris[0];
      }
    } catch (err) {
      console.error(`PhotoViewPicker failed, code is ${err.code}, message is ${err.message}`);
      // promptAction.showToast({ message: '取消选择' });
    }
  }

  async saveProfile() {
    // 处理头像：如果是本地相册路径，复制到分布式目录
    if (this.tempAvatar.startsWith('file://') || this.tempAvatar.startsWith('datashare://')) {
       const distFileName = await DistributedFileUtil.copyToDistributedDir(this.tempAvatar)
       if (distFileName) {
         this.tempAvatar = distFileName
       }
    }

    // 1. 更新 userData 对象
    this.userData.nickname = this.tempNickname
    this.userData.bio = this.tempBio
    this.userData.phoneNumber = this.tempPhone
    this.userData.avatar = this.tempAvatar
    this.userData.hobbies = this.tempHobbies

    // 2. 写入数据库
    await UserRepository.saveUser(this.userData)

    promptAction.showToast({ message: '保存成功' })
    this.controller.close()
  }
}
