import http from '@ohos.net.http';
import util from '@ohos.util';

export class DeepSeekMessage {
  role: string;
  content: string;

  constructor(role: string, content: string) {
    this.role = role;
    this.content = content;
  }
}

interface DeepSeekChoiceMessage {
  content: string;
}

interface DeepSeekChoice {
  message: DeepSeekChoiceMessage;
}

interface DeepSeekResponse {
  choices: DeepSeekChoice[];
}

interface StreamDelta {
  content?: string;
}

interface StreamChoice {
  delta: StreamDelta;
  finish_reason: string | null;
}

interface StreamChunk {
  choices: StreamChoice[];
}

export class DeepSeekUtil {
  private static readonly BASE_URL = 'https://api.deepseek.com/chat/completions';
  private static readonly API_KEY = 'sk-9fcae40b934e46f8a385a23c56521a43';
  private static readonly MODEL = 'deepseek-chat';

  /**
   * 发送聊天请求
   */
  static async chat(messages: DeepSeekMessage[]): Promise<string> {
    const httpRequest = http.createHttp();
    
    try {
      const response = await httpRequest.request(
        DeepSeekUtil.BASE_URL,
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${DeepSeekUtil.API_KEY}`
          },
          extraData: JSON.stringify({
            model: DeepSeekUtil.MODEL,
            messages: messages,
            temperature: 0.7
          }),
          readTimeout: 30000,
          connectTimeout: 30000
        }
      );

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as DeepSeekResponse;
        if (result.choices && result.choices.length > 0) {
          return result.choices[0].message.content;
        }
      }
      console.error(`DeepSeek API Error: ${response.responseCode} - ${response.result}`);
      return '抱歉，我现在无法连接到服务器，请稍后再试。';
    } catch (err) {
      console.error(`DeepSeek Request Failed: ${JSON.stringify(err)}`);
      return '网络请求失败，请检查您的网络连接。';
    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * 流式聊天请求
   */
  static chatStream(
    messages: DeepSeekMessage[],
    onToken: (token: string) => void,
    onDone: () => void,
    onError: (err: string) => void
  ): void {
    const httpRequest = http.createHttp();
    let sseBuffer = '';
    let hasError = false;
    const textDecoder = util.TextDecoder.create('utf-8');

    httpRequest.on('dataReceive', (data: ArrayBuffer) => {
      if (hasError) return;
      try {
        const text = textDecoder.decodeWithStream(new Uint8Array(data), { stream: true });
        sseBuffer += text;
        const parts = sseBuffer.split('\n');
        sseBuffer = parts[parts.length - 1];
        for (let i = 0; i < parts.length - 1; i++) {
          const line = parts[i].trim();
          if (line.startsWith('data: ')) {
            const jsonStr = line.substring(6).trim();
            if (jsonStr === '[DONE]') continue;
            try {
              const chunk = JSON.parse(jsonStr) as StreamChunk;
              if (chunk.choices && chunk.choices.length > 0) {
                const delta = chunk.choices[0].delta;
                if (delta && delta.content) {
                  onToken(delta.content);
                }
              }
            } catch (_e) { /* skip malformed chunk */ }
          }
        }
      } catch (_e) { /* skip decode error */ }
    });

    httpRequest.on('dataEnd', () => {
      if (!hasError) {
        onDone();
      }
      httpRequest.off('dataReceive');
      httpRequest.off('dataEnd');
      httpRequest.destroy();
    });

    httpRequest.requestInStream(
      DeepSeekUtil.BASE_URL,
      {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${DeepSeekUtil.API_KEY}`
        },
        extraData: JSON.stringify({
          model: DeepSeekUtil.MODEL,
          messages: messages,
          stream: true,
          temperature: 0.7
        }),
        readTimeout: 60000,
        connectTimeout: 30000
      }
    ).then((code: number) => {
      if (code !== 200) {
        hasError = true;
        onError('服务器连接失败，请稍后重试');
        httpRequest.off('dataReceive');
        httpRequest.off('dataEnd');
        httpRequest.destroy();
      }
    }).catch((_err: Error) => {
      hasError = true;
      onError('网络请求失败，请检查网络连接');
      httpRequest.off('dataReceive');
      httpRequest.off('dataEnd');
      httpRequest.destroy();
    });
  }

  /**
   * 生成运动建议 (Home 1.1)
   * @param weather 天气描述
   * @param temp 温度
   * @param airQuality 空气质量描述
   * @param healthContext 可选的健康评分上下文（来自 HealthRepository）
   */
  static async generateSuggestion(weather: string, temp: number, airQuality: string,
    healthContext?: string): Promise<string> {
    let prompt = `根据当前天气(${weather}, ${temp}°C, 空气质量${airQuality})`;
    if (healthContext) {
      prompt += `，结合用户健康状况(${healthContext})`;
    }
    prompt += '，生成一条20字以内的运动健康建议。语气亲切。';
    return await DeepSeekUtil.chat([new DeepSeekMessage('user', prompt)]);
  }

  /**
   * 从AI返回中提取纯JSON字符串（去除markdown代码块等包裹）
   */
  static extractJson(raw: string): string {
    let cleaned = raw.trim();
    // 移除 ```json ... ``` 或 ``` ... ``` 包裹
    const codeBlockMatch = cleaned.match(/```(?:json)?\s*([\s\S]*?)```/);
    if (codeBlockMatch && codeBlockMatch[1]) {
      cleaned = codeBlockMatch[1].trim();
    }
    // 尝试提取第一个 { ... } 对象
    const braceStart = cleaned.indexOf('{');
    const braceEnd = cleaned.lastIndexOf('}');
    if (braceStart >= 0 && braceEnd > braceStart) {
      cleaned = cleaned.substring(braceStart, braceEnd + 1);
    }
    return cleaned;
  }

  /**
   * 生成详细计划 (Home 1.2)
   * 返回 JSON 格式
   */
  static async generatePlan(context: string): Promise<string> {
    const prompt = `基于以下内容："${context}"，请生成一个具体的运动计划。
你必须且只能返回纯JSON对象，禁止出现任何markdown标记、代码块标记、解释文字。
直接输出如下格式（无多余字符）：
{"title":"计划名称","description":"简短描述","totalWeeks":4,"gradientColors":["#14B8A6","#10B981"]}
其中 totalWeeks 为1-12的整数，gradientColors 为两个十六进制颜色值。`;

    const raw = await DeepSeekUtil.chat([
      new DeepSeekMessage('system', '你是一个只输出纯JSON的助手，不要输出任何markdown标记或额外文字。'),
      new DeepSeekMessage('user', prompt)
    ]);
    return DeepSeekUtil.extractJson(raw);
  }
  
  /**
   * 生成周报 (Profile 4)
   * @param stats 本周运动统计
   * @param healthTrend 可选的健康趋势数据
   */
  static async generateWeeklyReport(stats: string, healthTrend?: string): Promise<string> {
    let prompt = `根据以下用户本周运动数据：${stats}。`;
    if (healthTrend) {
      prompt += `本周健康指数趋势：${healthTrend}。`;
    }
    prompt += '生成一份简短的周度健康报告，包含鼓励和下周建议。100字以内。';
    return await DeepSeekUtil.chat([new DeepSeekMessage('user', prompt)]);
  }
}
