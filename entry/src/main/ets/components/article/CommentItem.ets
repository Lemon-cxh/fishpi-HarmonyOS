import { Comment, CommentThreadReply } from '../../model/Article';
import { TimeUtil } from '../../util/TimeUtil';
import { CommentContent } from '../common/CommentContent';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../../constants/DesignTokens';

@Component
export struct CommentItem {
  @Prop comment: Comment | null = null;
  onLike: (commentId: string) => void = () => {};
  onThank: (commentId: string) => void = () => {};

  build() {
    Column() {
      if (this.comment === null) {
        // 空状态
      } else {
        // 评论头部
        Row() {
          Image(this.comment!.commentAuthorThumbnailURL || this.comment!.commentAuthorAvatarURL || '')
            .width(ComponentSize.AVATAR_XS)
            .height(ComponentSize.AVATAR_XS)
            .borderRadius(BorderRadius.FULL)
            .backgroundColor($r('app.color.background_tertiary'))

          Column() {
            Row() {
              Text(this.comment!.commentAuthorNickName || this.comment!.commentAuthorName)
                .fontSize(FontSize.MD)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.font_primary'))

              if (this.comment!.commentIsArticleAuthor) {
                Text('楼主')
                  .fontSize(FontSize.XS)
                  .fontColor($r('app.color.font_on_primary'))
                  .backgroundColor($r('app.color.author_badge'))
                  .padding({ left: Spacing.XS, right: Spacing.XS, top: Spacing.XXS, bottom: Spacing.XXS })
                  .borderRadius(BorderRadius.XS)
                  .margin({ left: Spacing.SM })
              }
            }

            Text(this.comment!.timeAgo || TimeUtil.formatTime(this.comment!.commentCreateTime || ''))
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: Spacing.SMD })

          Blank()

          if (this.comment!.commentThankCnt > 0) {
             Text("🙏 " + this.comment!.commentThankCnt.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
          }
        }
        .width('100%')

        // 评论内容
        CommentContent({ htmlContent: this.comment!.commentContent })
          .width('100%')
          .margin({ top: Spacing.SMD })

        // 评论操作
        Row() {
          Blank()

          Row() {
            Text('👍')
              .fontSize(FontSize.MD)
            if (this.comment!.commentGoodCnt && this.comment!.commentGoodCnt > 0) {
              Text(this.comment!.commentGoodCnt.toString())
                .fontSize(FontSize.SM)
                .fontColor($r('app.color.font_tertiary'))
                .margin({ left: Spacing.XS })
            }
          }
          .onClick(() => {
            this.onLike(this.comment!.oId);
          })

          Row() {
            Text('🙏')
              .fontSize(FontSize.MD)
            if (this.comment!.commentThankCnt > 0) {
              Text(this.comment!.commentThankCnt.toString())
                .fontSize(FontSize.SM)
                .fontColor($r('app.color.font_tertiary'))
                .margin({ left: Spacing.XS })
            }
          }
          .margin({ left: Spacing.LG_PLUS })
          .onClick(() => {
            this.onThank(this.comment!.oId);
          })

          if (this.comment!.commentThreadReplyCount && this.comment!.commentThreadReplyCount > 0) {
             Text("💬 " + this.comment!.commentThreadReplyCount.toString())
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ left: Spacing.LG_PLUS })
          }

          Text('回复')
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.brand'))
            .margin({ left: Spacing.LG_PLUS })
        }
        .width('100%')
        .margin({ top: Spacing.SMD })

        // 回复预览列表
        if (this.comment!.commentThreadReplies && this.comment!.commentThreadReplies.length > 0) {
          Column() {
            ForEach(this.comment!.commentThreadReplies, (reply: CommentThreadReply) => {
              this.ReplyItem(reply)
            }, (reply: CommentThreadReply) => reply.oId)

            if (this.comment!.commentThreadHasMore) {
               Text("查看更多 " + (this.comment!.commentThreadReplyCount! - this.comment!.commentThreadReplies!.length).toString() + " 条回复")
                .fontSize(FontSize.SM)
                .fontColor($r('app.color.brand'))
                .width('100%')
                .padding({ top: Spacing.SM, bottom: Spacing.SM })
            }
          }
          .width('100%')
          .margin({ top: Spacing.MD })
          .padding({ left: 0, top: Spacing.SM, bottom: Spacing.SM })
          .backgroundColor($r('app.color.reply_bg'))
          .borderRadius(BorderRadius.MD)
        }
      }
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.background_primary'))
    .margin({ bottom: 1 })
  }

  @Builder
  ReplyItem(reply: CommentThreadReply) {
    Row() {
      Image(reply.commentAuthorThumbnailURL || '')
        .width(ComponentSize.ICON)
        .height(ComponentSize.ICON)
        .borderRadius(ComponentSize.ICON / 2)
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
              .borderRadius(BorderRadius.XS)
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
