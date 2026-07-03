import { HttpUtil, ApiResponse } from '../util/HttpUtil';
import { NotificationListResponse } from '../model/Notification';

export class NotificationRepository {
  private static instance: NotificationRepository | null = null;

  private constructor() {}

  static getInstance(): NotificationRepository {
    if (!NotificationRepository.instance) {
      NotificationRepository.instance = new NotificationRepository();
    }
    return NotificationRepository.instance;
  }

  async getNotifications(): Promise<NotificationListResponse> {
    return await HttpUtil.get<NotificationListResponse>('/api/getNotifications');
  }

  async markAsRead(type: string): Promise<ApiResponse> {
    return await HttpUtil.get<ApiResponse>("/notifications/make-read/" + type);
  }
}
