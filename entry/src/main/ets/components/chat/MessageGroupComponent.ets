import { MessageGroup, ChatMessage } from '../../model/Message';
import { TimeDivider } from '../common/TimeDivider';
import { MessageBubble } from '../common/MessageBubble';
import { MessageGroupUtil } from '../../util/MessageGroupUtil';
import { Spacing, FontSize, ComponentSize } from '../../constants/DesignTokens';

/**
 * 消息组组件
 * 展示同一用户的连续消息，包含头像、用户名、时间分隔线
 * 使用@ObjectLink绑定@Observed MessageGroup，实现深度观测
 */
@Component
export struct MessageGroupComponent {
  @ObjectLink group: MessageGroup;

  build() {
    Column() {
      if (this.group.showTime) {
        TimeDivider({ timeLabel: this.group.timeLabel })
      }

      if (this.group.isSelf) {
        Row() {
          Blank()
            .layoutWeight(1)

          Column() {
            Text(this.group.userName)
              .fontSize(FontSize.MD)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.brand'))
              .margin({ bottom: Spacing.XS })

            Column({ space: Spacing.XS }) {
              ForEach(this.group.messages, (msg: ChatMessage, index: number) => {
                MessageBubble({
                  message: msg,
                  isSelf: true,
                  bubbleStyle: MessageGroupUtil.getBubbleStyle(
                    index,
                    this.group.messages.length,
                    true
                  ),
                  isRedPacket: MessageGroupUtil.isRedPacketMessage(msg)
                })
              }, (msg: ChatMessage) => msg.oId)
            }
            .alignItems(HorizontalAlign.End)
            .width('100%')
          }
          .alignItems(HorizontalAlign.End)
          .constraintSize({ minWidth: 100, maxWidth: 280 })
          .margin({ right: Spacing.MD })

          Image(this.group.userAvatarURL || '')
            .width(ComponentSize.AVATAR_MD)
            .height(ComponentSize.AVATAR_MD)
            .borderRadius(ComponentSize.AVATAR_MD / 2)
            .backgroundColor($r('app.color.background_tertiary'))
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .padding({ left: Spacing.LG, right: Spacing.LG })
      } else {
        Row() {
          Image(this.group.userAvatarURL || '')
            .width(ComponentSize.AVATAR_MD)
            .height(ComponentSize.AVATAR_MD)
            .borderRadius(ComponentSize.AVATAR_MD / 2)
            .backgroundColor($r('app.color.background_tertiary'))

          Column() {
            Text(this.group.userName)
              .fontSize(FontSize.MD)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.font_primary'))
              .margin({ bottom: Spacing.XS })

            Column({ space: Spacing.XS }) {
              ForEach(this.group.messages, (msg: ChatMessage, index: number) => {
                MessageBubble({
                  message: msg,
                  isSelf: false,
                  bubbleStyle: MessageGroupUtil.getBubbleStyle(
                    index,
                    this.group.messages.length,
                    false
                  ),
                  isRedPacket: MessageGroupUtil.isRedPacketMessage(msg)
                })
              }, (msg: ChatMessage) => msg.oId)
            }
            .alignItems(HorizontalAlign.Start)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .margin({ left: Spacing.MD })
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .padding({ left: Spacing.LG, right: Spacing.LG })
      }
    }
    .width('100%')
    .margin({ bottom: Spacing.MD })
  }
}
