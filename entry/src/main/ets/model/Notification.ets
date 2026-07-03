/**
 * 通知类型
 */
export type NotificationType = 'comment' | 'at' | 'point' | 'sys' | 'following';

/**
 * 通知模型
 */
export interface Notification {
  oId: string;
  type: NotificationType;
  content: string;
  fromUser: string;
  fromUserAvatar: string;
  time: string;
  read: boolean;
}

/**
 * 通知列表响应
 */
export interface NotificationListResponse {
  code: number;
  data: Notification[];
}

/**
 * 未读通知数响应
 */
export interface UnreadCountResponse {
  code: number;
  data: number;
}
