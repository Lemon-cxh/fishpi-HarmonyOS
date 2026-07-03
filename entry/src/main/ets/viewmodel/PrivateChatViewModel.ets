import { PrivateChatRepository } from '../repository/PrivateChatRepository';
import { PrivateMessage } from '../model/PrivateChat';
import { PrivateChatWebSocket } from '../websocket/PrivateChatWebSocket';
import { StorageUtil } from '../util/StorageUtil';

@Observed
export class PrivateChatViewModel {
  messages: PrivateMessage[] = [];
  inputText: string = '';
  isLoading: boolean = false;
  isSending: boolean = false;
  chatUserName: string = '';
  chatUserAvatar: string = '';
  currentUserName: string = '';
  isFirstLoad: boolean = true;

  private privateChatRepo: PrivateChatRepository = PrivateChatRepository.getInstance();
  private wsManager: PrivateChatWebSocket = PrivateChatWebSocket.getInstance();

  async init(userName: string, avatar: string): Promise<void> {
    this.chatUserName = userName;
    this.chatUserAvatar = avatar;
    this.currentUserName = await StorageUtil.get(StorageUtil.KEY_USER_NAME);

    if (this.chatUserName) {
      await this.loadMessages();
      await this.markAsRead();
      this.setupWebSocket();
    }
  }

  async loadMessages(): Promise<void> {
    if (this.isLoading) return;

    this.isLoading = true;

    try {
      const response = await this.privateChatRepo.getMessages(this.chatUserName, 1, 50);

      if (response.code === 0 && response.data) {
        this.messages = response.data.reverse();
        this.isFirstLoad = false;
      }
    } catch (err) {
      // 加载私聊消息失败
    } finally {
      this.isLoading = false;
    }
  }

  async markAsRead(): Promise<void> {
    try {
      await this.privateChatRepo.markAsRead(this.chatUserName);
    } catch (err) {
      // 标记已读失败
    }
  }

  sendMessage(): void {
    const content = this.inputText.trim();
    if (!content || this.isSending) return;

    this.isSending = true;

    try {
      this.wsManager.send(content);

      const newMsg: PrivateMessage = {
        oId: Date.now().toString(),
        senderUserName: this.currentUserName,
        senderAvatar: '',
        content: content,
        time: new Date().toISOString(),
        type: 'msg'
      };
      this.messages.push(newMsg);
      this.inputText = '';
      this.markAsRead();
    } catch (err) {
      // 发送消息失败
    } finally {
      this.isSending = false;
    }
  }

  private setupWebSocket(): void {
    this.wsManager.onMessage((msg: PrivateMessage) => {
      if (msg.senderUserName === this.chatUserName) {
        this.messages.push(msg);
        this.markAsRead();
      }
    });

    this.wsManager.connect(this.chatUserName);
  }

  disconnect(): void {
    this.wsManager.disconnect();
  }
}
