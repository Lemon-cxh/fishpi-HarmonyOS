import { ArticleRepository } from '../repository/ArticleRepository';
import { Article } from '../model/Article';

@Observed
export class TabData implements IDataSource {
  private articles: Article[] = [];
  private listeners: DataChangeListener[] = [];
  currentPage: number = 1;
  hasMore: boolean = true;
  loaded: boolean = false;
  isLoading: boolean = false;

  totalCount(): number {
    return this.articles.length;
  }

  getData(index: number): Article {
    return this.articles[index];
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index = this.listeners.indexOf(listener);
    if (index >= 0) {
      this.listeners.splice(index, 1);
    }
  }

  applyPage(articles: Article[]): void {
    if (this.currentPage === 1) {
      this.articles = articles;
    } else {
      this.articles.push(...articles);
    }
    this.hasMore = articles.length >= 20;
    this.loaded = true;
    this.listeners.forEach((listener: DataChangeListener) => listener.onDataReloaded());
  }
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
        tabData.applyPage(response.data.articles);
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
