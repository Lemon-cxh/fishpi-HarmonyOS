import { PrivateChatViewModel } from '../viewmodel/PrivateChatViewModel';
import { PrivateMessage } from '../model/PrivateChat';
import { TimeUtil } from '../util/TimeUtil';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../constants/DesignTokens';

class PrivateChatDetailParams {
  userName: string = '';
  avatar: string = '';
}

@Entry
@Component
struct PrivateChatDetailPage {
  @State viewModel: PrivateChatViewModel = new PrivateChatViewModel();

  private scroller: Scroller = new Scroller();

  async aboutToAppear(): Promise<void> {
    try {
      const routerParams = this.getUIContext().getRouter().getParams();
      const userName = routerParams ? (routerParams as PrivateChatDetailParams).userName : '';
      const avatar = routerParams ? (routerParams as PrivateChatDetailParams).avatar : '';

      if (userName) {
        await this.viewModel.init(userName, avatar);
        setTimeout(() => {
          this.scroller.scrollEdge(Edge.Bottom);
        }, 100);
      }
    } catch (err) {
    }
  }

  aboutToDisappear(): void {
    this.viewModel.disconnect();
  }

  private sendMessage(): void {
    this.viewModel.sendMessage();
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);
  }

  build() {
    HdsNavigation() {
      Column() {
        if (this.viewModel.isLoading && this.viewModel.messages.length === 0) {
          Column() {
            LoadingProgress()
              .width(40)
              .height(40)
            Text('加载中...')
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: Spacing.MD })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ scroller: this.scroller }) {
            ForEach(this.viewModel.messages, (msg: PrivateMessage) => {
              ListItem() {
                this.MessageItem(msg)
              }
            }, (msg: PrivateMessage) => msg.oId)
          }
          .layoutWeight(1)
          .width('100%')
          .clip(false)
          .backgroundColor($r('app.color.background_secondary'))

          Row() {
            TextInput({ placeholder: '输入消息...', text: this.viewModel.inputText })
              .type(InputType.Normal)
              .layoutWeight(1)
              .height(ComponentSize.BUTTON_MD)
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(BorderRadius.MD)
              .padding({ left: Spacing.LG, right: Spacing.LG })
              .onChange((value: string) => {
                this.viewModel.inputText = value;
              })
              .onSubmit(() => {
                this.sendMessage();
              })

            Button('发送')
              .type(ButtonType.Capsule)
              .height(ComponentSize.BUTTON_MD)
              .width(70)
              .backgroundColor($r('app.color.brand'))
              .fontColor($r('app.color.font_on_primary'))
              .fontSize(FontSize.MD)
              .margin({ left: Spacing.MD })
              .enabled(!this.viewModel.isSending && this.viewModel.inputText.trim().length > 0)
              .onClick(() => {
                this.sendMessage();
              })
          }
          .width('100%')
          .padding({ left: Spacing.LG, right: Spacing.LG, top: Spacing.SM, bottom: Spacing.SM })
          .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
        }
      }
      .width('100%')
      .height('100%')
    }
    .titleBar({
      enableComponentSafeArea: true,
      style: {
        scrollEffectOpts: {
          enableScrollEffect: true,
          scrollEffectType: ScrollEffectType.GRADIENT_BLUR
        },
        originalStyle: {
          backgroundStyle: {
            backgroundColor: Color.Transparent
          }
        },
        scrollEffectStyle: {
          backgroundStyle: {
            backgroundColor: $r('sys.color.ohos_id_color_background')
          }
        },
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      },
      content: {
        title: {
          mainTitle: this.viewModel.chatUserName
        }
      }
    })
    .hideBackButton(false)
    .bindToScrollable([this.scroller])
  }

  @Builder
  MessageItem(msg: PrivateMessage) {
    Row() {
      if (msg.senderUserName === this.viewModel.currentUserName) {
        Blank()

        Column() {
          Text(msg.content)
            .fontSize(FontSize.MD + 1)
            .fontColor($r('app.color.font_on_primary'))
            .backgroundColor($r('app.color.bubble_self'))
            .padding({ left: Spacing.MD, right: Spacing.MD, top: 10, bottom: 10 })
            .borderRadius(BorderRadius.MD)

          Text(TimeUtil.formatTime(msg.time))
            .fontSize(FontSize.XS + 1)
            .fontColor($r('app.color.font_tertiary'))
            .margin({ top: Spacing.XS })
        }
        .alignItems(HorizontalAlign.End)
        .margin({ left: 60 })
      } else {
        Image(msg.senderAvatar || this.viewModel.chatUserAvatar || '')
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor($r('app.color.background_tertiary'))

        Column() {
          Text(msg.content)
            .fontSize(FontSize.MD + 1)
            .fontColor($r('app.color.font_primary'))
            .backgroundColor($r('app.color.bubble_other'))
            .padding({ left: Spacing.MD, right: Spacing.MD, top: 10, bottom: 10 })
            .borderRadius(BorderRadius.MD)

          Text(TimeUtil.formatTime(msg.time))
            .fontSize(FontSize.XS + 1)
            .fontColor($r('app.color.font_tertiary'))
            .margin({ top: Spacing.XS })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: Spacing.SM })

        Blank()
      }
    }
    .width('100%')
    .padding({ left: Spacing.LG, right: Spacing.LG, top: Spacing.SM, bottom: Spacing.SM })
    .alignItems(VerticalAlign.Top)
  }
}
