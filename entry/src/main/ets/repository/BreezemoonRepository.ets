import { HttpUtil, ApiResponse } from '../util/HttpUtil';
import { BreezemoonListResponse } from '../model/Breezemoon';

export class BreezemoonRepository {
  private static instance: BreezemoonRepository | null = null;

  private constructor() {}

  static getInstance(): BreezemoonRepository {
    if (!BreezemoonRepository.instance) {
      BreezemoonRepository.instance = new BreezemoonRepository();
    }
    return BreezemoonRepository.instance;
  }

  async getBreezemoons(): Promise<BreezemoonListResponse> {
    return await HttpUtil.get<BreezemoonListResponse>('/api/breezemoons');
  }

  async getUserBreezemoons(userName: string): Promise<BreezemoonListResponse> {
    return await HttpUtil.get<BreezemoonListResponse>("/api/user/" + userName + "/breezemoons");
  }

  async publish(content: string): Promise<ApiResponse> {
    const data = new Map<string, string>();
    data.set('breezemoonContent', content);
    return await HttpUtil.post<ApiResponse>('/breezemoon', data);
  }
}
