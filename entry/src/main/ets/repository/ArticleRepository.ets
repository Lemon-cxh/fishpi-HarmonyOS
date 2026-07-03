import { HttpUtil, ApiResponse } from '../util/HttpUtil';
import { ArticleListResponse, ArticleDetailResponse, CommentListResponse } from '../model/Article';

export class ArticleRepository {
  private static instance: ArticleRepository | null = null;

  private constructor() {}

  static getInstance(): ArticleRepository {
    if (!ArticleRepository.instance) {
      ArticleRepository.instance = new ArticleRepository();
    }
    return ArticleRepository.instance;
  }

  async getArticles(path: string, page: number): Promise<ArticleListResponse> {
    const params = new Map<string, number>();
    params.set('p', page);
    return await HttpUtil.get<ArticleListResponse>(path, params);
  }

  async getArticleDetail(articleId: string): Promise<ArticleDetailResponse> {
    return await HttpUtil.get<ArticleDetailResponse>("/api/article/" + articleId);
  }

  async getComments(articleId: string, page: number, sort?: string, onlyAuthor?: boolean): Promise<CommentListResponse> {
    const data = new Map<string, string | number>();
    data.set('articleId', articleId);
    data.set('paginationCurrentPageNum', page);
    if (sort) {
      data.set('sort', sort);
    }
    if (onlyAuthor) {
      data.set('author', '1');
    }
    return await HttpUtil.post<CommentListResponse>('/comment/thread/parents', data);
  }

  async likeArticle(articleId: string): Promise<ApiResponse> {
    const data = new Map<string, string>();
    data.set('dataId', articleId);
    return await HttpUtil.post<ApiResponse>('/vote/up/article', data);
  }

  async thankArticle(articleId: string): Promise<ApiResponse> {
    return await HttpUtil.post<ApiResponse>("/article/thank?articleId=" + articleId);
  }

  async likeComment(commentId: string): Promise<ApiResponse> {
    const data = new Map<string, string>();
    data.set('dataId', commentId);
    return await HttpUtil.post<ApiResponse>('/vote/up/comment', data);
  }

  async thankComment(commentId: string): Promise<ApiResponse> {
    return await HttpUtil.post<ApiResponse>("/comment/thank?commentId=" + commentId);
  }

  async postComment(articleId: string, content: string): Promise<ApiResponse> {
    const data = new Map<string, string>();
    data.set('articleId', articleId);
    data.set('commentContent', content);
    return await HttpUtil.post<ApiResponse>('/comment', data);
  }
}
