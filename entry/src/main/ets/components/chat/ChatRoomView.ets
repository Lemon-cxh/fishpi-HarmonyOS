import { MessageGroup } from '../../model/Message';
import { ChatRoomViewModel } from '../../viewmodel/ChatRoomViewModel';
import { MessageGroupComponent } from './MessageGroupComponent';

/**
 * 聊天室视图组件
 * 展示消息列表、在线人数、话题、输入框
 * 通过@ObjectLink绑定ChatRoomViewModel，注册滚动/清空输入回调
 */
@Component
export struct ChatRoomView {
  @ObjectLink viewModel: ChatRoomViewModel;
  @Prop bottomPadding: number = 0;
  /** 本地输入文本，@ObjectLink不支持$$双向绑定，需@State中转 */
  @State localInputText: string = '';
  @State showScrollToBottom: boolean = false;
  @State listHeight: number = 0;

  private scroller: Scroller = new Scroller();
  private textInputController: TextInputController = new TextInputController();

  aboutToAppear(): void {
    // 注册ViewModel回调，直接操作scroller确保在UI组件上下文中执行
    this.viewModel.onNeedScroll = () => {
      const count = this.viewModel.messageGroups.length;
      const offset = this.viewModel.hasMoreMessages ? 1 : 0;
      if (count > 0) {
        this.scroller.scrollToIndex(count - 1 + offset, true, ScrollAlign.END);
        setTimeout(() => {
          this.scroller.scrollEdge(Edge.Bottom);
        }, 50);
      }
    };
    this.viewModel.onLoadMoreScrollRestore = (targetIndex: number) => {
      this.scroller.scrollToIndex(targetIndex, false, ScrollAlign.START);
    };
    this.viewModel.onClearInput = () => {
      this.localInputText = '';
    };
  }

  aboutToDisappear(): void {
    this.viewModel.disconnect();
  }

  scrollToBottom(): void {
    this.scroller.scrollEdge(Edge.Bottom);
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        if (this.viewModel.discuss) {
          Row() {
            Text('📌 ' + this.viewModel.discuss)
              .fontSize(13)
              .fontColor($r('app.color.font_secondary'))
              .backgroundColor($r('app.color.brand_light'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
          }
          .width('100%')
          .padding({ left: 16, top: 8, bottom: 8 })
        }

        if (this.viewModel.onlineCount > 0) {
          Text('当前在线: ' + this.viewModel.onlineCount.toString() + ' 人')
            .fontSize(12)
            .fontColor($r('app.color.font_tertiary'))
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 4, bottom: 4 })
        }

        List({ scroller: this.scroller }) {
          if (this.viewModel.hasMoreMessages) {
            ListItem() {
              Text(this.viewModel.isLoadingMore ? '加载中...' : '加载更多消息')
                .fontSize(14)
                .fontColor($r('app.color.brand'))
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding(12)
                .onClick(() => {
                  this.viewModel.loadMoreMessages();
                })
            }
          }

          ForEach(this.viewModel.messageGroups, (group: MessageGroup, index: number) => {
            ListItem() {
              MessageGroupComponent({ group: group })
            }
          }, (group: MessageGroup, index: number) => index.toString() + '_' + group.userId + '_' + group.timeLabel + '_' + group.messages.length.toString())
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor($r('app.color.background_secondary'))
        .onReachStart(() => {
          if (!this.viewModel.isFirstLoad && !this.viewModel.isLoadingMore && this.viewModel.hasMoreMessages) {
            this.viewModel.loadMoreMessages();
          }
        })
        .onScrollFrameBegin((offset: number) => {
          setTimeout(() => {
            const atEnd = this.scroller.isAtEnd();
            if (atEnd) {
              this.showScrollToBottom = false;
              return;
            }
            if (this.listHeight === 0) {
              return;
            }
            const yOffset = this.scroller.currentOffset().yOffset;
            this.showScrollToBottom = yOffset > this.listHeight / 2;
          }, 0);
          return { offsetRemain: offset };
        })
        .onAreaChange((_old: Area, newArea: Area) => {
          this.listHeight = Number(newArea.height);
        })

        Row() {
          TextInput({ placeholder: '输入消息...', text: this.localInputText, controller: this.textInputController })
            .type(InputType.Normal)
            .layoutWeight(1)
            .height(40)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(20)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.localInputText = value;
              this.viewModel.inputText = value;
            })
            .onSubmit(() => {
              this.viewModel.sendMessage();
            })

          Button('发送')
            .type(ButtonType.Capsule)
            .height(40)
            .width(70)
            .backgroundColor($r('app.color.brand'))
            .fontColor($r('app.color.font_on_primary'))
            .fontSize(14)
            .margin({ left: 12 })
            .enabled(this.localInputText.trim().length > 0)
            .onClick(() => {
              this.viewModel.sendMessage();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: this.bottomPadding })

      if (this.showScrollToBottom) {
        Button() {
          SymbolGlyph($r('sys.symbol.chevron_down'))
            .fontSize(18)
            .fontColor([$r('sys.color.icon_on_primary')])
        }
        .type(ButtonType.Circle)
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.brand'))
        .shadow({ radius: 8, color: '#33000000', offsetY: 2 })
        .alignSelf(ItemAlign.End)
        .offset({ y: -120 - this.bottomPadding })
        .margin({ right: 16 })
        .onClick(() => {
          this.showScrollToBottom = false;
          this.scroller.scrollEdge(Edge.Bottom);
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
