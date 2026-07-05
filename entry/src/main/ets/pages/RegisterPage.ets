import { RegisterViewModel } from '../viewmodel/RegisterViewModel';
import { Logger } from '../util/Logger';
import { ThemeUtil } from '../util/ThemeUtil';
import { Spacing, BorderRadius, FontSize, ComponentSize, AnimationDuration } from '../constants/DesignTokens';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';

@Entry
@Component
struct RegisterPage {
  @State viewModel: RegisterViewModel = new RegisterViewModel();
  @State isPressed: boolean = false;

  @StorageProp('topRectHeight') topRectHeight: number = 0;

  private scroller: Scroller = new Scroller();

  async handleRegister(): Promise<void> {
    const success = await this.viewModel.register();
    if (success) {
      Logger.info('RegisterPage', '注册成功');
      try {
        this.getUIContext().getRouter().back();
      } catch (err) {
        Logger.error('RegisterPage', 'Router back failed: ' + String(err));
      }
    }
  }

  build() {
    HdsNavigation() {
      ResponsiveContainer() {
        Scroll(this.scroller) {
        Column() {
          Text('注册账号')
            .fontSize(FontSize.XXXL)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.font_primary'))
            .margin({ top: Spacing.XXXL, bottom: Spacing.XXXL })

          TextInput({ placeholder: '用户名' })
            .width('80%')
            .height(ComponentSize.INPUT_LG)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(BorderRadius.MD)
            .margin({ bottom: Spacing.LG_PLUS })
            .onChange((value: string) => {
              this.viewModel.userName = value;
            })

          TextInput({ placeholder: '密码' })
            .width('80%')
            .height(ComponentSize.INPUT_LG)
            .type(InputType.Password)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(BorderRadius.MD)
            .margin({ bottom: Spacing.LG_PLUS })
            .onChange((value: string) => {
              this.viewModel.userPass = value;
            })

          TextInput({ placeholder: '确认密码' })
            .width('80%')
            .height(ComponentSize.INPUT_LG)
            .type(InputType.Password)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(BorderRadius.MD)
            .margin({ bottom: Spacing.LG_PLUS })
            .onChange((value: string) => {
              this.viewModel.confirmPass = value;
            })

          if (this.viewModel.errorMsg) {
            Text(this.viewModel.errorMsg)
              .fontColor($r('app.color.color_warning'))
              .fontSize(FontSize.MD)
              .margin({ bottom: Spacing.LG_PLUS })
          }

          Button(this.viewModel.isLoading ? '注册中...' : '注册')
            .type(ButtonType.Capsule)
            .width('80%')
            .height(ComponentSize.BUTTON_LG)
            .backgroundColor($r('app.color.brand'))
            .fontColor($r('app.color.font_on_primary'))
            .fontSize(FontSize.LG)
            .fontWeight(500)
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
              this.handleRegister();
            })
            .margin({ bottom: Spacing.LG_PLUS })

          Text('已有账号？返回登录')
            .fontColor($r('app.color.brand'))
            .fontSize(FontSize.MD)
            .onClick(() => {
              try {
                this.getUIContext().getRouter().back();
              } catch (err) {
                Logger.error('RegisterPage', 'Router back failed: ' + String(err));
              }
            })
        }
        .width('100%')
        .height('100%')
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
          mainTitle: '注册账号'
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
