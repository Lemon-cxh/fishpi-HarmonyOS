import { Comment, CommentThreadReply } from '../../model/Article';
import { TimeUtil } from '../../util/TimeUtil';
import { CommentContent } from '../common/CommentContent';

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
            .width(36)
            .height(36)
            .borderRadius(18)
            .backgroundColor($r('app.color.background_tertiary'))

          Column() {
            Row() {
              Text(this.comment!.commentAuthorNickName || this.comment!.commentAuthorName)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.font_primary'))

              if (this.comment!.commentIsArticleAuthor) {
                Text('楼主')
                  .fontSize(10)
                  .fontColor($r('app.color.font_on_primary'))
                  .backgroundColor($r('app.color.author_badge'))
                  .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                  .borderRadius(2)
                  .margin({ left: 6 })
              }
            }

            Text(this.comment!.timeAgo || TimeUtil.formatTime(this.comment!.commentCreateTime || ''))
              .fontSize(12)
              .fontColor($r('app.color.font_tertiary'))
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 10 })

          Blank()

          if (this.comment!.commentThankCnt > 0) {
             Text("🙏 " + this.comment!.commentThankCnt.toString())
              .fontSize(12)
              .fontColor($r('app.color.font_tertiary'))
          }
        }
        .width('100%')

        // 评论内容
        CommentContent({ htmlContent: this.comment!.commentContent })
          .width('100%')
          .margin({ top: 10 })

        // 评论操作
        Row() {
          Blank()

          Row() {
            Text('👍')
              .fontSize(14)
            if (this.comment!.commentGoodCnt && this.comment!.commentGoodCnt > 0) {
              Text(this.comment!.commentGoodCnt.toString())
                .fontSize(12)
                .fontColor($r('app.color.font_tertiary'))
                .margin({ left: 4 })
            }
          }
          .onClick(() => {
            this.onLike(this.comment!.oId);
          })

          Row() {
            Text('🙏')
              .fontSize(14)
            if (this.comment!.commentThankCnt > 0) {
              Text(this.comment!.commentThankCnt.toString())
                .fontSize(12)
                .fontColor($r('app.color.font_tertiary'))
                .margin({ left: 4 })
            }
          }
          .margin({ left: 20 })
          .onClick(() => {
            this.onThank(this.comment!.oId);
          })

          if (this.comment!.commentThreadReplyCount && this.comment!.commentThreadReplyCount > 0) {
             Text("💬 " + this.comment!.commentThreadReplyCount.toString())
              .fontSize(12)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ left: 20 })
          }

          Text('回复')
            .fontSize(12)
            .fontColor($r('app.color.brand'))
            .margin({ left: 20 })
        }
        .width('100%')
        .margin({ top: 10 })

        // 回复预览列表
        if (this.comment!.commentThreadReplies && this.comment!.commentThreadReplies.length > 0) {
          Column() {
            ForEach(this.comment!.commentThreadReplies, (reply: CommentThreadReply) => {
              this.ReplyItem(reply)
            }, (reply: CommentThreadReply) => reply.oId)

            if (this.comment!.commentThreadHasMore) {
               Text("查看更多 " + (this.comment!.commentThreadReplyCount! - this.comment!.commentThreadReplies!.length).toString() + " 条回复")
                .fontSize(12)
                .fontColor($r('app.color.brand'))
                .width('100%')
                .padding({ top: 8, bottom: 8 })
            }
          }
          .width('100%')
          .margin({ top: 12 })
          .padding({ left: 0, top: 8, bottom: 8 })
          .backgroundColor($r('app.color.reply_bg'))
          .borderRadius(8)
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.background_primary'))
    .margin({ bottom: 1 })
  }

  @Builder
  ReplyItem(reply: CommentThreadReply) {
    Row() {
      Image(reply.commentAuthorThumbnailURL || '')
        .width(24)
        .height(24)
        .borderRadius(12)
        .backgroundColor($r('app.color.background_tertiary'))

      Column() {
        Row() {
          Text(reply.commentAuthorNickName || reply.commentAuthorName)
            .fontSize(12)
            .fontColor($r('app.color.font_primary'))

          if (reply.commentIsArticleAuthor) {
            Text('楼主')
              .fontSize(9)
              .fontColor($r('app.color.font_on_primary'))
              .backgroundColor($r('app.color.author_badge'))
              .padding({ left: 3, right: 3, top: 1, bottom: 1 })
              .borderRadius(2)
              .margin({ left: 4 })
          }

          Text(reply.timeAgo || TimeUtil.formatTime(reply.commentCreateTime || ''))
            .fontSize(10)
            .fontColor($r('app.color.font_tertiary'))
            .margin({ left: 8 })
        }

        CommentContent({ htmlContent: reply.commentContent })
          .width('100%')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 8 })
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
    .alignItems(VerticalAlign.Top)
  }
}
