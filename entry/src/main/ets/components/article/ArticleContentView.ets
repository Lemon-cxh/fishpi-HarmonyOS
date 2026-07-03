import { Article } from '../../model/Article';
import { processText } from '../../util/EmojiUtil';
import { Markdown, MarkdownController } from '@luvi/lv-markdown-in';
import hilog from '@ohos.hilog';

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
            .width(30)
            .height(30)
          Text('内容加载中...')
            .fontSize(12)
            .fontColor($r('app.color.font_tertiary'))
            .margin({ top: 8 })
        }
        .width('100%')
        .height(200)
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
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .backgroundColor($r('app.color.background_primary'))
  }
}
