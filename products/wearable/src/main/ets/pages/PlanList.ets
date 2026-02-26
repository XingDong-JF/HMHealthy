
import {
  PlanRepository,
  PlanData,
  PlanStatus
} from '@ohos/common';
import router from '@ohos.router';
import { ArcList, ArcListAttribute, ArcListItemAttribute, ArcListItem } from '@kit.ArkUI';

@Entry
@Component
struct PlanList {
  @State plans: PlanData[] = [];
  @State isLoading: boolean = true;

  async aboutToAppear() {
    this.refreshPlans();
  }

  async refreshPlans() {
    this.isLoading = true;
    const allPlans = await PlanRepository.getUserPlans(PlanStatus.IN_PROGRESS);
    
    if (allPlans.length === 0) {
      this.plans = [
        this.createMockPlan('1', 'HIIT燃脂', '🔥', '#EF4444'),
        this.createMockPlan('2', '晨间瑜伽', '🧘‍♀️', '#8B5CF6'),
        this.createMockPlan('3', '5公里跑', '🏃', '#10B981'),
      ];
    } else {
      this.plans = allPlans;
    }
    this.isLoading = false;
  }

  createMockPlan(id: string, title: string, icon: string, color: string): PlanData {
    const p = new PlanData();
    p.id = id;
    p.title = title;
    p.icon = icon;
    p.duration = '20';
    p.gradientColors = [color, color];
    return p;
  }

  build() {
    Stack() {
      // 全黑背景
      Rect().width('100%').height('100%').fill(Color.Black)

      if (this.isLoading) {
        LoadingProgress().color(Color.White)
      } else {
        // 使用 ArcList 替代普通 List
        ArcList({ initialIndex: 0 }) {
          // 顶部标题
          ArcListItem() { 
             Text('选择计划')
               .fontSize(14)
               .fontColor('#9CA3AF')
               .width('100%')
               .textAlign(TextAlign.Center)
               .padding({ top: 10, bottom: 4 })
          }

          ForEach(this.plans, (plan: PlanData, index: number) => {
            ArcListItem() {
              this.CompactCard(plan)
            }
          })
          
          // 底部占位
          ArcListItem() { Column().height(40) }
        }
        .width('100%')
        .height('100%')
      }
    }
  }

  @Builder
  CompactCard(plan: PlanData) {
    Row() {
      // 图标背景
      Stack({ alignContent: Alignment.Center }) {
        Circle({ width: 40, height: 40 })
          .fill(plan.gradientColors ? plan.gradientColors[0] : '#333')
          .opacity(0.2)
        Text(plan.icon).fontSize(20)
      }
      .margin({ right: 12 })

      // 文本信息
      Column() {
        Text(plan.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .maxLines(1)
        
        Text(`${plan.duration} 分钟`)
          .fontSize(12)
          .fontColor('rgba(255,255,255,0.6)')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 箭头
      Text('GO')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor(plan.gradientColors ? plan.gradientColors[0] : '#10B981')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .backgroundColor('rgba(255,255,255,0.1)')
        .borderRadius(12)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12, left: 24, right: 24 }) // 增加左右内边距适配圆形
    .onClick(() => {
      router.pushUrl({
        url: 'pages/Training',
        params: {
          planId: plan.id,
          planTitle: plan.title,
          planIcon: plan.icon,
          themeColor: plan.gradientColors ? plan.gradientColors[0] : '#333'
        }
      });
    })
  }
}
