import { Spacing, BorderRadius, FontSize, ComponentSize } from '../../constants/DesignTokens';
import { Article } from '../../model/Article';
import { ArticleListViewModel, TabData } from '../../viewmodel/ArticleListViewModel';
import { processText } from '../../util/EmojiUtil';
import { TimeUtil } from '../../util/TimeUtil';
import { RouterConstants } from '../../constants/RouterConstants';

@Component
export struct ArticleListView {
  @Prop viewModel: ArticleListViewModel = new ArticleListViewModel();
  @Prop showTitle: boolean = true;

  private tabs: string[] = ['最近', '热门', '点赞', '最近回复'];
  private tabsController: TabsController = new TabsController();
  private scrollers: Scroller[] = [
    new Scroller(), new Scroller(), new Scroller(), new Scroller()
  ];

  build() {
    Column() {
      if (this.showTitle) {
        Row() {
          Text('文章')
            .fontSize(FontSize.LG_PLUS)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.font_primary'))

          Blank()
        }
        .width('100%')
        .height(ComponentSize.LIST_ITEM)
        .padding({ left: Spacing.LG, right: Spacing.LG })
    .backgroundColor($r('app.color.card_background'))
      }

      Row() {
        ForEach(this.tabs, (title: string, index: number) => {
          Column() {
            Text(title)
              .fontSize(FontSize.MD)
              .fontColor(this.viewModel.currentTab === index ? $r('app.color.brand') : $r('app.color.font_secondary'))
              .fontWeight(this.viewModel.currentTab === index ? FontWeight.Medium : FontWeight.Normal)

            Divider()
              .strokeWidth(2)
              .color($r('app.color.brand'))
               .width(ComponentSize.ICON)
               .margin({ top: Spacing.XS })
               .opacity(this.viewModel.currentTab === index ? 1 : 0)
              .animation({ duration: 250, curve: Curve.EaseOut })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .padding({ top: Spacing.MD, bottom: Spacing.MD })
          .onClick(() => {
            this.viewModel.switchTab(index);
            this.tabsController.changeIndex(index);
          })
        }, (title: string, index: number) => title + "_" + index.toString())
      }
      .width('100%')
      .backgroundColor($r('app.color.background_primary'))

      Tabs({ controller: this.tabsController, index: this.viewModel.currentTab }) {
        TabContent() {
          this.ArticleListBuilder(0)
        }
        TabContent() {
          this.ArticleListBuilder(1)
        }
        TabContent() {
          this.ArticleListBuilder(2)
        }
        TabContent() {
          this.ArticleListBuilder(3)
        }
      }
      .layoutWeight(1)
      .width('100%')
      .vertical(false)
      .scrollable(true)
      .barHeight(0)
      .cachedMaxCount(3, 3)
      .animationDuration(300)
      .onChange((index: number) => {
        this.viewModel.switchTab(index);
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ArticleListBuilder(tabIndex: number) {
    List({ scroller: this.scrollers[tabIndex] }) {
      ForEach(this.viewModel.tabDataList[tabIndex].articles, (article: Article) => {
        ListItem() {
          this.ArticleCard(article)
        }
      }, (article: Article) => article.oId)

      if (this.viewModel.tabDataList[tabIndex].hasMore) {
        ListItem() {
          Text(this.viewModel.tabDataList[tabIndex].isLoading ? '加载中...' : '加载更多')
            .fontSize(FontSize.MD)
            .fontColor($r('app.color.brand'))
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding(Spacing.LG)
            .onClick(() => {
              this.viewModel.loadMore(tabIndex);
            })
        }
      }
    }
    .layoutWeight(1)
    .width('100%')
    .backgroundColor($r('app.color.background_secondary'))
    .onReachEnd(() => {
      this.viewModel.loadMore(tabIndex);
    })
  }

  @Builder
  ArticleCard(article: Article) {
    Column() {
      Text(processText(article.articleTitleEmoj || article.articleTitle))
        .fontSize(FontSize.LG)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.font_primary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textAlign(TextAlign.Start)

      if (article.articleAbstract || article.articlePreviewContent) {
        Text(processText(article.articleAbstract || article.articlePreviewContent || ''))
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.font_secondary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: Spacing.SM })
          .textAlign(TextAlign.Start)
      }

      if (article.articleThumbnailURL) {
        Image(article.articleThumbnailURL)
          .width('100%')
           .height(ComponentSize.THUMBNAIL_HEIGHT)
          .objectFit(ImageFit.Cover)
          .borderRadius(BorderRadius.MD)
          .margin({ top: Spacing.MD })
      }

      if (article.articleTags) {
        Row() {
          ForEach(article.articleTags.split(','), (tag: string) => {
            if (tag.trim()) {
              Text(tag.trim())
                .fontSize(FontSize.XS)
                .fontColor($r('app.color.brand'))
                .backgroundColor($r('app.color.brand_light'))
                .padding({ left: Spacing.SM, right: Spacing.SM, top: Spacing.XXS, bottom: Spacing.XXS })
                .borderRadius(BorderRadius.SM)
                .margin({ right: Spacing.SM })
            }
          }, (tag: string) => tag)
        }
        .width('100%')
        .margin({ top: Spacing.SMD })
        .justifyContent(FlexAlign.Start)
      }

      Column() {
        Row() {
          Row() {
            Image(article.articleAuthorThumbnailURL48 || article.articleAuthorAvatarURL || '')
              .width(ComponentSize.ICON)
              .height(ComponentSize.ICON)
              .borderRadius(BorderRadius.LG)
              .backgroundColor($r('app.color.background_tertiary'))

            Text(article.articleAuthorName)
              .fontSize(FontSize.SMD)
              .fontColor($r('app.color.font_secondary'))
              .margin({ left: Spacing.SM })
          }

          Blank()

          Row() {
            Text("阅读 " + (article.articleViewCntDisplayFormat || article.articleViewCount.toString()))
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ right: Spacing.MD })

            Text("评论 " + article.articleCommentCount.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ right: Spacing.MD })

            Text("点赞 " + article.articleGoodCnt.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
          }
        }
        .width('100%')

        Row() {
          Blank()
          Text(article.timeAgo || TimeUtil.formatTime(article.articleCreateTime))
            .fontSize(FontSize.XS)
            .fontColor($r('app.color.font_tertiary'))
        }
        .width('100%')
        .margin({ top: Spacing.XS })
      }
      .width('100%')
      .margin({ top: Spacing.MD })
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.background_primary'))
    .borderRadius(BorderRadius.MD)
    .margin({ bottom: Spacing.SM })
    .onClick(() => {
      try {
        this.getUIContext().getRouter().pushUrl({
          url: RouterConstants.ARTICLE_DETAIL_PAGE,
          params: { articleId: article.oId }
        });
      } catch (err) {
        // 路由跳转失败
      }
    })
  }
}
