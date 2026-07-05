import { SettingsViewModel } from '../viewmodel/SettingsViewModel';
import { ThemeUtil, ThemeMode } from '../util/ThemeUtil';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../constants/DesignTokens';
import { RouterConstants } from '../constants/RouterConstants';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';

@Entry
@Component
struct SettingsPage {
  @State viewModel: SettingsViewModel = new SettingsViewModel();

  @StorageProp('topRectHeight') topRectHeight: number = 0;

  private scroller: Scroller = new Scroller();

  async aboutToAppear(): Promise<void> {
    await this.viewModel.init();
  }

  private getThemeModeText(mode: ThemeMode): string {
    switch (mode) {
      case ThemeMode.LIGHT:
        return '浅色模式';
      case ThemeMode.DARK:
        return '深色模式';
      case ThemeMode.SYSTEM:
        return '跟随系统';
      default:
        return '跟随系统';
    }
  }

  build() {
    HdsNavigation() {
      ResponsiveContainer() {
        List({ scroller: this.scroller }) {
        ListItem() {
          this.SettingItem('账号', this.viewModel.userName)
        }

        ListItem() {
          this.ThemeModeSelector()
        }

        ListItem() {
          Row() {
            Text('消息通知')
              .fontSize(FontSize.LG)
              .fontColor($r('app.color.font_primary'))

            Blank()

            Toggle({ type: ToggleType.Switch, isOn: this.viewModel.isNotificationEnabled })
              .selectedColor($r('app.color.brand'))
              .onChange((value: boolean) => {
                this.viewModel.toggleNotification(value);
              })
          }
          .width('100%')
          .height(ComponentSize.LIST_ITEM)
          .padding({ left: Spacing.LG, right: Spacing.LG })
          .backgroundColor($r('app.color.card_background'))
          .borderRadius(BorderRadius.MD)
          .margin({ bottom: 1 })
        }

        ListItem() {
          this.SettingItem('清除缓存', '', () => {
            this.viewModel.clearCache();
          })
        }

        ListItem() {
          this.SettingItem('关于摸鱼派', 'v1.0.0')
        }

        ListItem() {
          Button('退出登录')
            .type(ButtonType.Capsule)
            .width('90%')
            .height(ComponentSize.BUTTON_LG)
            .backgroundColor($r('app.color.color_warning'))
            .fontColor($r('app.color.font_on_primary'))
            .fontSize(FontSize.LG)
            .margin({ top: Spacing.XL, left: '5%' })
            .onClick(async () => {
              await this.viewModel.logout();
              try {
                this.getUIContext().getRouter().replaceUrl({ url: RouterConstants.LOGIN_PAGE });
              } catch (err) {
                // 路由替换失败
              }
            })
        }
      }
      .layoutWeight(1)
      .width('100%')
      .clip(false)
      .divider({ strokeWidth: 0.5, color: $r('app.color.comp_divider') })
      }
    }
    .titleBar({
      enableComponentSafeArea: true,
      content: {
        title: {
          mainTitle: '设置'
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

  @Builder
  SettingItem(title: string, value: string, onClick?: () => void) {
    Row() {
      Text(title)
        .fontSize(FontSize.LG)
        .fontColor($r('app.color.font_primary'))

      Blank()

      if (value) {
        Text(value)
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.font_tertiary'))
      }

      Text('>')
        .fontSize(FontSize.MD)
        .fontColor($r('app.color.font_tertiary'))
        .margin({ left: Spacing.SM })
    }
    .width('100%')
    .height(ComponentSize.LIST_ITEM)
    .padding({ left: Spacing.LG, right: Spacing.LG })
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(BorderRadius.MD)
    .onClick(onClick)
  }

  @Builder
  ThemeModeSelector() {
    Column() {
      Row() {
        Text('深色模式')
          .fontSize(FontSize.LG)
          .fontColor($r('app.color.font_primary'))

        Blank()

        Text(this.getThemeModeText(this.viewModel.themeMode))
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.font_tertiary'))
      }
      .width('100%')

      Row() {
        this.ThemeModeOption('浅色', ThemeMode.LIGHT)
        this.ThemeModeOption('深色', ThemeMode.DARK)
        this.ThemeModeOption('跟随系统', ThemeMode.SYSTEM)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: Spacing.MD })
    }
    .width('100%')
    .padding({ left: Spacing.LG, right: Spacing.LG, top: Spacing.MD, bottom: Spacing.MD })
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(BorderRadius.MD)
  }

  @Builder
  ThemeModeOption(label: string, mode: ThemeMode) {
    Column() {
      Text(mode === ThemeMode.LIGHT ? '☀️' : mode === ThemeMode.DARK ? '🌙' : '⚙️')
        .fontSize(ComponentSize.ICON)

      Text(label)
        .fontSize(FontSize.SM)
        .fontColor(this.viewModel.themeMode === mode ? $r('app.color.brand') : $r('app.color.font_secondary'))
        .margin({ top: Spacing.XS })
    }
    .width('30%')
    .padding(Spacing.MD)
    .borderRadius(BorderRadius.MD)
    .backgroundColor(this.viewModel.themeMode === mode ? $r('app.color.brand_light') : $r('app.color.card_background'))
    .onClick(async () => {
      await this.viewModel.setThemeMode(mode);
    })
  }
}
