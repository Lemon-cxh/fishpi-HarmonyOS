import { TransferViewModel } from '../viewmodel/TransferViewModel';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { Spacing, BorderRadius, FontSize, ComponentSize, AnimationDuration } from '../constants/DesignTokens';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';

@Entry
@Component
struct TransferPage {
  @State viewModel: TransferViewModel = new TransferViewModel();
  @State isPressed: boolean = false;

  @StorageProp('topRectHeight') topRectHeight: number = 0;

  private scroller: Scroller = new Scroller();

  build() {
    HdsNavigation() {
      ResponsiveContainer() {
        Scroll(this.scroller) {
        Column() {
          Column() {
            Text('接收方用户名')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_secondary'))
              .margin({ bottom: Spacing.SM })

            TextInput({ placeholder: '请输入用户名', text: this.viewModel.toUser })
              .type(InputType.Normal)
              .height(ComponentSize.INPUT_MD)
              .width('100%')
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(BorderRadius.MD)
              .padding({ left: Spacing.MD, right: Spacing.MD })
              .onChange((value: string) => {
                this.viewModel.toUser = value;
              })
          }
          .width('100%')
          .margin({ bottom: Spacing.LG_PLUS })

          Column() {
            Text('转账金额')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_secondary'))
              .margin({ bottom: Spacing.SM })

            TextInput({ placeholder: '请输入积分数量', text: this.viewModel.amount })
              .type(InputType.Number)
              .height(ComponentSize.INPUT_MD)
              .width('100%')
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(BorderRadius.MD)
              .padding({ left: Spacing.MD, right: Spacing.MD })
              .onChange((value: string) => {
                this.viewModel.amount = value;
              })
          }
          .width('100%')
          .margin({ bottom: Spacing.LG_PLUS })

          Column() {
            Text('备注（可选）')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_secondary'))
              .margin({ bottom: Spacing.SM })

            TextInput({ placeholder: '请输入转账备注', text: this.viewModel.memo })
              .type(InputType.Normal)
              .height(ComponentSize.INPUT_MD)
              .width('100%')
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(BorderRadius.MD)
              .padding({ left: Spacing.MD, right: Spacing.MD })
              .onChange((value: string) => {
                this.viewModel.memo = value;
              })
          }
          .width('100%')
          .margin({ bottom: Spacing.LG_PLUS })

          if (this.viewModel.errorMessage) {
            Text(this.viewModel.errorMessage)
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.color_warning'))
              .margin({ bottom: Spacing.LG })
          }

          if (this.viewModel.successMessage) {
            Text(this.viewModel.successMessage)
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.color_confirm'))
              .margin({ bottom: Spacing.LG })
          }

          Button(this.viewModel.isLoading ? '转账中...' : '确认转账')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(ComponentSize.BUTTON_LG)
            .backgroundColor($r('app.color.brand'))
            .fontColor($r('app.color.font_on_primary'))
            .fontSize(FontSize.LG)
            .enabled(!this.viewModel.isLoading)
            .scale({
              x: this.isPressed ? 0.98 : 1,
              y: this.isPressed ? 0.98 : 1
            })
            .animation({
              duration: AnimationDuration.FAST,
              curve: Curve.EaseInOut
            })
            .onTouch((event) => {
              if (event.type === TouchType.Down) {
                this.isPressed = true;
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                this.isPressed = false;
              }
            })
            .onClick(() => {
              this.viewModel.transfer();
            })

          Text('转账操作不可撤销，请确认信息无误后再进行转账')
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.font_tertiary'))
            .margin({ top: Spacing.LG })
        }
        .width('100%')
        .padding(Spacing.LG)
      }
      .width('100%')
      .height('100%')
      .clip(false)
      }
    }
    .titleBar({
      enableComponentSafeArea: true,
      content: {
        title: {
          mainTitle: '积分转账'
        }
      },
      style: {
        scrollEffectOpts: {
          enableScrollEffect: true,
          scrollEffectType: ScrollEffectType.GRADIENT_BLUR
        },
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      }
    })
    .bindToScrollable([this.scroller])
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_secondary'))
  }
}
