/**
 * 私聊会话模型
 */
export interface PrivateChatSession {
  oId: string;
  receiverUserName: string;
  receiverAvatar: string;
  preview: string;
  time: string;
  user_session: string;
  unread?: number;
}

/**
 * 私聊会话列表响应
 */
export interface PrivateChatListResponse {
  code: number;
  data: PrivateChatSession[];
}

/**
 * 私聊消息模型
 */
export interface PrivateMessage {
  oId: string;
  senderUserName: string;
  senderAvatar: string;
  content: string;
  time: string;
  type: string;
}

/**
 * 私聊消息列表响应
 */
export interface PrivateMessageListResponse {
  code: number;
  data: PrivateMessage[];
}
