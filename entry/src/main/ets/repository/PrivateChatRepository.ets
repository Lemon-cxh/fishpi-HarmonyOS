import { HttpUtil, ApiResponse } from '../util/HttpUtil';
import { PrivateChatListResponse, PrivateMessageListResponse } from '../model/PrivateChat';

export class PrivateChatRepository {
  private static instance: PrivateChatRepository | null = null;

  private constructor() {}

  static getInstance(): PrivateChatRepository {
    if (!PrivateChatRepository.instance) {
      PrivateChatRepository.instance = new PrivateChatRepository();
    }
    return PrivateChatRepository.instance;
  }

  async getSessions(): Promise<PrivateChatListResponse> {
    return await HttpUtil.get<PrivateChatListResponse>('/chat/get-list');
  }

  async getMessages(toUser: string, page: number, pageSize: number): Promise<PrivateMessageListResponse> {
    const params = new Map<string, string | number>();
    params.set('toUser', toUser);
    params.set('page', page);
    params.set('pageSize', pageSize);
    return await HttpUtil.get<PrivateMessageListResponse>('/chat/get-message', params);
  }

  async markAsRead(fromUser: string): Promise<ApiResponse> {
    const params = new Map<string, string>();
    params.set('fromUser', fromUser);
    return await HttpUtil.get<ApiResponse>('/chat/mark-as-read', params);
  }
}
