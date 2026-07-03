import { UserRepository } from '../repository/UserRepository';
import { PrivateChatRepository } from '../repository/PrivateChatRepository';
import { PrivateChatSession } from '../model/PrivateChat';
import { UserInfo } from '../model/User';
import { HttpUtil } from '../util/HttpUtil';

@Observed
export class MainViewModel {
  currentIndex: number = 0;
  sessions: PrivateChatSession[] = [];
  userInfo: UserInfo | null = null;

  private userRepo: UserRepository = UserRepository.getInstance();
  private privateChatRepo: PrivateChatRepository = PrivateChatRepository.getInstance();

  async checkLoginState(): Promise<boolean> {
    return await this.userRepo.isLoggedIn();
  }

  async loadInitialData(): Promise<void> {
    await Promise.all([
      this.loadPrivateChatSessions(),
      this.loadUserInfo()
    ]);
  }

  async loadPrivateChatSessions(): Promise<void> {
    try {
      const response = await this.privateChatRepo.getSessions();
      if (response.code === 0 && response.data && Array.isArray(response.data)) {
        this.sessions = response.data;
      } else {
        this.sessions = [];
      }
    } catch (err) {
      this.sessions = [];
    }
  }

  async loadUserInfo(): Promise<void> {
    try {
      const response = await this.userRepo.getCurrentUser();
      if (response.code === 0 && response.data) {
        this.userInfo = response.data;
      }
    } catch (err) {
      // 加载用户信息失败
    }
  }
}
