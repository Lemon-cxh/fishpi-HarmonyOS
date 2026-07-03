/**
 * 清风明月模型
 */
export interface Breezemoon {
  oId: string;
  breezemoonContent: string;
  breezemoonAuthorName: string;
  breezemoonAuthorAvatarURL: string;
  breezemoonCreateTime: string;
}

/**
 * 清风明月列表响应
 */
export interface BreezemoonListResponse {
  code: number;
  data: Breezemoon[];
}
