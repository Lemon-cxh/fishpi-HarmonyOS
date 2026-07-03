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
        .height(40)
        .backgroundColor($r('app.color.card_background'))
        .borderRadius(20)
        .padding({ left: 16, right: 16 })
        .onChange((value: string) => {
          this.onTextChange(value);
        })

      Button('发送')
        .type(ButtonType.Capsule)
        .height(40)
        .width(70)
        .backgroundColor($r('app.color.brand'))
        .fontColor($r('app.color.font_on_primary'))
        .fontSize(14)
        .margin({ left: 12 })
        .enabled(!this.isSending && this.commentText.trim().length > 0)
        .onClick(() => {
          this.onSend();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
  }
}
