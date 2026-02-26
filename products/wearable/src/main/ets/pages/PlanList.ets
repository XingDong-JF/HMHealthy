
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
    await this.refreshPlans();

    // 监听分布式同步：手机端新建计划后自动刷新
    PlanRepository.onDataChange(() => {
      this.refreshPlans();
    });
  }

  async refreshPlans() {
    this.isLoading = true;
    const allPlans = await PlanRepository.getUserPlans(PlanStatus.IN_PROGRESS);
    
    if (allPlans.length === 0) {
      // 无同步计划时，创建默认计划并写入数据库，确保打卡时 planId 有效
      await this.initDefaultPlans();
      this.plans = await PlanRepository.getUserPlans(PlanStatus.IN_PROGRESS);
    } else {
      this.plans = allPlans;
    }
    this.isLoading = false;
  }

  async initDefaultPlans(): Promise<void> {
    const plan1 = new PlanData();
    plan1.title = 'HIIT燃脂';
    plan1.description = '高强度间歇训练';
    plan1.totalWeeks = 1;
    plan1.gradientColors = ['#EF4444', '#EF4444'];
    await PlanRepository.joinPlan(plan1);

    const plan2 = new PlanData();
    plan2.title = '晨间瑜伽';
    plan2.description = '身心放松训练';
    plan2.totalWeeks = 2;
    plan2.gradientColors = ['#8B5CF6', '#8B5CF6'];
    await PlanRepository.joinPlan(plan2);

    const plan3 = new PlanData();
    plan3.title = '5公里跑';
    plan3.description = '忠距离跑步训练';
    plan3.totalWeeks = 4;
    plan3.gradientColors = ['#10B981', '#10B981'];
    await PlanRepository.joinPlan(plan3);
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
