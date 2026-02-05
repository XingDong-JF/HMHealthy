import { Constants } from '../constants/Constants';
import { Daily, DailyResponse, Realtime, RealtimeResponse, Skycon, Temperature, LifeIndex } from '../model/WeatherModel';
import { WeatherApi } from '../api/WeatherApi';
import { PermissionUtil } from '../utils/PermissionUtil';
import { LocationUtil } from '../utils/LocationUtil';
import common from '@ohos.app.ability.common';
import { WeatherData } from '../model/WeatherData';
import { SkyUtil } from '../utils/SkyUtil';
import { BreakpointType } from '../utils/BreakpointSystem';

@CustomDialog
export struct WeatherDetailDialog {
  controller: CustomDialogController
  @Prop dailyWeather: Daily | null;
  @Prop currentAddress: string;
  @Prop currentSkycon: string; // 接收当前天气代码用于设置背景
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('未来7天天气预报')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White) // 背景是深色图片，文字改为白色
        
        Blank()
        
        Text('关闭')
          .fontSize(14)
          .fontColor(Color.White)
          .opacity(0.8)
          .onClick(() => {
            this.controller.close()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      // 地址显示
      Row() {
        Text('📍 ' + this.currentAddress)
          .fontSize(14)
          .fontColor(Color.White)
          .opacity(0.9)
      }
      .width('100%')
      .padding({ left: 16, bottom: 16 })

      Scroll() {
        Column() {
          // 生活指数 (如果有)
          if (this.dailyWeather && this.dailyWeather.life_index) {
            GridRow({
              columns: { sm: 2, md: 4, lg: 4 },
              gutter: 12
            }) {
              this.LifeIndexItem($r('app.media.ic_coldrisk'), '感冒指数', this.dailyWeather.life_index.coldRisk[0]?.desc)
              this.LifeIndexItem($r('app.media.ic_carwashing'), '洗车指数', this.dailyWeather.life_index.carWashing[0]?.desc)
              this.LifeIndexItem($r('app.media.ic_ultraviolet'), '紫外线', this.dailyWeather.life_index.ultraviolet[0]?.desc)
              this.LifeIndexItem($r('app.media.ic_dressing'), '穿衣指数', this.dailyWeather.life_index.dressing[0]?.desc)
            }
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 16 })
          }

          // 天气列表
          List() {
            if (this.dailyWeather && this.dailyWeather.skycon) {
              ForEach(this.dailyWeather.skycon, (item: Skycon, index: number) => {
                ListItem() {
                  Row() {
                    // 日期
                    Text(this.formatDate(item.date))
                      .width('25%')
                      .fontSize(14)
                      .fontColor(Color.White)
                    
                    // 图标
                    Image(SkyUtil.getIcon(item.value))
                      .width(24)
                      .height(24)
                      .objectFit(ImageFit.Contain)
                    
                    // 天气状况
                    Text(SkyUtil.getDesc(item.value))
                      .width('30%')
                      .fontSize(14)
                      .textAlign(TextAlign.Center)
                      .fontColor(Color.White)
                    
                    // 温度范围
                    if (this.dailyWeather && this.dailyWeather.temperature && this.dailyWeather.temperature[index]) {
                      Text(`${Math.round(this.dailyWeather.temperature[index].min)}° / ${Math.round(this.dailyWeather.temperature[index].max)}°`)
                        .width('30%')
                        .fontSize(14)
                        .textAlign(TextAlign.End)
                        .fontColor(Color.White)
                    }
                  }
                  .width('100%')
                  .padding({ top: 12, bottom: 12 })
                  .border({ width: { bottom: 0.5 }, color: 'rgba(255, 255, 255, 0.2)' }) // 分割线透明度调整
                }
              })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
      }
      .width('100%')
      .layoutWeight(1) // 占满剩余高度
    }
    .backgroundImage(SkyUtil.getBg(this.currentSkycon)) // 使用天气背景图
    .backgroundImageSize(ImageSize.Cover)
    .borderRadius(16)
    .width(this.currentBreakpoint === BreakpointType.LG ? '50%' : '90%') // 弹窗宽度适配
    .height(this.currentBreakpoint === BreakpointType.LG ? '60%' : '70%') // 弹窗高度适配
  }

  @Builder
  LifeIndexItem(icon: Resource, title: string, desc: string) {
    GridCol() {
      Row() {
        Image(icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
        
        Column() {
          Text(title)
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.7)') // 文字颜色调整
          Text(desc)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White) // 文字颜色调整
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 8 })
      }
      .width('100%')
      .padding(8)
      .backgroundColor('rgba(255, 255, 255, 0.2)') // 半透明背景
      .borderRadius(8)
      .backdropBlur(10) // 毛玻璃效果
    }
  }

  private formatDate(dateStr: string): string {
    const date = new Date(dateStr);
    const today = new Date();
    
    if (date.getDate() === today.getDate() && date.getMonth() === today.getMonth()) {
      return '今天';
    }
    
    return `${date.getMonth() + 1}/${date.getDate()}`;
  }
}
