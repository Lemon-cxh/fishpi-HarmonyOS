import { NotificationRepository } from '../repository/NotificationRepository';
import { Notification, NotificationType } from '../model/Notification';

@Observed
export class NotificationViewModel {
  notifications: Notification[] = [];
  currentTab: number = 0;
  isLoading: boolean = false;

  private notificationRepo: NotificationRepository = NotificationRepository.getInstance();

  private tabTypes: NotificationType[] = ['at', 'comment', 'sys'];

  async loadNotifications(): Promise<void> {
    if (this.isLoading) return;

    this.isLoading = true;

    try {
      const response = await this.notificationRepo.getNotifications();

      if (response.code === 0 && response.data) {
        const type = this.tabTypes[this.currentTab];
        this.notifications = response.data.filter((n: Notification) => n.type === type);
      }
    } catch (err) {
      // 加载通知失败
    } finally {
      this.isLoading = false;
    }
  }

  switchTab(index: number): void {
    if (this.currentTab === index) return;

    this.currentTab = index;
    this.notifications = [];
    this.loadNotifications();
  }

  async markAsRead(): Promise<void> {
    const type = this.tabTypes[this.currentTab];
    try {
      await this.notificationRepo.markAsRead(type);
    } catch (err) {
      // 标记已读失败
    }
  }

  getNotificationIcon(type: NotificationType): string {
    switch (type) {
      case 'at': return '@';
      case 'comment': return '💬';
      case 'point': return '💰';
      case 'sys': return '🔔';
      case 'following': return '👥';
      default: return '📢';
    }
  }
}
