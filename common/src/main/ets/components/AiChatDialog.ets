import { BreakpointType } from '../utils/BreakpointSystem';
import { Constants } from '../constants/Constants';
import { ChatMessage, MessageRole, MessageType } from '../model/ChatData';
import { DeepSeekUtil, DeepSeekMessage } from '../utils/DeepSeekUtil';
import { ChatRepository } from '../db/ChatRepository';
import { PlanData } from '../model/PlanData';
import { PlanRepository } from '../db/PlanRepository';
import { HealthRepository } from '../db/HealthRepository';
import { promptAction } from '@kit.ArkUI';
import window from '@ohos.window';

interface ParsedPlan {
  title: string;
  description: string;
  totalWeeks: number;
  gradientColors: string[];
}

interface MarkdownBlock {
  type: string;
  content: string;
  num: number;
}

interface InlineSpan {
  text: string;
  bold: boolean;
  italic: boolean;
}

class ChatMessageSource implements IDataSource {
  private items: ChatMessage[] = [];
  private listeners: DataChangeListener[] = [];

  totalCount(): number {
    return this.items.length;
  }

  getData(index: number): ChatMessage {
    return this.items[index];
  }

  recent(count: number): ChatMessage[] {
    return this.items.slice(-count);
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (!this.listeners.includes(listener)) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index = this.listeners.indexOf(listener);
    if (index >= 0) {
      this.listeners.splice(index, 1);
    }
  }

  reset(items: ChatMessage[]): void {
    this.items = items;
    this.listeners.forEach((listener: DataChangeListener) => listener.onDataReloaded());
  }

  append(msg: ChatMessage): void {
    const index = this.items.length;
    this.items.push(msg);
    this.listeners.forEach((listener: DataChangeListener) => listener.onDataAdd(index));
  }

  remove(msg: ChatMessage): void {
    const index = this.items.indexOf(msg);
    if (index < 0) return;
    this.items.splice(index, 1);
    // 生成计划期间可能已追加新消息，重新计算后续消息的日期分隔线。
    if (index < this.items.length) {
      this.listeners.forEach((listener: DataChangeListener) => listener.onDataReloaded());
    } else {
      this.listeners.forEach((listener: DataChangeListener) => listener.onDataDelete(index));
    }
  }
}

@CustomDialog
export struct AiChatDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  private messages: ChatMessageSource = new ChatMessageSource()
  @State inputText: string = ''
  @State isStreaming: boolean = false
  @State streamingContent: string = ''
  @State keyboardHeight: number = 0

  // Initial context
  initialPrompt: string = ''
  autoGeneratePlan: boolean = false
  promptType: 'suggestion' | 'recommendation' | 'chat' = 'suggestion'

  scroller: Scroller = new Scroller()
  windowRef: window.Window | undefined = undefined

  // ===== Time helpers =====

  formatTime(timestamp: number): string {
    const date = new Date(timestamp);
    const h = date.getHours().toString().padStart(2, '0');
    const m = date.getMinutes().toString().padStart(2, '0');
    return `${h}:${m}`;
  }

  formatDateLabel(timestamp: number): string {
    const date = new Date(timestamp);
    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const msgDay = new Date(date.getFullYear(), date.getMonth(), date.getDate());
    const diff = today.getTime() - msgDay.getTime();
    if (diff === 0) return '今天';
    if (diff <= 86400000) return '昨天';
    return `${date.getMonth() + 1}月${date.getDate()}日`;
  }

  needDateSeparator(index: number): boolean {
    if (index === 0) return true;
    const prev = this.messages.getData(index - 1);
    const curr = this.messages.getData(index);
    const d1 = new Date(prev.timestamp);
    const d2 = new Date(curr.timestamp);
    return d1.getFullYear() !== d2.getFullYear() ||
      d1.getMonth() !== d2.getMonth() ||
      d1.getDate() !== d2.getDate();
  }

  // ===== Markdown parsing =====

  parseBlocks(text: string): MarkdownBlock[] {
    const lines = text.split('\n');
    const blocks: MarkdownBlock[] = [];
    for (let i = 0; i < lines.length; i++) {
      const trimmed = lines[i].trim();
      if (trimmed === '') continue;
      if (trimmed.startsWith('### ')) {
        blocks.push({ type: 'h3', content: trimmed.substring(4), num: 0 });
      } else if (trimmed.startsWith('## ')) {
        blocks.push({ type: 'h2', content: trimmed.substring(3), num: 0 });
      } else if (trimmed.startsWith('# ')) {
        blocks.push({ type: 'h1', content: trimmed.substring(2), num: 0 });
      } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        blocks.push({ type: 'bullet', content: trimmed.substring(2), num: 0 });
      } else if (/^\d+\.\s/.test(trimmed)) {
        const dotIdx = trimmed.indexOf('.');
        const num = parseInt(trimmed.substring(0, dotIdx));
        blocks.push({ type: 'numbered', content: trimmed.substring(dotIdx + 2), num: num });
      } else {
        blocks.push({ type: 'text', content: trimmed, num: 0 });
      }
    }
    return blocks;
  }

  parseSpans(text: string): InlineSpan[] {
    const spans: InlineSpan[] = [];
    let i = 0;
    let curr = '';
    while (i < text.length) {
      if (i + 1 < text.length && text[i] === '*' && text[i + 1] === '*') {
        if (curr.length > 0) {
          spans.push({ text: curr, bold: false, italic: false });
          curr = '';
        }
        const end = text.indexOf('**', i + 2);
        if (end >= 0) {
          spans.push({ text: text.substring(i + 2, end), bold: true, italic: false });
          i = end + 2;
        } else {
          curr += text[i];
          i++;
        }
      } else if (text[i] === '*') {
        if (curr.length > 0) {
          spans.push({ text: curr, bold: false, italic: false });
          curr = '';
        }
        const end = text.indexOf('*', i + 1);
        if (end >= 0) {
          spans.push({ text: text.substring(i + 1, end), bold: false, italic: true });
          i = end + 1;
        } else {
          curr += text[i];
          i++;
        }
      } else {
        curr += text[i];
        i++;
      }
    }
    if (curr.length > 0) {
      spans.push({ text: curr, bold: false, italic: false });
    }
    return spans;
  }

  // ===== Lifecycle =====

  async aboutToAppear() {
    this.messages.reset(await ChatRepository.getMessages());

    if (this.initialPrompt) {
      this.handleInitialPrompt();
    }

    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);

    // Keyboard avoidance
    try {
      this.windowRef = await window.getLastWindow(getContext(this));
      this.windowRef.on('keyboardHeightChange', (height: number) => {
        animateTo({ duration: 250, curve: Curve.EaseOut }, () => {
          this.keyboardHeight = px2vp(height);
        });
      });
    } catch (e) {
      console.error('Keyboard listener setup failed');
    }
  }

  aboutToDisappear() {
    try {
      if (this.windowRef) {
        this.windowRef.off('keyboardHeightChange');
      }
    } catch (e) {
      // Ignore cleanup errors
    }
  }

  // ===== Message handling =====

  private static readonly PLAN_KEYWORDS: string[] = [
    '生成运动计划', '生成计划', '制定计划', '制定运动计划',
    '推荐计划', '推荐运动计划', '帮我做个计划', '计划推荐',
    '运动方案', '健身计划', '训练计划', '瘦身计划', '减肥计划',
    '增肌计划', '距跑计划', '跑步计划'
  ];

  containsPlanKeyword(text: string): boolean {
    const lower = text.toLowerCase();
    for (const keyword of AiChatDialog.PLAN_KEYWORDS) {
      if (lower.includes(keyword)) return true;
    }
    // 正则匹配：生成/制定 + 任意内容 + 计划
    const regex = /(生成|制定)(.+)(计划)/;
    if (regex.test(lower)) return true;

    return false;
  }

  async handleInitialPrompt() {
    let userMsg: ChatMessage;
    if (this.promptType === 'recommendation') {
      userMsg = new ChatMessage(MessageRole.USER, this.initialPrompt);
    } else {
      userMsg = new ChatMessage(MessageRole.USER, `关于这条建议："${this.initialPrompt}"，我想了解更多。`);
    }

    if (this.messages.recent(1)[0]?.content === userMsg.content) {
      return;
    }

    await this.addMessage(userMsg);
    await this.streamAIResponse([new DeepSeekMessage('user', userMsg.content)]);

    if (this.autoGeneratePlan) {
      await this.tryGeneratePlanCard(this.initialPrompt);
    }
  }

  async tryGeneratePlanCard(context: string) {
    const hintMsg = new ChatMessage(MessageRole.ASSISTANT, '正在为您生成专属计划...');
    await this.addMessage(hintMsg);

    try {
      const planJson = await DeepSeekUtil.generatePlan(context);
      JSON.parse(planJson);
      // 移除提示消息，替换为计划卡片
      this.messages.remove(hintMsg);
      const planMsg = new ChatMessage(MessageRole.ASSISTANT, '为您生成了专属计划：', MessageType.PLAN_CARD);
      planMsg.planData = planJson;
      await this.addMessage(planMsg);
    } catch (e) {
      console.error('Plan generation failed', JSON.stringify(e));
      // 移除提示消息，替换为错误信息
      this.messages.remove(hintMsg);
      const errorMsg = new ChatMessage(MessageRole.ASSISTANT, '抱歉，计划生成失败了，请您重新描述需求再试一次。');
      await this.addMessage(errorMsg);
    }
  }

  async sendMessage() {
    if (this.inputText.trim() === '' || this.isStreaming) return;

    const content = this.inputText;
    this.inputText = '';
    const shouldGeneratePlan = this.containsPlanKeyword(content);

    const userMsg = new ChatMessage(MessageRole.USER, content);
    await this.addMessage(userMsg);

    const history = this.messages.recent(5).map((m: ChatMessage) => new DeepSeekMessage(m.role as string, m.content));
    
    // 如果包含"健康指数"关键字，附加真实健康数据
    if (content.includes('健康指数') || content.includes('健康') || content.includes('运动')) {
      try {
        const healthContext = await HealthRepository.getHealthContextForAI();
        const healthInfo = `\n\n[系统附加上下文] ${healthContext}\n请结合以上数据分析用户的健康状况并给出建议。`;

        if (history.length > 0) {
          // 将健康数据附加到最后一条用户消息中发送给AI（不显示在界面气泡中）
          history[history.length - 1].content += healthInfo;
        }
      } catch (e) {
        // 获取健康数据失败时静默忽略，不影响对话
      }
    }

    await this.streamAIResponse(history);

    // 检测到计划关键字 → 自动生成计划卡片
    if (shouldGeneratePlan) {
      await this.tryGeneratePlanCard(content);
    }
  }

  streamAIResponse(history: DeepSeekMessage[]): Promise<void> {
    return new Promise<void>((resolve) => {
      this.isStreaming = true;
      this.streamingContent = '';

      setTimeout(() => {
        this.scroller.scrollEdge(Edge.Bottom);
      }, 50);

      DeepSeekUtil.chatStream(
        history,
        (token: string) => {
          this.streamingContent += token;
          this.scroller.scrollEdge(Edge.Bottom);
        },
        () => {
          const finalContent = this.streamingContent;
          const aiMsg = new ChatMessage(MessageRole.ASSISTANT, finalContent);
          this.messages.append(aiMsg);
          ChatRepository.addMessage(aiMsg);
          this.streamingContent = '';
          this.isStreaming = false;
          setTimeout(() => {
            this.scroller.scrollEdge(Edge.Bottom);
          }, 50);
          resolve();
        },
        (err: string) => {
          const errMsg = new ChatMessage(MessageRole.ASSISTANT, err);
          this.messages.append(errMsg);
          ChatRepository.addMessage(errMsg);
          this.streamingContent = '';
          this.isStreaming = false;
          resolve();
        }
      );
    });
  }

  async addMessage(msg: ChatMessage) {
    this.messages.append(msg);
    await ChatRepository.addMessage(msg);
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 50);
  }

  async joinPlan(planJson: string) {
    try {
      const rawPlan = JSON.parse(planJson) as ParsedPlan;
      const plan = new PlanData();
      plan.title = rawPlan.title;
      plan.description = rawPlan.description;
      plan.totalWeeks = rawPlan.totalWeeks;
      if (rawPlan.gradientColors && rawPlan.gradientColors.length >= 2) {
        plan.gradientColors = [rawPlan.gradientColors[0], rawPlan.gradientColors[1]];
      } else {
        plan.gradientColors = ['#14B8A6', '#10B981'];
      }
      await PlanRepository.joinPlan(plan);
      promptAction.showToast({ message: '已成功加入计划！' });
      this.controller.close();
    } catch (e) {
      promptAction.showToast({ message: '加入计划失败，数据格式错误' });
    }
  }

  async clearHistory() {
    await ChatRepository.clearHistory();
    this.messages.reset([]);
    promptAction.showToast({ message: '聊天记录已清空' });
  }

  // ===== UI Build =====

  build() {
    Column() {
      // Safe Area Spacer for Phone
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Blank().height(38)
      }

      // Header
      Row() {
        Text('AI 健康助手')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')

        Blank()

        Text('🗑')
          .fontSize(18)
          .fontColor('#9CA3AF')
          .margin({ right: 16 })
          .onClick(() => {
            this.clearHistory();
          })

        Text('✕')
          .fontSize(24)
          .fontColor('#9CA3AF')
          .onClick(() => {
            this.controller.close();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 12 })
      .border({ width: { bottom: 1 }, color: '#F3F4F6' })

      // Chat Area
      List({ scroller: this.scroller }) {
        LazyForEach(this.messages, (msg: ChatMessage, index: number) => {
          ListItem() {
            Column() {
              // Date separator
              if (this.needDateSeparator(index)) {
                Row() {
                  Divider().layoutWeight(1).color('#E5E7EB').strokeWidth(0.5)
                  Text(this.formatDateLabel(msg.timestamp))
                    .fontSize(11)
                    .fontColor('#9CA3AF')
                    .margin({ left: 12, right: 12 })
                  Divider().layoutWeight(1).color('#E5E7EB').strokeWidth(0.5)
                }
                .width('100%')
                .padding({ top: 12, bottom: 8, left: 32, right: 32 })
              }
              this.MessageBubble(msg)
            }
          }
        }, (msg: ChatMessage, index: number) => `${msg.id}_${index}`)

        // Streaming bubble
        if (this.isStreaming) {
          ListItem() {
            this.StreamingBubble()
          }
        }
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ bottom: 8 })
      .listDirection(Axis.Vertical)
      .edgeEffect(EdgeEffect.Spring)

      // Input Area
      Row() {
        TextInput({ text: this.inputText, placeholder: '问点什么...' })
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F3F4F6')
          .borderRadius(20)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.inputText = value;
          })
          .onSubmit(() => {
            this.sendMessage();
          })

        Button('发送')
          .width(60)
          .height(36)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor(this.isStreaming ? '#9CA3AF' : '#14B8A6')
          .borderRadius(18)
          .margin({ left: 12 })
          .enabled(!this.isStreaming)
          .onClick(() => {
            this.sendMessage();
          })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .border({ width: { top: 1 }, color: '#F3F4F6' })
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 500 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 600 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
    .padding({ bottom: this.currentBreakpoint === BreakpointType.LG ? this.keyboardHeight : 0 })
  }

  @Builder
  StreamingBubble() {
    Row() {
      Stack({ alignContent: Alignment.Center }) {
        Text('✨')
          .fontSize(16)
      }
      .width(32)
      .height(32)
      .borderRadius(16)
      .backgroundColor('#F0FDFA')
      .margin({ left: 16, top: 8 })

      Column() {
        if (this.streamingContent.length > 0) {
          Column({ space: 3 }) {
            ForEach(this.parseBlocks(this.streamingContent), (block: MarkdownBlock, bIdx: number) => {
              this.MdBlockBuilder(block)
            }, (block: MarkdownBlock, bIdx: number) => `sb_${bIdx}_${block.content.length}`)
          }
          .alignItems(HorizontalAlign.Start)

          // Streaming cursor
          Text('▍')
            .fontSize(14)
            .fontColor('#14B8A6')
            .margin({ top: 2 })
        } else {
          Row({ space: 6 }) {
            Text('●').fontSize(8).fontColor('#9CA3AF')
            Text('●').fontSize(8).fontColor('#B0B0B0')
            Text('●').fontSize(8).fontColor('#C0C0C0')
          }
          .padding({ top: 4, bottom: 4 })
        }
      }
      .padding(12)
      .backgroundColor('#F3F4F6')
      .borderRadius({ topLeft: 4, topRight: 16, bottomLeft: 16, bottomRight: 16 })
      .margin({ left: 8, top: 8 })
      .constraintSize({ maxWidth: '75%' })

      Blank()
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  MessageBubble(msg: ChatMessage) {
    Column() {
      if (msg.role === MessageRole.USER) {
        // User message
        Column() {
          Row() {
            Blank()
            Text(msg.content)
              .fontSize(14)
              .fontColor(Color.White)
              .padding(12)
              .backgroundColor('#14B8A6')
              .borderRadius({ topLeft: 16, topRight: 4, bottomLeft: 16, bottomRight: 16 })
              .constraintSize({ maxWidth: '75%' })
          }
          .width('100%')
          .padding({ right: 16 })

          Row() {
            Blank()
            Text(this.formatTime(msg.timestamp))
              .fontSize(10)
              .fontColor('#C0C0C0')
              .margin({ right: 16, top: 3 })
          }
          .width('100%')
        }
        .margin({ top: 8 })
      } else {
        // AI message
        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Text('✨')
              .fontSize(16)
          }
          .width(32)
          .height(32)
          .borderRadius(16)
          .backgroundColor('#F0FDFA')
          .margin({ left: 16, top: 8 })

          if (msg.type === MessageType.PLAN_CARD && msg.planData) {
            Column() {
              AiPlanCardComponent({
                planJson: msg.planData,
                onJoinPlan: (json: string) => {
                  this.joinPlan(json);
                }
              })
              Text(this.formatTime(msg.timestamp))
                .fontSize(10)
                .fontColor('#C0C0C0')
                .margin({ left: 8, top: 3 })
            }
            .alignItems(HorizontalAlign.Start)
          } else {
            Column() {
              Column({ space: 3 }) {
                ForEach(this.parseBlocks(msg.content), (block: MarkdownBlock, bIdx: number) => {
                  this.MdBlockBuilder(block)
                }, (block: MarkdownBlock, bIdx: number) => `mb_${msg.id}_${bIdx}`)
              }
              .alignItems(HorizontalAlign.Start)
              .padding(12)
              .backgroundColor('#F3F4F6')
              .borderRadius({ topLeft: 4, topRight: 16, bottomLeft: 16, bottomRight: 16 })
              .constraintSize({ maxWidth: '75%' })

              Text(this.formatTime(msg.timestamp))
                .fontSize(10)
                .fontColor('#C0C0C0')
                .margin({ top: 3 })
            }
            .margin({ left: 8, top: 8 })
            .alignItems(HorizontalAlign.Start)
          }
          Blank()
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
      }
    }
  }

  @Builder
  MdBlockBuilder(block: MarkdownBlock) {
    if (block.type === 'h1' || block.type === 'h2' || block.type === 'h3') {
      Text() {
        ForEach(this.parseSpans(block.content), (span: InlineSpan, si: number) => {
          Span(span.text)
            .fontWeight(FontWeight.Bold)
            .fontStyle(span.italic ? FontStyle.Italic : FontStyle.Normal)
        }, (span: InlineSpan, si: number) => `sp_${si}_${span.text.length}`)
      }
      .fontSize(block.type === 'h1' ? 18 : (block.type === 'h2' ? 16 : 15))
      .fontColor('#1F2937')
      .margin({ top: 4, bottom: 2 })
    } else if (block.type === 'bullet') {
      Row() {
        Text('•')
          .fontSize(14)
          .fontColor('#14B8A6')
          .margin({ right: 6, top: 1 })
        Text() {
          ForEach(this.parseSpans(block.content), (span: InlineSpan, si: number) => {
            Span(span.text)
              .fontWeight(span.bold ? FontWeight.Bold : FontWeight.Normal)
              .fontStyle(span.italic ? FontStyle.Italic : FontStyle.Normal)
          }, (span: InlineSpan, si: number) => `sp_${si}_${span.text.length}`)
        }
        .fontSize(14)
        .fontColor('#1F2937')
        .layoutWeight(1)
      }
      .alignItems(VerticalAlign.Top)
    } else if (block.type === 'numbered') {
      Row() {
        Text(`${block.num}.`)
          .fontSize(14)
          .fontColor('#14B8A6')
          .margin({ right: 6, top: 1 })
        Text() {
          ForEach(this.parseSpans(block.content), (span: InlineSpan, si: number) => {
            Span(span.text)
              .fontWeight(span.bold ? FontWeight.Bold : FontWeight.Normal)
              .fontStyle(span.italic ? FontStyle.Italic : FontStyle.Normal)
          }, (span: InlineSpan, si: number) => `sp_${si}_${span.text.length}`)
        }
        .fontSize(14)
        .fontColor('#1F2937')
        .layoutWeight(1)
      }
      .alignItems(VerticalAlign.Top)
    } else {
      Text() {
        ForEach(this.parseSpans(block.content), (span: InlineSpan, si: number) => {
          Span(span.text)
            .fontWeight(span.bold ? FontWeight.Bold : FontWeight.Normal)
            .fontStyle(span.italic ? FontStyle.Italic : FontStyle.Normal)
        }, (span: InlineSpan, si: number) => `sp_${si}_${span.text.length}`)
      }
      .fontSize(14)
      .fontColor('#1F2937')
    }
  }
}

@Component
struct AiPlanCardComponent {
  @Prop planJson: string
  @State parsedPlan: ParsedPlan | null = null
  @State parseError: boolean = false
  
  onJoinPlan: (json: string) => void = () => {}

  aboutToAppear() {
    try {
      this.parsedPlan = JSON.parse(this.planJson) as ParsedPlan
    } catch (e) {
      this.parseError = true
    }
  }

  build() {
    Column() {
      if (this.parseError || !this.parsedPlan) {
        Text('计划数据解析错误')
          .fontSize(12)
          .fontColor('#EF4444')
      } else {
        Column() {
          Text('📅 推荐计划')
            .fontSize(12)
            .fontColor('#14B8A6')
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 4 })

          Text(this.parsedPlan.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')

          Text(this.parsedPlan.description)
            .fontSize(12)
            .fontColor('#6B7280')
            .margin({ top: 4, bottom: 8 })

          Row() {
            Text(`${this.parsedPlan.totalWeeks}周`)
              .fontSize(12)
              .fontColor('#4B5563')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor('#F3F4F6')
              .borderRadius(4)
            
            Blank()
            
            Button('加入计划')
              .height(28)
              .fontSize(12)
              .backgroundColor('#14B8A6')
              .onClick(() => {
                this.onJoinPlan(this.planJson)
              })
          }
          .width('100%')
          .margin({ top: 8 })
        }
        .width(240)
        .padding(12)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
        .border({ width: 1, color: '#E5E7EB' })
      }
    }
    .margin({ left: 8, top: 8 })
  }
}
