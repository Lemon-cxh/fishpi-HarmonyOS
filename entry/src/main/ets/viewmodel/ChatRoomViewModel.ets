import { ChatRepository } from '../repository/ChatRepository';
import { ChatMessage, MessageGroup, WsMessage } from '../model/Message';
import { ChatRoomWebSocket } from '../websocket/ChatRoomWebSocket';
import { MessageGroupUtil } from '../util/MessageGroupUtil';
import { StorageUtil } from '../util/StorageUtil';

/**
 * 聊天室视图模型
 * 管理消息列表、WebSocket连接、发送消息等逻辑
 * 通过 setTimeout(0) 将WS回调中的状态更新派发到UI线程
 */
@Observed
export class ChatRoomViewModel {
  /** 原始消息列表 */
  messages: ChatMessage[] = [];
  /** 按用户+时间分组的消息列表 */
  messageGroups: MessageGroup[] = [];
  /** 输入框文本 */
  inputText: string = '';
  /** 在线人数 */
  onlineCount: number = 0;
  /** 当前话题 */
  discuss: string = '';
  /** 是否正在加载更多消息 */
  isLoadingMore: boolean = false;
  /** 当前用户名 */
  currentUserName: string = '';
  /** 是否首次加载 */
  isFirstLoad: boolean = true;
  /** 是否还有更多历史消息 */
  hasMoreMessages: boolean = true;

  /** 需要滚动到底部的回调，由ChatRoomView注册 */
  onNeedScroll: (() => void) | null = null;
  /** 加载更多后恢复滚动位置的回调 */
  onLoadMoreScrollRestore: ((targetIndex: number) => void) | null = null;
  /** 发送成功后清空输入框的回调 */
  onClearInput: (() => void) | null = null;

  private chatRepo: ChatRepository = ChatRepository.getInstance();
  private wsManager: ChatRoomWebSocket = ChatRoomWebSocket.getInstance();
  private lastLoadTime: number = 0;

  /** 初始化：加载消息、建立WS连接 */
  async init(): Promise<void> {
    this.currentUserName = await StorageUtil.get(StorageUtil.KEY_USER_NAME);
    await this.loadMessages();
    this.setupWebSocket();
  }

  /** 加载初始消息列表 */
  async loadMessages(): Promise<void> {
    try {
      const response = await this.chatRepo.getMessages();
      if (response.code === 0 && response.data && Array.isArray(response.data)) {
        this.messages = response.data.reverse();
        this.updateMessageGroups();
        this.isFirstLoad = false;
        this.onNeedScroll?.();
      } else {
        this.messages = [];
        this.messageGroups = [];
      }
    } catch (err) {
      // 加载消息失败，清空列表
      this.messages = [];
      this.messageGroups = [];
    }
  }

  /** 加载更多历史消息，并恢复滚动位置 */
  async loadMoreMessages(): Promise<void> {
    if (this.isLoadingMore || this.messages.length === 0 || !this.hasMoreMessages) return;

    const now = Date.now();
    if (now - this.lastLoadTime < 1000) return;
    this.lastLoadTime = now;

    const oldFirstMsgOId = this.messages[0].oId;

    this.isLoadingMore = true;
    try {
      const response = await this.chatRepo.getMoreMessages(oldFirstMsgOId);
      if (response.code === 0 && response.data && Array.isArray(response.data)) {
        const allMessages = response.data;
        const newMessages = allMessages.filter((msg: ChatMessage) => msg.oId !== oldFirstMsgOId);
        if (newMessages.length > 0) {
          this.messages = [...newMessages.reverse(), ...this.messages];
          this.updateMessageGroups();
          const targetIndex = this.messageGroups.findIndex((group: MessageGroup) =>
            group.messages.some((msg: ChatMessage) => msg.oId === oldFirstMsgOId));
          const offset = this.hasMoreMessages ? 1 : 0;
          setTimeout(() => {
            if (targetIndex >= 0) {
              this.onLoadMoreScrollRestore?.(targetIndex + offset);
            }
          }, 100);
        } else {
          this.hasMoreMessages = false;
        }
      } else {
        this.hasMoreMessages = false;
      }
    } catch (err) {
      // 加载更多消息失败，忽略
    } finally {
      this.isLoadingMore = false;
    }
  }

  /** 发送消息，成功后清空输入框并触发滚动 */
  async sendMessage(): Promise<void> {
    const content = this.inputText.trim();
    if (!content) return;

    try {
      const response = await this.chatRepo.sendMessage(content);
      if (response.code === 0) {
        this.inputText = '';
        this.onClearInput?.();
        this.onNeedScroll?.();
      }
    } catch (err) {
      // 发送消息失败，忽略
    }
  }

  /** 注册WebSocket回调，通过setTimeout派发到UI线程 */
  private setupWebSocket(): void {
    this.wsManager.onMessage((msg: WsMessage) => {
      const chatMsg: ChatMessage = {
        oId: msg.oId,
        userName: msg.userName,
        userAvatarURL: msg.userAvatarURL || '',
        content: msg.content || '',
        md: msg.md || '',
        time: msg.time || new Date().toISOString(),
        type: msg.type,
        client: ''
      };
      // WS回调在非UI线程，需派发到UI线程更新@Observed属性
      setTimeout(() => {
        this.messages = [...this.messages, chatMsg];
        this.updateMessageGroups();
        this.onNeedScroll?.();
      }, 0);
    });

    this.wsManager.onOnline((count: number) => {
      setTimeout(() => {
        this.onlineCount = count;
      }, 0);
    });

    this.wsManager.onDiscuss((discuss: string) => {
      setTimeout(() => {
        this.discuss = discuss;
      }, 0);
    });

    this.wsManager.onRevoke((oId: string) => {
      setTimeout(() => {
        const index = this.messages.findIndex((msg: ChatMessage) => msg.oId === oId);
        if (index >= 0) {
          this.messages = this.messages.filter((_: ChatMessage, i: number) => i !== index);
          this.updateMessageGroups();
        }
      }, 0);
    });

    this.wsManager.connect();
  }

  /** 根据当前消息列表重新生成分组 */
  private updateMessageGroups(): void {
    this.messageGroups = MessageGroupUtil.groupMessages(this.messages, this.currentUserName);
  }

  /** 断开WebSocket连接 */
  disconnect(): void {
    this.wsManager.disconnect();
  }
}
