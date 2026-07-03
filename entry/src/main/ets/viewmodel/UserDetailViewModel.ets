import { UserRepository } from '../repository/UserRepository';
import { BreezemoonRepository } from '../repository/BreezemoonRepository';
import { UserInfo } from '../model/User';
import { Breezemoon } from '../model/Breezemoon';
import { StorageUtil } from '../util/StorageUtil';

@Observed
export class UserDetailViewModel {
  userInfo: UserInfo | null = null;
  breezemoons: Breezemoon[] = [];
  currentTab: number = 0;
  isLoading: boolean = false;
  isFollowing: boolean = false;
  userName: string = '';
  isSelf: boolean = false;

  private userRepo: UserRepository = UserRepository.getInstance();
  private breezemoonRepo: BreezemoonRepository = BreezemoonRepository.getInstance();

  async init(userName: string): Promise<void> {
    this.userName = userName;

    const currentUserName = await StorageUtil.get(StorageUtil.KEY_USER_NAME);
    this.isSelf = userName === currentUserName;

    if (this.userName) {
      await this.loadUserInfo();
      await this.loadBreezemoons();
    }
  }

  async loadUserInfo(): Promise<void> {
    this.isLoading = true;

    try {
      const response = await this.userRepo.getUserByName(this.userName);

      if (response.code === 0 && response.data) {
        this.userInfo = response.data;
      }
    } catch (err) {
      // 加载用户信息失败
    } finally {
      this.isLoading = false;
    }
  }

  async loadBreezemoons(): Promise<void> {
    try {
      const response = await this.breezemoonRepo.getUserBreezemoons(this.userName);

      if (response.code === 0 && response.data) {
        this.breezemoons = response.data;
      }
    } catch (err) {
      // 加载清风明月失败
    }
  }

  async toggleFollow(): Promise<void> {
    try {
      const response = this.isFollowing
        ? await this.userRepo.unfollowUser(this.userName)
        : await this.userRepo.followUser(this.userName);

      if (response.code === 0) {
        this.isFollowing = !this.isFollowing;
      }
    } catch (err) {
      // 关注/取消关注失败
    }
  }
}
