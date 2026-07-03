import { UserRepository } from '../repository/UserRepository';

@Observed
export class TransferViewModel {
  toUser: string = '';
  amount: string = '';
  memo: string = '';
  isLoading: boolean = false;
  errorMessage: string = '';
  successMessage: string = '';

  private userRepo: UserRepository = UserRepository.getInstance();

  async transfer(): Promise<boolean> {
    if (!this.toUser.trim()) {
      this.errorMessage = '请输入接收方用户名';
      return false;
    }

    const amountNum = Number(this.amount);
    if (!amountNum || amountNum <= 0) {
      this.errorMessage = '请输入有效的转账金额';
      return false;
    }

    this.isLoading = true;
    this.errorMessage = '';
    this.successMessage = '';

    try {
      const response = await this.userRepo.transfer(this.toUser.trim(), amountNum, this.memo.trim());

      if (response.code === 0) {
        this.successMessage = '转账成功！';
        this.toUser = '';
        this.amount = '';
        this.memo = '';
        return true;
      } else {
        this.errorMessage = response.msg || '转账失败';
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
