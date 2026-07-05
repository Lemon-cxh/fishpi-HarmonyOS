import { LoginViewModel } from '../viewmodel/LoginViewModel';
import { ThemeUtil, ThemeMode } from '../util/ThemeUtil';
import { Spacing, BorderRadius, FontSize, ComponentSize, AnimationDuration } from '../constants/DesignTokens';
import { RouterConstants } from '../constants/RouterConstants';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';

@Entry
@Component
struct LoginPage {
  @State viewModel: LoginViewModel = new LoginViewModel();
  @State isPressed: boolean = false;

  @StorageProp('topRectHeight') topRectHeight: number = 0;

  async aboutToAppear(): Promise<void> {
    ThemeUtil.addThemeChangeListener((isDark: boolean) => {
      ThemeUtil.onSystemConfigurationUpdate(isDark);
    });

    hilog.info(0x0000, 'LoginPage', 'Loading apiKey...');
    const isLoggedIn = await this.viewModel.checkLoginState();
    hilog.info(0x0000, 'LoginPage', 'isLoggedIn: ' + String(isLoggedIn));

    if (isLoggedIn) {
      hilog.info(0x0000, 'LoginPage', 'Redirecting to MainPage...');
      try {
        this.getUIContext().getRouter().replaceUrl({ url: RouterConstants.MAIN_PAGE });
      } catch (err) {
        hilog.error(0x0000, 'LoginPage', 'Router error: ' + String(err));
      }
    } else {
      hilog.info(0x0000, 'LoginPage', 'No apiKey, showing login form');
    }
  }

  async handleLogin(): Promise<void> {
    const success = await this.viewModel.login();
    if (success) {
      try {
        this.getUIContext().getRouter().replaceUrl({ url: RouterConstants.MAIN_PAGE });
      } catch (err) {
        // 路由跳转失败
      }
    }
  }

  build() {
    HdsNavigation() {
      ResponsiveContainer() {
        Column() {
        Column() {
          Stack() {
            Circle()
              .width(ComponentSize.LOGO_CIRCLE)
              .height(ComponentSize.LOGO_CIRCLE)
              .fill($r('app.color.brand'))
              .opacity(0.1)

            Image($r('app.media.icon'))
              .width(ComponentSize.LOGO_ICON)
              .height(ComponentSize.LOGO_ICON)
              .borderRadius(BorderRadius.XL)
          }
          .width(ComponentSize.LOGO_CIRCLE)
          .height(ComponentSize.LOGO_CIRCLE)

          Text('摸鱼派')
            .fontSize(FontSize.XXXL)
            .fontWeight(700)
            .fontColor($r('app.color.font_primary'))
            .margin({ top: Spacing.LG })

          Text('记录你的摸鱼生活')
            .fontSize(FontSize.MD)
            .fontColor($r('app.color.font_tertiary'))
            .margin({ top: Spacing.SM })
        }
        .margin({ top: Spacing.XXXL, bottom: Spacing.XXXL })

        Column() {
          Column() {
            Text('用户名')
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_secondary'))
              .margin({ bottom: Spacing.SM })

            TextInput({ placeholder: '请输入用户名', text: this.viewModel.username })
              .type(InputType.Normal)
              .height(ComponentSize.INPUT_LG)
              .width('100%')
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(BorderRadius.MD)
              .padding({ left: Spacing.LG, right: Spacing.LG })
              .fontColor($r('app.color.font_primary'))
              .placeholderColor($r('app.color.font_tertiary'))
              .onChange((value: string) => {
                this.viewModel.username = value;
              })
          }
          .width('100%')
          .margin({ bottom: Spacing.LG })

          Column() {
            Text('密码')
              .fontSize(FontSize.SM)
              .fontColor($r('app.color.font_secondary'))
              .margin({ bottom: Spacing.SM })

            TextInput({ placeholder: '请输入密码', text: this.viewModel.password })
              .type(InputType.Password)
              .height(ComponentSize.INPUT_LG)
              .width('100%')
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(BorderRadius.MD)
              .padding({ left: Spacing.LG, right: Spacing.LG })
              .fontColor($r('app.color.font_primary'))
              .placeholderColor($r('app.color.font_tertiary'))
              .onChange((value: string) => {
                this.viewModel.password = value;
              })
          }
          .width('100%')
          .margin({ bottom: Spacing.LG })

          if (this.viewModel.errorMessage) {
            Row() {
              Text('⚠️')
                .fontSize(FontSize.SM)
              Text(this.viewModel.errorMessage)
                .fontSize(FontSize.SM)
                .fontColor($r('app.color.color_warning'))
                .margin({ left: Spacing.XS })
            }
            .width('100%')
            .padding(Spacing.MD)
            .backgroundColor($r('app.color.error_bg'))
            .borderRadius(BorderRadius.SM)
            .margin({ bottom: Spacing.LG })
          }

          Button(this.viewModel.isLoading ? '登录中...' : '登录')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(ComponentSize.BUTTON_LG)
            .backgroundColor($r('app.color.brand'))
            .fontColor($r('app.color.font_on_primary'))
            .fontSize(FontSize.LG)
            .fontWeight(500)
            .enabled(!this.viewModel.isLoading)
            .opacity(this.viewModel.isLoading ? 0.7 : 1)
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
              this.handleLogin();
            })

          Row() {
            Text('还没有账号？')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_tertiary'))
            Text('去注册')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.brand'))
              .margin({ left: Spacing.XS })
              .onClick(() => {
                try {
                  this.getUIContext().getRouter().pushUrl({ url: RouterConstants.REGISTER_PAGE });
                } catch (err) {
                  // 路由跳转失败
                }
              })
          }
          .margin({ top: Spacing.XL })
        }
        .padding({ left: Spacing.XL, right: Spacing.XL })
        .width('100%')

        Blank()
      }
      .width('100%')
      .height('100%')
      }
    }
    .hideBackButton(true)
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_secondary'))
    .padding({ top: this.topRectHeight > 0 ? this.getUIContext().px2vp(this.topRectHeight) : 0 })
  }
}
