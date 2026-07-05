import { Article } from '../../model/Article';
import { processText } from '../../util/EmojiUtil';
import { Markdown, MarkdownController } from '@luvi/lv-markdown-in';
import hilog from '@ohos.hilog';
import { Spacing, FontSize, ComponentSize } from '../../constants/DesignTokens';

@Component
export struct ArticleContentView {
  @Prop article: Article | null = null;
  @Prop shouldRenderContent: boolean = false;
  @Prop useMarkdown: boolean = false;
  private markdownController: MarkdownController = new MarkdownController();

  aboutToAppear(): void {
    this.markdownController.setCodeCopyListener((text: string) => {
      hilog.info(0x0000, 'ArticleContent', "Copy code: " + text.substring(0, 50) + "...");
    });
  }

  build() {
    Column() {
      if (!this.shouldRenderContent) {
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
      } else if (this.useMarkdown) {
        Markdown({
          controller: this.markdownController,
          text: processText(this.article?.articleOriginalContent || '')
        })
      } else {
        RichText(processText(this.article?.articleContent || '暂无内容'))
          .width('100%')
      }
    }
    .width('100%')
    .padding({ left: Spacing.LG, right: Spacing.LG, top: Spacing.SM, bottom: Spacing.SM })
    .backgroundColor($r('app.color.background_primary'))
  }
}
