import { UserRepository } from '../repository/UserRepository';
import { HttpUtil } from '../util/HttpUtil';

@Observed
export class RegisterViewModel {
  userName: string = '';
  userPass: string = '';
  confirmPass: string = '';
  isLoading: boolean = false;
  errorMsg: string = '';

  private userRepo: UserRepository = UserRepository.getInstance();

  async register(): Promise<boolean> {
    if (!this.userName || !this.userPass || !this.confirmPass) {
      this.errorMsg = '请填写完整信息';
      return false;
    }

    if (this.userPass !== this.confirmPass) {
      this.errorMsg = '两次密码不一致';
      return false;
    }

    this.isLoading = true;
    this.errorMsg = '';

    try {
      const response = await this.userRepo.register(this.userName, this.userPass);

      if (HttpUtil.isSuccess(response)) {
        return true;
      } else {
        this.errorMsg = response.msg || '注册失败';
        return false;
      }
    } catch (err) {
      this.errorMsg = '网络错误，请重试';
      return false;
    } finally {
      this.isLoading = false;
    }
  }
}
