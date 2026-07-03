import { HttpUtil, ApiResponse } from '../util/HttpUtil';
import { ChatMessage, MessageListResponse } from '../model/Message';

export class ChatRepository {
  private static instance: ChatRepository | null = null;

  private constructor() {}

  static getInstance(): ChatRepository {
    if (!ChatRepository.instance) {
      ChatRepository.instance = new ChatRepository();
    }
    return ChatRepository.instance;
  }

  async getMessages(): Promise<MessageListResponse> {
    const params = new Map<string, number>();
    params.set('page', 1);
    return await HttpUtil.get<MessageListResponse>('/chat-room/more', params);
  }

  async getMoreMessages(oId: string): Promise<MessageListResponse> {
    const params = new Map<string, string | number>();
    params.set('oId', oId);
    params.set('mode', 1);
    params.set('size', 20);
    return await HttpUtil.get<MessageListResponse>('/chat-room/getMessage', params);
  }

  async sendMessage(content: string): Promise<ApiResponse> {
    const params = new Map<string, string>();
    params.set('content', content);
    return await HttpUtil.post<ApiResponse>('/chat-room/send', params);
  }
}
