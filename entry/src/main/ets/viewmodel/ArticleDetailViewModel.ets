import { ArticleRepository } from '../repository/ArticleRepository';
import { Article, Comment, CommentListResponse, CommentThreadReply } from '../model/Article';

class CommentDataSource implements IDataSource {
  private comments: Comment[] = [];
  private listeners: DataChangeListener[] = [];

  totalCount(): number {
    return this.comments.length;
  }

  getData(index: number): Comment {
    return this.comments[index];
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener);
    if (pos >= 0) {
      this.listeners.splice(pos, 1);
    }
  }

  notifyDataReload(): void {
    this.listeners.forEach(listener => {
      listener.onDataReloaded();
    });
  }

  setData(comments: Comment[]): void {
    this.comments = comments;
    this.notifyDataReload();
  }

  clear(): void {
    this.comments = [];
    this.notifyDataReload();
  }

  getAllData(): Comment[] {
    return this.comments;
  }
}

@Observed
export class ArticleDetailViewModel {
  article: Article | null = null;
  commentText: string = '';
  isLoading: boolean = false;
  isSendingComment: boolean = false;
  isCommentsLoading: boolean = false;
  isLiked: boolean = false;
  articleId: string = '';
  commentSort: string = 'hot';
  commentPage: number = 1;
  commentPageCount: number = 1;
  hasMoreComments: boolean = false;
  onlyAuthor: boolean = false;
  shouldRenderContent: boolean = false;
  useMarkdown: boolean = false;
  commentCount: number = 0;
  commentDataSource: CommentDataSource = new CommentDataSource();

  private articleRepo: ArticleRepository = ArticleRepository.getInstance();

  async init(articleId: string): Promise<void> {
    this.articleId = articleId;
    await this.loadArticle();

    setTimeout(() => {
      this.shouldRenderContent = true;
    }, 50);

    setTimeout(() => {
      this.loadComments();
    }, 300);
  }

  async loadArticle(): Promise<void> {
    this.isLoading = true;

    try {
      const response = await this.articleRepo.getArticleDetail(this.articleId);

      if (response.code === 0 && response.data) {
        const data = response.data;

        if (data.article) {
          this.article = data.article;
        }

        this.useMarkdown = !!(this.article?.articleOriginalContent && this.article.articleOriginalContent.trim().length > 0);
      }
    } catch (err) {
      // 加载文章失败
    } finally {
      this.isLoading = false;
    }
  }

  async loadComments(): Promise<void> {
    this.isCommentsLoading = true;
    try {
      const sort = this.commentSort === 'hot' ? 'hot' : '';
      const response = await this.articleRepo.getComments(
        this.articleId,
        this.commentPage,
        sort,
        this.onlyAuthor
      );

      if (response.code === 0) {
        if (response.commentThreadParents && Array.isArray(response.commentThreadParents)) {
          this.commentDataSource.setData(response.commentThreadParents);
          this.commentCount = response.commentThreadParents.length;

          if (response.pagination) {
            this.commentPageCount = response.pagination.paginationPageCount;
            this.hasMoreComments = this.commentPage < this.commentPageCount;
          } else {
            this.hasMoreComments = response.commentThreadParents.length >= 20;
          }
        } else if (response.data && Array.isArray(response.data)) {
          this.commentDataSource.setData(response.data);
          this.commentCount = response.data.length;
          this.hasMoreComments = response.data.length >= 20;
        } else {
          this.commentDataSource.clear();
          this.commentCount = 0;
        }
      } else {
        this.commentDataSource.clear();
        this.commentCount = 0;
      }
    } catch (err) {
      // 加载评论失败
      this.commentDataSource.clear();
      this.commentCount = 0;
    } finally {
      this.isCommentsLoading = false;
    }
  }

  async likeArticle(): Promise<void> {
    if (this.isLiked) return;

    try {
      const response = await this.articleRepo.likeArticle(this.articleId);

      if (response.code === 0) {
        this.isLiked = true;
        await this.loadArticle();
      }
    } catch (err) {
    }
  }

  async thankArticle(): Promise<void> {
    try {
      const response = await this.articleRepo.thankArticle(this.articleId);

      if (response.code === 0) {
        await this.loadArticle();
      }
    } catch (err) {
    }
  }

  async postComment(): Promise<boolean> {
    const content = this.commentText.trim();
    if (!content || this.isSendingComment) return false;

    this.isSendingComment = true;

    try {
      const response = await this.articleRepo.postComment(this.articleId, content);

      if (response.code === 0) {
        this.commentText = '';
        await this.loadComments();
        return true;
      }
      return false;
    } catch (err) {
      return false;
    } finally {
      this.isSendingComment = false;
    }
  }

  async likeComment(commentId: string): Promise<boolean> {
    try {
      const response = await this.articleRepo.likeComment(commentId);
      if (response.code === 0) {
        await this.loadComments();
        return true;
      }
      return false;
    } catch (err) {
      return false;
    }
  }

  async thankComment(commentId: string): Promise<boolean> {
    try {
      const response = await this.articleRepo.thankComment(commentId);
      if (response.code === 0) {
        await this.loadComments();
        return true;
      }
      return false;
    } catch (err) {
      return false;
    }
  }

  /** 加载更多评论（翻页） */
  async loadMoreComments(): Promise<void> {
    if (!this.hasMoreComments || this.isCommentsLoading) return;

    this.isCommentsLoading = true;
    this.commentPage++;
    try {
      const sort = this.commentSort === 'hot' ? 'hot' : '';
      const response = await this.articleRepo.getComments(
        this.articleId,
        this.commentPage,
        sort,
        this.onlyAuthor
      );

      if (response.code === 0) {
        if (response.commentThreadParents && Array.isArray(response.commentThreadParents)) {
          const currentData: Comment[] = [];
          for (let i = 0; i < this.commentDataSource.totalCount(); i++) {
            currentData.push(this.commentDataSource.getData(i));
          }
          const newData = currentData.concat(response.commentThreadParents);
          this.commentDataSource.setData(newData);
          this.commentCount = newData.length;

          if (response.pagination) {
            this.commentPageCount = response.pagination.paginationPageCount;
            this.hasMoreComments = this.commentPage < this.commentPageCount;
          } else {
            this.hasMoreComments = response.commentThreadParents.length >= 20;
          }
        }
      } else {
        this.hasMoreComments = false;
      }
    } catch (err) {
      // 加载更多评论失败
      this.hasMoreComments = false;
    } finally {
      this.isCommentsLoading = false;
    }
  }

  async toggleSort(): Promise<void> {
    this.commentSort = this.commentSort === 'hot' ? '' : 'hot';
    this.commentPage = 1;
    await this.loadComments();
  }

  async toggleOnlyAuthor(): Promise<void> {
    this.onlyAuthor = !this.onlyAuthor;
    this.commentPage = 1;
    await this.loadComments();
  }

  destroy(): void {
    this.shouldRenderContent = false;
    this.commentDataSource.clear();
  }
}

export { CommentDataSource };
