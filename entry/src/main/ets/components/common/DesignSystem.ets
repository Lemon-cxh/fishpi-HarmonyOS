import { ThemeUtil } from '../../util/ThemeUtil';
import { Spacing, BorderRadius, FontSize, ComponentSize, AnimationDuration, Shadow, Opacity } from '../../constants/DesignTokens';

/**
 * 鸿蒙设计系统组件库
 * 提供符合 HarmonyOS Design 规范的通用组件
 */

/**
 * 主按钮组件
 * 填充背景，白色文字
 */
@Component
export struct PrimaryButton {
  @Prop label: string = '';
  @Prop isLoading: boolean = false;
  @Prop isDisabled: boolean = false;
  @State isPressed: boolean = false;
  onClick: () => void = () => {};

  build() {
    Button(this.isLoading ? '加载中...' : this.label)
      .type(ButtonType.Capsule)
      .width('100%')
      .height(ComponentSize.BUTTON_LG)
      .backgroundColor($r('app.color.brand'))
      .fontColor($r('app.color.font_on_primary'))
      .fontSize(FontSize.LG)
      .fontWeight(500)
      .enabled(!this.isDisabled && !this.isLoading)
      .opacity(this.isDisabled ? Opacity.DISABLED : (this.isPressed ? Opacity.PRESSED : 1))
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
      .onClick(this.onClick)
  }
}

/**
 * 次按钮组件
 * 描边样式，主色文字
 */
@Component
export struct SecondaryButton {
  @Prop label: string = '';
  @Prop isDisabled: boolean = false;
  @State isPressed: boolean = false;
  onClick: () => void = () => {};

  build() {
    Button(this.label)
      .type(ButtonType.Capsule)
      .width('100%')
      .height(ComponentSize.BUTTON_MD)
      .backgroundColor(Color.Transparent)
      .borderWidth(1)
      .borderColor($r('app.color.brand'))
      .fontColor($r('app.color.brand'))
      .fontSize(FontSize.MD)
      .fontWeight(500)
      .enabled(!this.isDisabled)
      .opacity(this.isDisabled ? Opacity.DISABLED : (this.isPressed ? Opacity.PRESSED : 1))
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
      .onClick(this.onClick)
  }
}

/**
 * 内容卡片组件
 * 白色背景，圆角，阴影
 * 使用 @Builder 装饰器实现插槽
 */
@Component
export struct ContentCard {
  @Builder
  defaultBuilder() {
  }

  @State isPressed: boolean = false;
  content: () => void = this.defaultBuilder;
  onClick: () => void = () => {};

  build() {
    Column() {
      this.content()
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(BorderRadius.MD)
    .scale({
      x: this.isPressed ? 0.99 : 1,
      y: this.isPressed ? 0.99 : 1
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
    .onClick(this.onClick)
  }
}

/**
 * 列表项组件
 * 标准列表项，带点击反馈
 */
@Component
export struct ListItemRow {
  @Prop icon: string = '';
  @Prop title: string = '';
  @Prop value: string = '';
  @Prop showArrow: boolean = true;
  @State isPressed: boolean = false;
  onClick: () => void = () => {};

  build() {
    Row() {
      if (this.icon) {
        Text(this.icon)
           .fontSize(FontSize.LG_PLUS)
           .margin({ right: Spacing.MD })
      }

      Text(this.title)
        .fontSize(FontSize.LG)
        .fontColor($r('app.color.font_primary'))
        .layoutWeight(1)

      if (this.value) {
        Text(this.value)
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.font_tertiary'))
      }

      if (this.showArrow) {
        Text('>')
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.font_tertiary'))
          .margin({ left: Spacing.SM })
      }
    }
    .width('100%')
    .height(ComponentSize.LIST_ITEM)
    .padding({ left: Spacing.LG, right: Spacing.LG })
    .backgroundColor($r('app.color.card_background'))
    .opacity(this.isPressed ? Opacity.PRESSED : 1)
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
    .onClick(this.onClick)
  }
}

/**
 * 用户头像组件
 * 支持多种尺寸
 */
@Component
export struct UserAvatar {
  @Prop src: string = '';
  @Prop size: number = ComponentSize.AVATAR_MD;

  build() {
    Image(this.src || '')
      .width(this.size)
      .height(this.size)
      .borderRadius(this.size / 2)
      .backgroundColor($r('app.color.background_secondary'))
  }
}

/**
 * 标签组件
 */
@Component
export struct Tag {
  @Prop label: string = '';
  @Prop tagFontColor: ResourceStr = $r('app.color.brand');
  @Prop tagBgColor: ResourceStr = $r('app.color.brand_light');

  build() {
    Text(this.label)
      .fontSize(FontSize.SM)
      .fontColor(this.tagFontColor)
      .backgroundColor(this.tagBgColor)
      .padding({ left: Spacing.SM, right: Spacing.SM, top: Spacing.XS, bottom: Spacing.XS })
      .borderRadius(BorderRadius.SM)
  }
}

/**
 * 空状态组件
 */
@Component
export struct EmptyState {
  @Prop icon: string = '📭';
  @Prop title: string = '暂无数据';
  @Prop subtitle: string = '';

  build() {
    Column() {
      Text(this.icon)
         .fontSize(FontSize.EMOJI)

      Text(this.title)
        .fontSize(FontSize.LG)
        .fontColor($r('app.color.font_secondary'))
        .margin({ top: Spacing.MD })

      if (this.subtitle) {
        Text(this.subtitle)
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.font_tertiary'))
          .margin({ top: Spacing.SM })
      }
    }
    .width('100%')
    .padding(Spacing.XXXL)
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * 加载状态组件
 */
@Component
export struct LoadingState {
  @Prop text: string = '加载中...';

  build() {
    Column() {
      LoadingProgress()
        .width(ComponentSize.LOADER)
        .height(ComponentSize.LOADER)
        .color($r('app.color.brand'))

      Text(this.text)
        .fontSize(FontSize.MD)
        .fontColor($r('app.color.font_tertiary'))
        .margin({ top: Spacing.MD })
    }
    .width('100%')
    .padding(Spacing.XXXL)
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * 分割线组件
 */
@Component
export struct DividerLine {
  build() {
    Divider()
      .strokeWidth(0.5)
      .color($r('app.color.comp_divider'))
      .width('100%')
  }
}

/**
 * 区域标题组件
 */
@Component
export struct SectionTitle {
  @Prop title: string = '';
  @Prop action: string = '';
  onAction: () => void = () => {};

  build() {
    Row() {
      Text(this.title)
        .fontSize(FontSize.LG)
        .fontWeight(500)
        .fontColor($r('app.color.font_primary'))

      Blank()

      if (this.action) {
        Text(this.action)
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.brand'))
          .onClick(this.onAction)
      }
    }
    .width('100%')
    .padding({ left: Spacing.LG, right: Spacing.LG, top: Spacing.MD, bottom: Spacing.MD })
  }
}
