import { Constants } from '../constants/Constants';
import { BreakpointType } from '../utils/BreakpointSystem';
import { DeepSeekUtil } from '../utils/DeepSeekUtil';
import { PlanRepository } from '../db/PlanRepository';
import { HealthRepository } from '../db/HealthRepository';

@CustomDialog
export struct WeeklyReportDialog {
  controller: CustomDialogController;
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM;
  @State reportContent: string = '';
  @State isLoading: boolean = true;

  async aboutToAppear() {
    this.generateReport();
  }

  async generateReport() {
    try {
      this.isLoading = true;
      const stats = await PlanRepository.getWeeklyStats();
      // 获取7天健康趋势数据
      let healthTrendStr: string | undefined = undefined;
      try {
        const trend = await HealthRepository.getHealthTrend(7);
        if (trend.snapshots.length > 0) {
          const scores = trend.snapshots.map((s) => `${s.date}:${s.totalScore}分`).join(', ');
          healthTrendStr = `本周健康评分趋势[${scores}], 平均${trend.avgScore}分, 趋势${trend.scoreTrend > 0 ? '上升' : trend.scoreTrend < 0 ? '下降' : '持平'}`;
        }
      } catch (e) {
        // 健康趋势获取失败不影响报告生成
      }
      this.reportContent = await DeepSeekUtil.generateWeeklyReport(stats, healthTrendStr);
    } catch (error) {
      console.error('Failed to generate weekly report:', JSON.stringify(error));
      this.reportContent = '生成报告失败，请稍后重试。';
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('周度健康报告')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        
        Blank()
        
        Text('×')
          .fontSize(28)
          .fontColor('#9CA3AF')
          .onClick(() => {
            this.controller.close();
          })
      }
      .width('100%')
      .padding({ top: 16, bottom: 16 })

      Divider()

      // Content
      Scroll() {
        Column() {
          if (this.isLoading) {
            LoadingProgress()
              .width(48)
              .height(48)
              .color('#10B981')
              .margin({ top: 48 })
            
            Text('AI正在为您生成专属周报...')
              .fontSize(14)
              .fontColor('#6B7280')
              .margin({ top: 16 })
          } else {
            Text(this.reportContent)
              .fontSize(16)
              .fontColor('#374151')
              .lineHeight(28)
              .width('100%')
          }
        }
        .width('100%')
        .padding({ top: 16, bottom: 16 })
        .alignItems(HorizontalAlign.Center)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)

      // Footer
      Button('我知道了')
        .width('100%')
        .backgroundColor('#10B981')
        .onClick(() => {
          this.controller.close();
        })
        .margin({ top: 8 })

    }
    .width(this.currentBreakpoint === BreakpointType.LG ? '500vp' : '90%')
    .height('80%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
  }
}
