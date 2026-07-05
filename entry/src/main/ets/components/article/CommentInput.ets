import { Spacing, BorderRadius, FontSize, ComponentSize } from '../../constants/DesignTokens';

@Component
export struct CommentInput {
  @Prop commentText: string = '';
  @Prop isSending: boolean = false;
  onTextChange: (value: string) => void = () => {};
  onSend: () => void = () => {};

  build() {
    Row() {
      TextInput({ placeholder: '写下你的评论...', text: this.commentText })
        .type(InputType.Normal)
        .layoutWeight(1)
        .height(ComponentSize.BUTTON_MD)
        .backgroundColor($r('app.color.card_background'))
        .borderRadius(BorderRadius.CAPSULE)
        .padding({ left: Spacing.LG, right: Spacing.LG })
        .onChange((value: string) => {
          this.onTextChange(value);
        })

      Button('发送')
        .type(ButtonType.Capsule)
        .height(ComponentSize.BUTTON_MD)
        .width(ComponentSize.SEND_BUTTON_WIDTH)
        .backgroundColor($r('app.color.brand'))
        .fontColor($r('app.color.font_on_primary'))
        .fontSize(FontSize.MD)
        .margin({ left: Spacing.MD })
        .enabled(!this.isSending && this.commentText.trim().length > 0)
        .onClick(() => {
          this.onSend();
        })
    }
    .width('100%')
    .padding({ left: Spacing.LG, right: Spacing.LG, top: Spacing.SM, bottom: Spacing.SM })
    .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
  }
}
