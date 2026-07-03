import { HttpUtil, ApiResponse } from '../util/HttpUtil';
import { StorageUtil } from '../util/StorageUtil';
import { CryptoUtil } from '../util/CryptoUtil';
import { LoginResponse, UserInfo, UserInfoResponse, FollowResponse } from '../model/User';

export class UserRepository {
  private static instance: UserRepository | null = null;

  private constructor() {}

  static getInstance(): UserRepository {
    if (!UserRepository.instance) {
      UserRepository.instance = new UserRepository();
    }
    return UserRepository.instance;
  }

  async login(username: string, password: string): Promise<LoginResponse> {
    const encryptedPassword = await CryptoUtil.md5(password);
    const data = new Map<string, string>();
    data.set('nameOrEmail', username);
    data.set('userPassword', encryptedPassword);
    return await HttpUtil.post<LoginResponse>('/api/getKey', data);
  }

  async register(userName: string, userPass: string): Promise<ApiResponse> {
    const data = new Map<string, string>();
    data.set('userName', userName);
    data.set('userPass', userPass);
    return await HttpUtil.post<ApiResponse>('/api/register', data);
  }

  async getCurrentUser(): Promise<UserInfoResponse> {
    return await HttpUtil.get<UserInfoResponse>('/api/user');
  }

  async getUserByName(userName: string): Promise<UserInfoResponse> {
    return await HttpUtil.get<UserInfoResponse>("/user/" + userName);
  }

  async followUser(userName: string): Promise<ApiResponse> {
    const data = new Map<string, string>();
    data.set('userName', userName);
    return await HttpUtil.post<ApiResponse>('/follow/user', data);
  }

  async unfollowUser(userName: string): Promise<ApiResponse> {
    const data = new Map<string, string>();
    data.set('userName', userName);
    return await HttpUtil.post<ApiResponse>('/unfollow/user', data);
  }

  async transfer(toUser: string, amount: number, memo: string): Promise<ApiResponse> {
    const data = new Map<string, string | number>();
    data.set('toUser', toUser);
    data.set('amount', amount);
    data.set('memo', memo);
    return await HttpUtil.post<ApiResponse>('/point/transfer', data);
  }

  async saveLoginInfo(apiKey: string, userName: string, avatar?: string): Promise<void> {
    HttpUtil.setApiKey(apiKey);
    await StorageUtil.set(StorageUtil.KEY_API_KEY, apiKey);
    await StorageUtil.set(StorageUtil.KEY_USER_NAME, userName);
    if (avatar) {
      await StorageUtil.set(StorageUtil.KEY_USER_AVATAR, avatar);
    }
  }

  async clearLoginInfo(): Promise<void> {
    await StorageUtil.clear();
    HttpUtil.setApiKey('');
  }

  async isLoggedIn(): Promise<boolean> {
    const apiKey = await HttpUtil.loadApiKey();
    return !!apiKey;
  }
}
