import { Spacing, FontSize } from '../../constants/DesignTokens';

/**
 * 时间分隔线组件
 * 显示消息时间分组标签
 */
@Component
export struct TimeDivider {
  @Prop timeLabel: string = '';

  build() {
    Row() {
      Text(this.timeLabel)
        .fontSize(FontSize.SM)
        .fontColor($r('app.color.font_tertiary'))
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .margin({ top: Spacing.LG, bottom: Spacing.LG })
  }
}
