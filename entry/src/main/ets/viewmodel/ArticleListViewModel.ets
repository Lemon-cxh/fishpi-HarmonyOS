import { ArticleRepository } from '../repository/ArticleRepository';
import { Article } from '../model/Article';

@Observed
export class TabData {
  articles: Article[] = [];
  currentPage: number = 1;
  hasMore: boolean = true;
  loaded: boolean = false;
  isLoading: boolean = false;
}

@Observed
export class ArticleListViewModel {
  currentTab: number = 0;

  private articleRepo: ArticleRepository = ArticleRepository.getInstance();

  private tabPaths: string[] = [
    '/api/articles/recent',
    '/api/articles/recent/hot',
    '/api/articles/recent/good',
    '/api/articles/recent/reply'
  ];

  tabDataList: TabData[] = [
    new TabData(),
    new TabData(),
    new TabData(),
    new TabData()
  ];

  async loadArticles(tabIndex: number): Promise<void> {
    const tabData = this.tabDataList[tabIndex];
    if (tabData.isLoading) return;

    tabData.isLoading = true;

    try {
      const path = this.tabPaths[tabIndex];
      const response = await this.articleRepo.getArticles(path, tabData.currentPage);

      if (response.code === 0 && response.data && response.data.articles) {
        if (tabData.currentPage === 1) {
          tabData.articles = response.data.articles;
        } else {
          tabData.articles = [...tabData.articles, ...response.data.articles];
        }
        tabData.hasMore = response.data.articles.length >= 20;
        tabData.loaded = true;
      }
    } catch (err) {
      // 加载文章失败
    } finally {
      tabData.isLoading = false;
    }
  }

  switchTab(index: number): void {
    if (this.currentTab === index) return;
    this.currentTab = index;

    const tabData = this.tabDataList[index];
    if (!tabData.loaded) {
      this.loadArticles(index);
    }
  }

  loadMore(tabIndex: number): void {
    const tabData = this.tabDataList[tabIndex];
    if (!tabData.hasMore || tabData.isLoading) return;

    tabData.currentPage++;
    this.loadArticles(tabIndex);
  }
}
