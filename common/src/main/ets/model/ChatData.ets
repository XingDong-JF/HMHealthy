
export enum MessageRole {
  USER = 'user',
  ASSISTANT = 'assistant',
  SYSTEM = 'system'
}

export enum MessageType {
  TEXT = 0,
  PLAN_CARD = 1
}

export class ChatMessage {
  id: string = ''
  role: MessageRole = MessageRole.USER
  content: string = ''
  type: MessageType = MessageType.TEXT
  timestamp: number = 0
  planData?: string = '' // JSON string for plan data if type is PLAN_CARD

  constructor(role: MessageRole, content: string, type: MessageType = MessageType.TEXT) {
    this.id = `${Date.now()}_${Math.floor(Math.random() * 1000)}`
    this.role = role
    this.content = content
    this.type = type
    this.timestamp = Date.now()
  }
}
