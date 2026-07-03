import { UserRepository } from '../repository/UserRepository';
import { StorageUtil } from '../util/StorageUtil';
import { HttpUtil } from '../util/HttpUtil';

@Observed
export class LoginViewModel {
  username: string = '';
  password: string = '';
  isLoading: boolean = false;
  errorMessage: string = '';
  isLoggedIn: boolean = false;

  private userRepo: UserRepository = UserRepository.getInstance();

  async checkLoginState(): Promise<boolean> {
    const apiKey = await HttpUtil.loadApiKey();
    if (apiKey) {
      this.isLoggedIn = true;
      return true;
    }
    return false;
  }

  async login(): Promise<boolean> {
    if (!this.username.trim()) {
      this.errorMessage = '请输入用户名';
      return false;
    }
    if (!this.password.trim()) {
      this.errorMessage = '请输入密码';
      return false;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      const response = await this.userRepo.login(this.username.trim(), this.password.trim());

      if (response.code === 0 && response.Key) {
        try {
          const userResponse = await this.userRepo.getCurrentUser();
          if (userResponse.code === 0 && userResponse.data) {
            await this.userRepo.saveLoginInfo(
              response.Key,
              userResponse.data.userName,
              userResponse.data.userAvatarURL
            );
          } else {
            await this.userRepo.saveLoginInfo(response.Key, this.username.trim());
          }
        } catch (err) {
          await this.userRepo.saveLoginInfo(response.Key, this.username.trim());
        }
        return true;
      } else {
        this.errorMessage = response.msg || '登录失败，请检查账号密码';
        return false;
      }
    } catch (err) {
      this.errorMessage = '网络错误，请稍后重试';
      return false;
    } finally {
      this.isLoading = false;
    }
  }
}
