import { Comment } from '../../model/Article';
import { CommentItem } from './CommentItem';
import { CommentDataSource } from '../../viewmodel/ArticleDetailViewModel';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../../constants/DesignTokens';

@Component
export struct CommentListView {
  @Prop commentCount: number = 0;
  @Prop commentSort: string = 'hot';
  @Prop onlyAuthor: boolean = false;
  @Prop hasAuthorId: boolean = false;
  commentDataSource: CommentDataSource = new CommentDataSource();
  onLikeComment: (commentId: string) => void = () => {};
  onThankComment: (commentId: string) => void = () => {};
  onToggleSort: () => void = () => {};
  onToggleOnlyAuthor: () => void = () => {};

  build() {
    Column() {
      // 评论区标题和筛选
      Row() {
        Text("评论 (" + this.commentCount.toString() + ")")
          .fontSize(FontSize.LG)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.font_primary'))

        Blank()

        Row() {
          Text(this.commentSort === 'hot' ? '🔥 热门' : '🕐 最新')
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.brand'))
            .padding({ left: Spacing.SM, right: Spacing.SM, top: Spacing.XS, bottom: Spacing.XS })
            .backgroundColor($r('app.color.brand_light'))
            .borderRadius(BorderRadius.SM)
            .onClick(() => {
              this.onToggleSort();
            })

          if (this.hasAuthorId) {
            Text(this.onlyAuthor ? '👤 只看楼主' : '👥 全部')
              .fontSize(FontSize.SM)
              .fontColor(this.onlyAuthor ? $r('app.color.brand') : $r('app.color.font_secondary'))
              .padding({ left: Spacing.SM, right: Spacing.SM, top: Spacing.XS, bottom: Spacing.XS })
              .backgroundColor(this.onlyAuthor ? $r('app.color.brand_light') : $r('app.color.background_secondary'))
              .borderRadius(BorderRadius.SM)
              .margin({ left: Spacing.SM })
              .onClick(() => {
                this.onToggleOnlyAuthor();
              })
          }
        }
      }
      .width('100%')
      .padding(Spacing.LG)
      .backgroundColor($r('app.color.background_primary'))

      // 评论列表
      LazyForEach(this.commentDataSource, (comment: Comment) => {
        ListItem() {
          CommentItem({
            comment: comment,
            onLike: this.onLikeComment,
            onThank: this.onThankComment
          })
        }
      }, (comment: Comment) => comment.oId)
    }
    .width('100%')
  }
}
