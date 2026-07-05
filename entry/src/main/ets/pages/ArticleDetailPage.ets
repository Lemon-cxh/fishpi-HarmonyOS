import { ArticleDetailViewModel } from '../viewmodel/ArticleDetailViewModel';
import { Comment, CommentThreadReply } from '../model/Article';
import { processText } from '../util/EmojiUtil';
import { TimeUtil } from '../util/TimeUtil';
import { CommentContent } from '../components/common/CommentContent';
import { Markdown, MarkdownController } from '@luvi/lv-markdown-in';
import { ThemeUtil } from '../util/ThemeUtil';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../constants/DesignTokens';

class ArticleDetailParams {
  articleId: string = '';
}

@Entry
@Component
struct ArticleDetailPage {
  @State viewModel: ArticleDetailViewModel = new ArticleDetailViewModel();
  @State isDarkMode: boolean = ThemeUtil.isDarkMode();
  @State commentRefreshFlag: number = 0;
  @State inputText: string = '';

  private markdownController: MarkdownController = new MarkdownController();
  private scroller: Scroller = new Scroller();

  @StorageProp('topRectHeight') topRectHeight: number = 0;
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0;

  private themeListener = (dark: boolean): void => {
    this.isDarkMode = dark;
    this.markdownController.setCodeBlockTheme(dark ? 'dark' : 'light');
  };

  async aboutToAppear(): Promise<void> {
    ThemeUtil.addThemeChangeListener(this.themeListener);
    this.configureMarkdownStyle();

    try {
      const routerParams = this.getUIContext().getRouter().getParams();
      const articleId = routerParams ? (routerParams as ArticleDetailParams).articleId : '';
      if (articleId) {
        await this.viewModel.init(articleId);
      }
    } catch (err) {
    }
  }

  aboutToDisappear(): void {
    ThemeUtil.removeThemeChangeListener(this.themeListener);
    this.viewModel.destroy();
  }

  private getStatusBarHeight(): number {
    return this.topRectHeight > 0 ? this.getUIContext().px2vp(this.topRectHeight) : 0;
  }

  private getNavBarHeight(): number {
    return this.bottomRectHeight > 0 ? this.getUIContext().px2vp(this.bottomRectHeight) : 0;
  }

  private configureMarkdownStyle(): void {
    const mc = this.markdownController;
    mc.setTextColor($r('app.color.font_primary'));
    mc.setTitleColor($r('app.color.font_primary'));
    mc.setHyperlinkTextColor($r('app.color.link_text'));
    mc.setInlineCodeColor($r('app.color.code_text'));
    mc.setInlineCodeBackgroundColor($r('app.color.background_secondary'));
    mc.setQuoteTextColor($r('app.color.font_secondary'));
    mc.setQuoteBorderColor($r('app.color.brand'));
    mc.setQuoteBackgroundColor($r('app.color.background_secondary'));
    mc.setCodeBlockTheme(ThemeUtil.isDarkMode() ? 'dark' : 'light');
    mc.setTableBackgroundColor($r('app.color.background_secondary'));
    mc.setTableTitleBackgroundColor($r('app.color.background_tertiary'));
    mc.setTableTitleTextColor($r('app.color.font_primary'));
    mc.setTableInterleaveTextColor($r('app.color.font_secondary'));
    mc.setTableNormalTextColor($r('app.color.font_primary'));
    mc.setTableInterleaveBackgroundColor($r('app.color.background_tertiary'));
    mc.setLineColor($r('app.color.comp_divider'));
    mc.setUlPointColor($r('app.color.font_secondary'));
    mc.setFootnoteTextColor($r('app.color.font_tertiary'));
  }

  private buildStyledHtml(html: string): string {
    const textColor = this.isDarkMode ? '#E5E5E5' : '#333333';
    const bgColor = this.isDarkMode ? '#1C1C1E' : '#FFFFFF';
    const linkColor = this.isDarkMode ? '#6CB3FF' : '#1890FF';
    let styled = html;
    styled = styled.replace(/<img/gi, '<img style="max-width: 200px; max-height: 150px; object-fit: contain;"');
    styled = styled.replace(/<p>/gi, '<p style="margin: 0 0 4px 0; padding: 0;">');
    styled = styled.replace(/<div>/gi, '<div style="margin: 0; padding: 0;">');
    styled = styled.replace(/<a /gi, '<a style="color: ' + linkColor + ';" ');
    return '<div style="font-size: 14px; line-height: 1.4; color: ' + textColor + '; background-color: ' + bgColor + ';">' + styled + '</div>';
  }

  build() {
    HdsNavigation() {
      Stack({ alignContent: Alignment.Bottom }) {
        if (this.viewModel.isLoading) {
          Column() {
            LoadingProgress()
              .width(ComponentSize.LOADER)
              .height(ComponentSize.LOADER)
            Text('加载中...')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: Spacing.MD })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.article) {
          List({ scroller: this.scroller, space: Spacing.SMD }) {
            ListItem() {
              Column() {
                Text(processText(this.viewModel.article!.articleTitle))
                  .fontSize(FontSize.XXL)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.font_primary'))

                Row() {
                  Image(this.viewModel.article!.articleAuthorThumbnailURL48 || this.viewModel.article!.articleAuthorAvatarURL || '')
                    .width(ComponentSize.AVATAR_XS)
                    .height(ComponentSize.AVATAR_XS)
                    .borderRadius(BorderRadius.FULL)
                    .backgroundColor($r('app.color.background_tertiary'))

                  Column() {
                    Text(this.viewModel.article!.articleAuthorName)
                      .fontSize(FontSize.MD)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.font_primary'))

                    Text(TimeUtil.formatTime(this.viewModel.article!.articleCreateTime))
                      .fontSize(FontSize.SM)
                      .fontColor($r('app.color.font_tertiary'))
                  }
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: Spacing.MD })

                  Blank()

                  Button('关注')
                    .type(ButtonType.Capsule)
                    .height(ComponentSize.BUTTON_SM)
                    .width(ComponentSize.BUTTON_FOLLOW_WIDTH)
                    .fontSize(FontSize.SM)
                    .backgroundColor($r('app.color.brand'))
                    .fontColor($r('app.color.font_on_primary'))
                    .borderRadius(BorderRadius.CAPSULE)
                }
                .width('100%')
                .margin({ top: Spacing.XL })

                Row() {
                  Text(this.viewModel.article!.articleViewCount + ' 浏览')
                    .fontSize(FontSize.SM)
                    .fontColor($r('app.color.font_tertiary'))
                    .margin({ right: Spacing.LG })

                  Text(this.viewModel.article!.articleCommentCount + ' 评论')
                    .fontSize(FontSize.SM)
                    .fontColor($r('app.color.font_tertiary'))
                    .margin({ right: Spacing.LG })

                  Text(this.viewModel.article!.articleGoodCnt + ' 点赞')
                    .fontSize(FontSize.SM)
                    .fontColor($r('app.color.font_tertiary'))
                }
                .width('100%')
                .margin({ top: Spacing.LG })

                if (this.viewModel.article!.articleTags && this.viewModel.article!.articleTags.length > 0) {
                  Row() {
                    ForEach(this.viewModel.article!.articleTags.split(','), (tag: string) => {
                      if (tag && tag.trim()) {
                        Text(tag.trim())
                          .fontSize(FontSize.SM)
                          .fontColor($r('app.color.brand'))
                          .backgroundColor($r('app.color.brand_light'))
                          .padding({ left: Spacing.SM, right: Spacing.SM, top: Spacing.XS, bottom: Spacing.XS })
                          .borderRadius(BorderRadius.SM)
                          .margin({ right: Spacing.SM })
                      }
                    }, (tag: string, index: number) => String(index) + '-' + tag)
                  }
                  .justifyContent(FlexAlign.Start)
                  .width('100%')
                  .margin({ top: Spacing.MD })
                }

                Divider()
                  .color($r('app.color.comp_divider'))
                  .margin({ top: Spacing.LG, bottom: Spacing.LG })

                if (!this.viewModel.shouldRenderContent) {
                  Column() {
                    LoadingProgress()
                      .width(ComponentSize.LOADER_SM)
                      .height(ComponentSize.LOADER_SM)
                    Text('内容加载中...')
                      .fontSize(FontSize.SM)
                      .fontColor($r('app.color.font_tertiary'))
                      .margin({ top: Spacing.SM })
                  }
                  .width('100%')
                  .height(ComponentSize.CONTENT_PLACEHOLDER)
                  .justifyContent(FlexAlign.Center)
                } else if (this.viewModel.useMarkdown) {
                  Markdown({
                    controller: this.markdownController,
                    text: processText(this.viewModel.article!.articleOriginalContent || '')
                  })
                } else {
                  RichText(this.buildStyledHtml(processText(this.viewModel.article!.articleContent || '暂无内容')))
                    .width('100%')
                }
              }
              .width('100%')
              .padding(Spacing.LG)
              .backgroundColor($r('app.color.comp_background_primary'))
              .borderRadius(BorderRadius.LG)
            }

            ListItem() {
              Column() {
                Row() {
                  Text('评论 (' + this.viewModel.commentCount + ')')
                    .fontSize(FontSize.LG)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.font_primary'))

                  Blank()

                  Row() {
                    Text(this.viewModel.commentSort === 'hot' ? '🔥 热门' : '🕐 最新')
                      .fontSize(FontSize.SM)
                      .fontColor($r('app.color.brand'))
                      .padding({ left: Spacing.SM, right: Spacing.SM, top: Spacing.XS, bottom: Spacing.XS })
                      .backgroundColor($r('app.color.brand_light'))
                      .borderRadius(BorderRadius.SM)
                      .onClick(async () => {
                        await this.viewModel.toggleSort();
                      })

                    if (this.viewModel.article && this.viewModel.article.articleAuthorId) {
                      Text(this.viewModel.onlyAuthor ? '👤 只看楼主' : '👥 全部')
                        .fontSize(FontSize.SM)
                        .fontColor(this.viewModel.onlyAuthor ? $r('app.color.brand') : $r('app.color.font_secondary'))
                        .padding({ left: Spacing.SM, right: Spacing.SM, top: Spacing.XS, bottom: Spacing.XS })
                        .backgroundColor(this.viewModel.onlyAuthor ? $r('app.color.brand_light') : $r('app.color.background_secondary'))
                        .borderRadius(BorderRadius.SM)
                        .margin({ left: Spacing.SM })
                        .onClick(async () => {
                          await this.viewModel.toggleOnlyAuthor();
                        })
                    }
                  }
                }
                .width('100%')
              }
              .width('100%')
              .padding(Spacing.LG)
              .backgroundColor($r('app.color.comp_background_primary'))
              .borderRadius(BorderRadius.LG)
            }

            ForEach(this.viewModel.commentDataSource.getAllData(), (comment: Comment) => {
              ListItem() {
                this.CommentItem(comment)
              }
            }, (comment: Comment) => comment.oId + '-' + this.commentRefreshFlag)

            if (!this.viewModel.hasMoreComments && this.viewModel.commentCount > 0) {
              ListItem() {
                Text('- 没有更多评论 -')
                  .fontSize(FontSize.SMD)
                  .fontColor($r('app.color.font_tertiary'))
                  .width('100%')
                  .textAlign(TextAlign.Center)
                  .padding({ top: Spacing.LG, bottom: Spacing.LG })
              }
            }

            ListItem() {
              Row().height(56)
            }
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .backgroundColor($r('app.color.background_secondary'))
        }

        Row() {
          TextInput({ placeholder: '写下你的评论...', text: $$this.inputText })
            .type(InputType.Normal)
            .layoutWeight(1)
            .height(ComponentSize.INPUT_MD)
            .backgroundColor($r('app.color.background_secondary'))
            .borderRadius(BorderRadius.CAPSULE)
            .padding({ left: Spacing.LG, right: Spacing.LG })
            .onChange((value: string) => {
              this.viewModel.commentText = value;
            })
            .onSubmit(() => {
              if (this.viewModel.commentText.trim()) {
                this.viewModel.postComment().then((ok: boolean) => {
                  if (ok) {
                    this.inputText = '';
                  }
                });
              }
            })

          SymbolGlyph($r('sys.symbol.paperplane_right_fill'))
            .fontSize(ComponentSize.ICON)
            .fontColor([$r('app.color.brand')])
            .margin({ left: Spacing.MD })
            .onClick(() => {
              if (this.inputText.trim() && !this.viewModel.isSendingComment) {
                this.viewModel.postComment().then((ok: boolean) => {
                  if (ok) {
                    this.inputText = '';
                  }
                });
              }
            })

          SymbolGlyph($r('sys.symbol.hand_thumbsup_fill'))
            .fontSize(ComponentSize.ICON)
            .fontColor([this.viewModel.isLiked ? $r('app.color.brand') : $r('app.color.font_secondary')])
            .margin({ left: Spacing.MD })
            .onClick(() => {
              this.viewModel.likeArticle();
            })

          SymbolGlyph($r('sys.symbol.heart_fill'))
            .fontSize(ComponentSize.ICON)
            .fontColor([$r('app.color.font_secondary')])
            .margin({ left: Spacing.MD })
            .onClick(() => {
              this.viewModel.thankArticle();
            })
        }
        .width('100%')
        .padding({ left: Spacing.LG, right: Spacing.LG, top: Spacing.SM, bottom: Spacing.SM + this.getNavBarHeight() })
        .backgroundColor($r('app.color.comp_background_primary'))
        .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ top: this.topRectHeight > 0 ? this.getUIContext().px2vp(this.topRectHeight) : 0 })
    }
    .titleBar({
      enableComponentSafeArea: true,
      style: {
        scrollEffectOpts: {
          enableScrollEffect: true,
          scrollEffectType: ScrollEffectType.GRADIENT_BLUR
        },
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      }
    })
    .hideTitleBar(true)
    .hideBackButton(false)
    .bindToScrollable([this.scroller])
    .width('100%')
    .height('100%')
  }

  @Builder
  CommentItem(comment: Comment) {
    Column() {
      Row() {
        Image(comment.commentAuthorThumbnailURL || comment.commentAuthorAvatarURL || '')
          .width(ComponentSize.AVATAR_XS)
          .height(ComponentSize.AVATAR_XS)
          .borderRadius(BorderRadius.FULL)
          .backgroundColor($r('app.color.background_tertiary'))

        Column() {
          Row() {
            Text(comment.commentAuthorNickName || comment.commentAuthorName)
              .fontSize(FontSize.MD)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.font_primary'))

            if (comment.commentIsArticleAuthor) {
              Text('楼主')
                .fontSize(FontSize.XS)
                .fontColor($r('app.color.font_on_primary'))
                .backgroundColor($r('app.color.author_badge'))
                .padding({ left: Spacing.XXS, right: Spacing.XXS, top: Spacing.XXS, bottom: Spacing.XXS })
                .borderRadius(BorderRadius.SM)
                .margin({ left: Spacing.SM })
            }
          }

          Text(comment.timeAgo || TimeUtil.formatTime(comment.commentCreateTime || ''))
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.font_tertiary'))
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: Spacing.SMD })

        Blank()

        if (comment.commentThankCnt > 0) {
          Row() {
            SymbolGlyph($r('sys.symbol.heart_fill'))
              .fontSize(ComponentSize.ICON_SM)
              .fontColor([$r('app.color.font_tertiary')])
            Text(comment.commentThankCnt.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ left: Spacing.XXS })
          }
        }
      }
      .width('100%')

      CommentContent({ htmlContent: comment.commentContent })
        .width('100%')
        .margin({ top: Spacing.SMD })

      Row() {
        Blank()

        Row() {
          SymbolGlyph($r('sys.symbol.hand_thumbsup_fill'))
            .fontSize(ComponentSize.ICON)
            .fontColor([$r('app.color.font_secondary')])
          if (comment.commentGoodCnt && comment.commentGoodCnt > 0) {
            Text(comment.commentGoodCnt.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ left: Spacing.XS })
          }
        }
        .onClick(async () => {
          const ok = await this.viewModel.likeComment(comment.oId);
          if (ok) {
            this.commentRefreshFlag++;
          }
        })

        Row() {
          SymbolGlyph($r('sys.symbol.heart_fill'))
            .fontSize(ComponentSize.ICON)
            .fontColor([$r('app.color.font_secondary')])
          if (comment.commentThankCnt > 0) {
            Text(comment.commentThankCnt.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ left: Spacing.XS })
          }
        }
        .margin({ left: Spacing.XL })
        .onClick(async () => {
          const ok = await this.viewModel.thankComment(comment.oId);
          if (ok) {
            this.commentRefreshFlag++;
          }
        })

        if (comment.commentThreadReplyCount && comment.commentThreadReplyCount > 0) {
          Row() {
            SymbolGlyph($r('sys.symbol.ellipsis_message_1'))
              .fontSize(ComponentSize.ICON)
              .fontColor([$r('app.color.font_tertiary')])
            Text(comment.commentThreadReplyCount.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ left: Spacing.XS })
          }
          .margin({ left: Spacing.XL })
        }

        Text('回复')
          .fontSize(FontSize.SM)
          .fontColor($r('app.color.brand'))
          .margin({ left: Spacing.XL })
      }
      .width('100%')
      .margin({ top: Spacing.SMD })

      if (comment.commentThreadReplies && comment.commentThreadReplies.length > 0) {
        Column() {
          ForEach(comment.commentThreadReplies, (reply: CommentThreadReply) => {
            this.ReplyItem(reply, comment.commentAuthorName)
          }, (reply: CommentThreadReply) => reply.oId)

          if (comment.commentThreadHasMore) {
            Text('查看更多 ' + (comment.commentThreadReplyCount! - comment.commentThreadReplies!.length) + ' 条回复')
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.brand'))
              .width('100%')
              .padding({ top: Spacing.SM, bottom: Spacing.SM })
              .onClick(() => {
              })
          }
        }
        .width('100%')
        .margin({ top: Spacing.MD })
        .padding({ left: Spacing.MD, right: Spacing.MD, top: Spacing.SM, bottom: Spacing.SM })
        .backgroundColor($r('app.color.reply_bg'))
        .borderRadius(BorderRadius.MD)
      }
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.comp_background_primary'))
    .borderRadius(BorderRadius.LG)
  }

  @Builder
  ReplyItem(reply: CommentThreadReply, rootAuthorName: string) {
    Row() {
      Image(reply.commentAuthorThumbnailURL || '')
        .width(ComponentSize.ICON)
        .height(ComponentSize.ICON)
        .borderRadius(BorderRadius.FULL)
        .backgroundColor($r('app.color.background_tertiary'))

      Column() {
        Row() {
          Text(reply.commentAuthorNickName || reply.commentAuthorName)
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.font_primary'))

          if (reply.commentIsArticleAuthor) {
            Text('楼主')
              .fontSize(FontSize.XS)
              .fontColor($r('app.color.font_on_primary'))
              .backgroundColor($r('app.color.author_badge'))
              .padding({ left: Spacing.XXS, right: Spacing.XXS, top: Spacing.XXS, bottom: Spacing.XXS })
              .borderRadius(BorderRadius.SM)
              .margin({ left: Spacing.XS })
          }

          Text(reply.timeAgo || TimeUtil.formatTime(reply.commentCreateTime || ''))
            .fontSize(FontSize.XS)
            .fontColor($r('app.color.font_tertiary'))
            .margin({ left: Spacing.SM })
        }

        CommentContent({ htmlContent: reply.commentContent })
          .width('100%')
          .margin({ top: Spacing.XS })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: Spacing.SM })
    }
    .width('100%')
    .padding({ top: Spacing.XS, bottom: Spacing.XS })
    .alignItems(VerticalAlign.Top)
  }
}
