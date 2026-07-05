import { ChatMessage, BubbleStyle } from '../../model/Message';
import { MessageContent } from './MessageContent';
import { MessageGroupUtil } from '../../util/MessageGroupUtil';
import { Spacing, FontSize, ComponentSize } from '../../constants/DesignTokens';

/**
 * 消息气泡组件
 * 支持普通消息和红包消息
 */
@Component
export struct MessageBubble {
  @Prop message: ChatMessage | null = null;
  @Prop isSelf: boolean = false;
  @Prop bubbleStyle: BubbleStyle | null = null;
  @Prop isRedPacket: boolean = false;

  build() {
    Column() {
      if (this.message === null || this.bubbleStyle === null) {
        // 空状态
      } else if (this.isRedPacket) {
        // 红包消息样式
        Row() {
          Image($r('sys.symbol.gift'))
            .width(ComponentSize.ICON)
            .height(ComponentSize.ICON)
            .margin({ right: Spacing.SM })

          Column() {
            Text('红包')
              .fontSize(FontSize.MLG)
.fontColor($r('app.color.red_packet_fg'))
            .fontWeight(FontWeight.Medium)

            if (this.message.content) {
              Text(this.message.content)
                .fontSize(FontSize.SMD)
                .fontColor($r('app.color.red_packet_fg'))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: Spacing.XS })
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(Spacing.MD)
        .backgroundColor($r('app.color.red_packet_bg'))
        .border({ width: 1, color: $r('app.color.red_packet_fg') })
        .borderRadius({
          topLeft: this.bubbleStyle.topLeft,
          topRight: this.bubbleStyle.topRight,
          bottomLeft: this.bubbleStyle.bottomLeft,
          bottomRight: this.bubbleStyle.bottomRight
        })
      } else {
        // 普通消息样式
        Column() {
          MessageContent({ 
            content: this.message.content, 
            md: this.message.md 
          })
        }
        .padding({ left: Spacing.MD, right: Spacing.MD, top: Spacing.SM, bottom: Spacing.SM })
        .backgroundColor(this.isSelf ? $r('app.color.card_background') : $r('app.color.light_background'))
        .borderRadius({
          topLeft: this.bubbleStyle.topLeft,
          topRight: this.bubbleStyle.topRight,
          bottomLeft: this.bubbleStyle.bottomLeft,
          bottomRight: this.bubbleStyle.bottomRight
        })
        .constraintSize({ maxWidth: '70%' })
      }
    }
    .alignItems(this.isSelf ? HorizontalAlign.End : HorizontalAlign.Start)
  }
}
